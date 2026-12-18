//
//  SFAutoTestOTANorV2Task.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/19.
//

import UIKit
import SifliOTAManagerSDK
import HandyJSON

class SFAutoTestOTANorV2ImageFile : HandyJSON{
    var fileUrl:String?
    var imageType:UInt8?
    required init(){
        
    }
}

class SFAutoTestOTANorV2Task: SFAutoTestCommand {
    var deviceIdentifier:String?
    var ctrlFileUrl:String?
    var imageFileInfos:Array<SFAutoTestOTANorV2ImageFile>?
    var tryResume:Bool?
    var responseFrequency:Int?
    required init() {
        
    }
    
    /// 生成需要下载的url列表
    /// - Returns: url 列表
    func urlsToDownload() -> Array<String>{
        var result = Array<String>.init()
       
        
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
