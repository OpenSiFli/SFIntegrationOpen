//
//  SFAutoTestWatchFaceTask.swift
//  SFIntegration
//  表盘推送
//  Created by Sean on 2023/8/21.
//

import UIKit

class SFAutoTestWatchFaceTask: SFAutoTestCommand {
    var deviceIdentifier:String?
    var fileType:UInt16?
    var fileUrl:String?
    var maxFileSliceLength:Int?
    var withByteAlign:Bool?
    required init() {
        
    }
    
    /// 生成需要下载的url列表
    /// - Returns: url 列表
    func urlsToDownload() -> Array<String>{
        var result = Array<String>.init()
       
        if let ctrlUrl = self.fileUrl {
            result.append(ctrlUrl)
        }
        
        return result
    }
}
