//
//  SFPcmBuffer.swift
//  SFIntegration
//
//  Created by congqiang on 2026/11/20.
//

import Foundation

/// PCM 帧累积器。
///
/// 按指定 Opus 帧长（如 20ms/40ms/60ms/120ms）把零散的 PCM 分片合并成整帧。
/// 用法：句子开始时 `reset()`，每个解码出的 PCM 分片调用 `feed(_:)`，
/// 句子结束时调用 `finish()` 取出残余数据。
///
/// 对应 Android `SFPcmBuffer`。非线程安全。
final class SFPcmBuffer {

    /// 默认帧长：60ms
    static let defaultFrameMs = 60

    private static let sampleRate = 16000
    private static let bytesPerSample = 2
    private static let channels = 1

    let frameMs: Int
    let frameBytes: Int

    private var buffer = Data()

    /// 使用默认帧长 60ms。
    convenience init() {
        self.init(frameMs: SFPcmBuffer.defaultFrameMs)
    }

    /// - Parameter frameMs: 帧长毫秒数，必须是 Opus 合法帧长（2.5/5/10/20/40/60/120）
    init(frameMs: Int) {
        self.frameMs = frameMs
        self.frameBytes = SFPcmBuffer.sampleRate * frameMs / 1000
            * SFPcmBuffer.bytesPerSample * SFPcmBuffer.channels
    }

    /// 清空缓冲区。
    func reset() {
        buffer.removeAll()
    }

    /// 追加一段 PCM 数据，返回本次凑满的整帧列表。
    /// 不足一帧的残余留在内部缓冲区，等后续 feed 补齐。
    ///
    /// - Parameter pcmData: 16bit 小端序 PCM 数据
    /// - Returns: 本次凑满的整帧列表；没有凑满时返回空数组
    func feed(_ pcmData: Data) -> [Data] {
        guard !pcmData.isEmpty else { return [] }

        buffer.append(pcmData)

        var frames: [Data] = []
        while buffer.count >= frameBytes {
            frames.append(buffer.prefix(frameBytes))
            buffer.removeFirst(frameBytes)
        }
        return frames
    }

    /// 结束累积，返回最后一帧 PCM 数据（不足一帧时用静音补齐），并清空缓冲区。
    /// 返回值保证是 frameBytes 的整数倍长度，可直接送入 Opus 编码器。
    ///
    /// - Returns: 补齐后的 PCM 数据；没有任何数据时返回空 Data
    func finish() -> Data {
        let remain = buffer
        buffer.removeAll()

        guard !remain.isEmpty else { return Data() }

        if remain.count >= frameBytes {
            // 理论上不会发生（feed 会把整帧取走），防御性截断到一帧
            return remain.prefix(frameBytes)
        }

        // 不足一帧，用静音补齐
        var padded = remain
        padded.append(Data(count: frameBytes - remain.count))
        return padded
    }
}
