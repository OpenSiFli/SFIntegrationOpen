//
//  SFSpeechTestMode.swift
//  SFIntegration
//
//  Created by congqiang on 2026/11/20.
//

import Foundation

/// 测试模式，对应 Android `SFSpeechTestMode` 常量。
enum SFSpeechTestMode: Int {
    /// 本地测试：直接和火山 WebSocket 交互，不经过板子
    case local = 1
    /// 板子测试：手机和板子通过 SFSpeechTransferManager 传输
    case board = 2
}
