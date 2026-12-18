//
//  SFEzipSequncePngTest.swift
//  SFIntegration
//
//  Created by Sean on 2023/11/20.
//

import UIKit
import Zip
import eZIPSDK
protocol SFEzipSequncePngTestDelegate:NSObjectProtocol{
    func converter(onMsg:String)
    func converter(onCompleteToDir:URL)
    func converter(onFail:String)
}
class SFEzipSequncePngTest: NSObject {
    private var inputZipPath:URL
    private var unzipDir:URL?
    private var targetDir:String
    private var targetDirUrl:URL
    
    private var rgbType:String
    private var eType:Int
    private var binType:Int
    private var boardType:SFBoardType
    public var resultUrl:URL?
    
    init(inputZipPath: URL,rgbType:String,eType:Int,binType:Int,boardType:SFBoardType) {
        self.inputZipPath = inputZipPath
        self.targetDir = FolderHelper.getMutilDirTarget()
        self.targetDirUrl = URL.init(fileURLWithPath: self.targetDir)
        
        self.rgbType = rgbType
        self.eType = eType
        self.binType = binType
        self.boardType = boardType
    }
    public func start(){
        do {
            try self.unzipDir = Zip.quickUnzipFile(inputZipPath)
            if let unzipDirSrc = self.unzipDir {
                if var allFiles = self.relativeFilePaths(rootPath: unzipDirSrc){
                    allFiles.sort()
                    var imgs:Array<Data> = Array.init()
                    for file in allFiles {
                       
                        let fileUrl = URL.init(fileURLWithPath: file)
                        SFLog.i(fileUrl.lastPathComponent)
                        let data = try Data.init(contentsOf: fileUrl)
                        imgs.append(data)
                    }
                    makeSequnceImageToZip(imgs: imgs)
                   
                }
            }
        }catch{
            SFLog.e("quickUnzipFile fail.\(error)")
          
            return
        }
      
       
    }
    
    private func makeSequnceImageToZip(imgs:Array<Data>){
        var srcDatas:Array<Data>  = Array.init()
        for img:Data in imgs {
//            srcDatas.append(img.pngData()!)
            srcDatas.append(img)
            SFLog.i("file size =\(img.count)")
        }
      
        // 文件不能太大，否则xcode会打印不全。
        //let fileURL = Bundle.main.url(forResource: "pic_1", withExtension: "png")
        //PrintToHex(prefixContent: "原始png", data: pngData1)
        SFLog.i("png 数量: \(srcDatas.count)")
        var convertedResult:Data?
        let rgbType = self.rgbType;
        let etype = self.eType;
        let binType = self.binType;
        let boardType = self.boardType
        
        SFLog.i("rgbType=\(rgbType),etype=\(etype),binType=\(binType),boardType=\(boardType)")
     
       
        convertedResult = ImageConvertor.eBin(fromPngSequence: srcDatas, eColor: rgbType, eType: UInt8(etype), binType: UInt8(binType), boardType: boardType, interval:100);
       
        //ImageConvertor.eBin(fromPNGData: srcData, eColor: "rgb888", eType: 0, binType: 1)
        //ImageConvertor.eBin(fromPNGData: srcData, eColor: "rgb888", eType: 0, binType: 1)
        if let resultData = convertedResult{
            SFLog.i("length: \(resultData.count)")
            //PrintToHex(prefixContent: "转换后Image", data: resultData)
            let msg = String.init(format: "sequence 转换成功,数量=%d,转换后长度=%d", srcDatas.count,resultData.count)
            SFLog.i(msg);
            let path = FolderHelper.DocumentPath().appending("/ezip_seq_result.bin");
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
    
    func relativeFilePaths(rootPath:URL) -> [String]?{
       
       let fileManager = FileManager.default
       var filePathArray = Array<String>.init()
       let contents = fileManager.enumerator(atPath: rootPath.path)!
       while let content = contents.nextObject(){
           guard let s =  content as? String else{
               SFLog.e("unzip failed: could not convert '\(content)' to String")
               return nil
           }
           var isDir = ObjCBool.init(false)
           let filePath = rootPath.appendingPathComponent(s).path
           fileManager.fileExists(atPath:filePath, isDirectory: &isDir)
           if isDir.boolValue == false{
               filePathArray.append(filePath)
           }
       }
       return filePathArray
   }
    
}
