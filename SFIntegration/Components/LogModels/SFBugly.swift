//
//  SFBugly.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/5.
//

import Foundation
 enum SFDemoErrorCode:Int {
    case OTANandSendFail = 10001 // OTA Nand Send fail
    case OTANorSendFail = 10002 // OTA Nor Send Fail
    case DiallateSendFail = 20001 //表盘文件推送失败
    case EZIPFail = 30001 //EZip转换失败
    case SFReaderError = 40001 //EZip转换失败
}

final class SFBugly{
    
    class func reportError(errorCode code:SFDemoErrorCode, errorMsg msg:String!){
        let error = NSError.init(domain: msg, code:code.rawValue)
        Bugly.reportError(error)
    }
}
