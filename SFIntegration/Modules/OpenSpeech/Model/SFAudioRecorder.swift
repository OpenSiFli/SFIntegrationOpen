//
//  SFAudioRecorder.swift
//  SFIntegration
//
//  Created by congqiang on 2026/11/20.
//

import Foundation
import AVFoundation

/// 16kHz / 16bit / 单声道录音器。
///
/// 对应 Android `SFAudioRecorder`，基于 `AVAudioEngine` 采集麦克风数据，
/// 通过 `AVAudioConverter` 统一转换为 16kHz / 16bit / 单声道 PCM 后回调给上层。
final class SFAudioRecorder {

    // 固定录音参数：16kHz / 16bit / 单声道
    static let sampleRate = 16000

    // 每包约 100ms：16000 * 0.1 * 2 = 3200 字节
    static let chunkSize = 3200

    // 错误码，与 Android 保持一致
    enum ErrorCode {
        static let permissionDenied = -1
        static let badBufferSize = -2
        static let initFailed = -3
        static let alreadyRunning = -4
    }

    weak var callback: ISFAudioRecorderCallback?

    private let engine = AVAudioEngine()
    private var converter: AVAudioConverter?
    private var targetFormat: AVAudioFormat?
    private var tapInstalled = false

    /// 转换后的 PCM 累积，用于按 chunkSize 分包回调
    private var pendingPcm = Data()

    private(set) var isRecording = false

    // MARK: - Permission

    /// 当前是否已获得录音权限。
    static var isRecordPermissionGranted: Bool {
        if #available(iOS 17.0, *) {
            return AVAudioApplication.shared.recordPermission == .granted
        } else {
            return AVAudioSession.sharedInstance().recordPermission == .granted
        }
    }

    /// 请求录音权限。注意回调可能不在主线程。
    static func requestRecordPermission(completion: @escaping (Bool) -> Void) {
        if #available(iOS 17.0, *) {
            AVAudioApplication.requestRecordPermission { granted in
                completion(granted)
            }
        } else {
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                completion(granted)
            }
        }
    }

    // MARK: - Record

    /// 开始录音。调用前需确保已获得录音权限。
    /// - Returns: true 表示录音已启动
    @discardableResult
    func startRecord() -> Bool {
        if isRecording {
            notifyError(ErrorCode.alreadyRunning, "recorder already running")
            return false
        }

        guard SFAudioRecorder.isRecordPermissionGranted else {
            notifyError(ErrorCode.permissionDenied, "RECORD_AUDIO permission not granted")
            return false
        }

        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
        } catch {
            notifyError(ErrorCode.initFailed, "audio session error: \(error.localizedDescription)")
            return false
        }

        let inputNode = engine.inputNode
        let inputFormat = inputNode.inputFormat(forBus: 0)
        guard inputFormat.sampleRate > 0,
              inputFormat.channelCount > 0,
              let targetFormat = AVAudioFormat(
                commonFormat: .pcmFormatInt16,
                sampleRate: Double(SFAudioRecorder.sampleRate),
                channels: 1,
                interleaved: true
              ),
              let converter = AVAudioConverter(from: inputFormat, to: targetFormat) else {
            notifyError(
                ErrorCode.badBufferSize,
                "device not support 16k mono 16bit record"
            )
            return false
        }

        self.targetFormat = targetFormat
        self.converter = converter

        inputNode.installTap(
            onBus: 0,
            bufferSize: AVAudioFrameCount(SFAudioRecorder.chunkSize),
            format: inputFormat
        ) { [weak self] buffer, _ in
            self?.processInputBuffer(buffer)
        }
        tapInstalled = true

        engine.prepare()
        do {
            try engine.start()
        } catch {
            removeTapIfNeeded()
            self.converter = nil
            self.targetFormat = nil
            notifyError(ErrorCode.initFailed, "startRecording error: \(error.localizedDescription)")
            return false
        }

        isRecording = true
        SFLog.i("SFAudioRecorder startRecord")
        return true
    }

    /// 停止录音，释放 AudioEngine。可重复调用。
    func stopRecord() {
        guard isRecording || tapInstalled else { return }

        isRecording = false
        removeTapIfNeeded()
        engine.stop()
        converter = nil
        targetFormat = nil
        pendingPcm.removeAll()

        SFLog.i("SFAudioRecorder stopRecord")
    }

    func release() {
        stopRecord()
        callback = nil
    }

    // MARK: - Private

    private func processInputBuffer(_ inputBuffer: AVAudioPCMBuffer) {
        guard let converter = converter, let targetFormat = targetFormat else { return }

        let ratio = targetFormat.sampleRate / inputBuffer.format.sampleRate
        let capacity = AVAudioFrameCount(
            (Double(inputBuffer.frameLength) * ratio).rounded(.up)
        ) + 1024

        guard let outputBuffer = AVAudioPCMBuffer(
            pcmFormat: targetFormat,
            frameCapacity: capacity
        ) else {
            return
        }

        var providedInput = false
        var conversionError: NSError?
        let status = converter.convert(to: outputBuffer, error: &conversionError) { _, outStatus in
            if providedInput {
                outStatus.pointee = .noDataNow
                return nil
            }
            providedInput = true
            outStatus.pointee = .haveData
            return inputBuffer
        }

        if status == .error {
            if let error = conversionError {
                notifyError(ErrorCode.initFailed, "convert error: \(error.localizedDescription)")
            }
            return
        }

        guard outputBuffer.frameLength > 0,
              let channel = outputBuffer.int16ChannelData?[0] else {
            return
        }

        let byteCount = Int(outputBuffer.frameLength) * MemoryLayout<Int16>.size
        let pcm = Data(bytes: channel, count: byteCount)

        self.pendingPcm.append(pcm)

        while self.pendingPcm.count >= SFAudioRecorder.chunkSize {
            let chunk = Data(self.pendingPcm.prefix(SFAudioRecorder.chunkSize))
            self.pendingPcm.removeFirst(SFAudioRecorder.chunkSize)

            callback?.onPcmData(chunk, offset: 0, length: chunk.count)
            notifyVolume(calcVolume(chunk))
        }
    }

    /// 根据 RMS 计算 0~100 的音量
    private func calcVolume(_ pcm: Data) -> Int {
        let sampleCount = pcm.count / MemoryLayout<Int16>.size
        guard sampleCount > 0 else { return 0 }

        var sum: Double = 0
        pcm.withUnsafeBytes { rawBuffer in
            let samples = rawBuffer.bindMemory(to: Int16.self)
            for index in 0..<sampleCount {
                let sample = Double(samples[index])
                sum += sample * sample
            }
        }

        let rms = sqrt(sum / Double(sampleCount))
        let volume = Int(rms / 32768.0 * 100)
        return min(100, max(0, volume))
    }

    private func removeTapIfNeeded() {
        guard tapInstalled else { return }
        engine.inputNode.removeTap(onBus: 0)
        tapInstalled = false
    }

    private func notifyVolume(_ volume: Int) {
        DispatchQueue.main.async { [weak self] in
            self?.callback?.onVolume(volume)
        }
    }

    private func notifyError(_ code: Int, _ message: String) {
        SFLog.e("SFAudioRecorder error \(code): \(message)")
        DispatchQueue.main.async { [weak self] in
            self?.callback?.onRecordError(code, message: message)
        }
    }
}
