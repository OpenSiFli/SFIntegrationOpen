//
//  SFAutoTestNandTask.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/19.
//

import UIKit
import SifliOTAManagerSDK
import HandyJSON

class SFAutoTestNandImageFile : HandyJSON{
    var fileUrl:String?
    var imageType:UInt16?
    required init(){
        
    }
}

class SFAutoTestNandTask: SFAutoTestCommand {
    var deviceIdentifier:String?
    var resourceZipUrl:String?//资源文件
    var ctrlFileUrl:String?
    var imageFileInfos:Array<SFAutoTestNandImageFile>?
    var tryResume:Bool?
    var responseFrequency:Int?
    required init() {
        
    }
    
    
    /// 生成需要下载的url列表
    /// - Returns: url 列表
    func urlsToDownload() -> Array<String>{
        var result = Array<String>.init()
        if let resUrl = self.resourceZipUrl,!resUrl.isEmpty{
            result.append(resUrl)
        }
        
        if let ctrlUrl = self.ctrlFileUrl {
            result.append(ctrlUrl)
        }
        
        if let imageFiles = self.imageFileInfos {
            for imageFile in imageFiles {
                if (imageFile.fileUrl != nil) {
                    result.append(imageFile.fileUrl!)
                }
            }
        }
        
        return result
    }
   
}
