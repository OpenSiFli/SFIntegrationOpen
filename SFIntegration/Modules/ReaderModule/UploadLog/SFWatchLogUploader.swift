//
//  SFWatchLogUploader.swift
//  SFIntegration
//
//  Created by Sean on 2023/11/22.
//

import UIKit

class SFWatchLogUploader: NSObject {
    
    public func uploadLogOnce(_ fileUrl:URL){
//        guard let pic25Url = Bundle.main.url(forResource: "pic_25", withExtension: "png") else {
//            NSLog("没有png文件")
//            return
//        }
        NetManager.upldad(url: "upload", fileUrl: fileUrl) { responseModel in
            SFLog.i("upload done. code=\(responseModel.errorCode),desc=\(responseModel.errorMessage)")
        }
    }
}
