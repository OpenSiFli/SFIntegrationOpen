//
//  SFAudioPlayer.swift
//  SFIntegration
//
//  Created by congqiang on 2026/11/20.
//

import Foundation
import AVFoundation

/// 用于验证 16kHz / 16bit / 单声道 PCM 播放的简易播放器。
///
/// 对应 Android `SFAudioPlayer`，基于 `AVAudioEngine` + `AVAudioPlayerNode` 实现流式播放，
/// 调用方可以逐帧 `write(_:)`。非线程安全，建议在单一线程内使用。
final class SFAudioPlayer {

    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()

    /// 播放节点使用 Float32 非交织格式，mainMixerNode 只接受该格式。
    /// 写入时把调用方传入的 16bit PCM 转成 Float。
    private let format = AVAudioFormat(
        standardFormatWithSampleRate: 16000,
        channels: 1
    )!

    private var isPlaying = false
    private var isConfigured = false

    /// 初始化并启动播放引擎。必须在 `write(_:)` 之前调用。
    func start() {
        if isPlaying {
            return
        }

        configureIfNeeded()

        do {
            try engine.start()
        } catch {
            SFLog.e("SFAudioPlayer start error: \(error.localizedDescription)")
            return
        }

        playerNode.play()
        isPlaying = true
        SFLog.i("SFAudioPlayer started")
    }

    /// 写入一帧 16kHz/16bit/单声道 PCM 数据。
    /// - Parameter pcmData: 小端序 16bit PCM 数据
    func write(_ pcmData: Data) {
        guard isPlaying, !pcmData.isEmpty else { return }

        let frameCount = AVAudioFrameCount(pcmData.count / MemoryLayout<Int16>.size)
        guard frameCount > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let channel = buffer.floatChannelData?[0] else {
            return
        }

        buffer.frameLength = frameCount

        pcmData.withUnsafeBytes { rawBuffer in
            guard let source = rawBuffer.baseAddress else { return }
            let samples = source.assumingMemoryBound(to: Int16.self)

            for index in 0..<Int(frameCount) {
                channel[index] = Float(samples[index]) / 32768.0
            }
        }

        playerNode.scheduleBuffer(buffer, completionHandler: nil)

        if !playerNode.isPlaying {
            playerNode.play()
        }
    }

    /// 停止播放并释放资源。
    func stop() {
        isPlaying = false
        playerNode.stop()
        engine.stop()
        SFLog.i("SFAudioPlayer stopped")
    }

    private func configureIfNeeded() {
        guard !isConfigured else { return }

        engine.attach(playerNode)
        engine.connect(playerNode, to: engine.mainMixerNode, format: format)
        engine.prepare()

        isConfigured = true
    }
}
