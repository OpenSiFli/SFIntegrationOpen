//
//  SFEzipGzipTest.swift
//  SFIntegration
//
//  Created by congqiang on 2026/7/25.
//

import UIKit
import eZIPSDK

class SFEzipGzipTest: NSObject {
    private var inputZipPath:URL
   
    private var targetDir:String
    private var targetDirUrl:URL
    
  
    public var resultUrl:URL?
    
    init(inputZipPath: URL) {
        self.inputZipPath = inputZipPath
        self.targetDir = FolderHelper.getMutilDirTarget()
        self.targetDirUrl = URL.init(fileURLWithPath: self.targetDir)
        
    }
    public func start(){
        do {
            let inData:Data = try Data.init(contentsOf: self.inputZipPath);
            self.makeGzip(inData: inData);
           
        }catch{
            SFLog.e("quickUnzipFile fail.\(error)")
          
            return
        }
      
       
    }
    
    private func makeGzip(inData:Data){
        SFLog.i("makeGzip ")
        let convertedResult:Data? = ImageConvertor.gzip(with: inData);
       
        if let resultData = convertedResult{
            SFLog.i("length: \(resultData.count)")
            //PrintToHex(prefixContent: "转换后Image", data: resultData)
            let msg = String.init(format: "sequence 转换成功,原始长度=%d,转换后长度=%d", inData.count,resultData.count)
            SFLog.i(msg);
            let path = FolderHelper.DocumentPath().appending("/ezip_gzip_result.bin");
            let fileURL = URL.init(fileURLWithPath: path);
            
            do {
                try resultData.write(to: fileURL);
                resultUrl = fileURL;
            }catch{
                SFLog.e("share file error.\(error)")
            }
        }else{
            SFLog.e("EZip 转换失败")
           
        }
    }
    
   
}
