//
//  ISFAudioRecorderCallback.swift
//  SFIntegration
//
//  Created by congqiang on 2026/11/20.
//

import Foundation

/// 录音回调，接口设计与 Android `ISFAudioRecorderCallback` 保持一致。
protocol ISFAudioRecorderCallback: AnyObject {

    /// 录音 PCM 数据回调（在录音线程上调用，非主线程）
    /// - Parameters:
    ///   - pcm: 16kHz / 16bit / 单声道 PCM 数据
    ///   - offset: 数据起始偏移
    ///   - length: 有效字节数
    func onPcmData(_ pcm: Data, offset: Int, length: Int)

    /// 录音音量回调（0~100），已切到主线程
    func onVolume(_ volume: Int)

    /// 录音错误回调（已切到主线程）
    func onRecordError(_ code: Int, message: String)
}
