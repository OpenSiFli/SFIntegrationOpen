//
//  SFEzipMutilConverter.swift
//  SFIntegration
//
//  Created by Sean on 2023/9/22.
//

import UIKit
import Zip
import eZIPSDK

protocol SFEzipMutilConverterDelegate:NSObjectProtocol{
    func converter(onMsg:String)
    func converter(onCompleteToDir:URL)
    func converter(onFail:String)
}

class SFEzipMutilConverter: NSObject {
    public weak var delegate:SFEzipMutilConverterDelegate?
    private var inputZipPath:URL
    private var unzipDir:URL?
    private var targetDir:String
    private var targetDirUrl:URL
    
    private var rgbType:String
    private var eType:Int
    private var binType:Int
    private var boardType:SFBoardType
    private let imagePixelMaker:ImagePixelMaker = ImagePixelMaker();
    // 添加一个串行队列，保证所有转换操作在同一个后台队列执行
    private let convertQueue = DispatchQueue(label: "com.sf.ezip.convert", qos: .userInitiated)
    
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
        // 解压操作移到主线程执行
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            do {
                try self.unzipDir = Zip.quickUnzipFile(self.inputZipPath)
            } catch {
                SFLog.e("quickUnzipFile fail.\(error)")
                self.notifyFail(msg: "quickUnzipFile fail.\(error)")
                return
            }
            
            if let unzipDirSrc = self.unzipDir,
               let allFiles = self.relativeFilePaths(rootPath: unzipDirSrc) {
                // 解压完成后，在后台队列处理转换
                self.convertQueue.async { [weak self] in
                    self?.beginConvert(files: allFiles, index: 0)
                }
            } else {
                self.notifyFail(msg: "获取待转码文件失败")
            }
        }
    }
    
    private func beginConvert(files:Array<String>,index:Int){
        SFLog.i("")
        if(index >= files.count){
//            delegate?.converter(onCompleteToDir: self.targetDirUrl)
            self.notfiyComplete()
            return;
        }
        self.notifyMsg(msg: "converting...\(index + 1)/\(files.count)")
        let file = files[index]
        let exist = isConverted(file)
        if(exist){
            let next = index + 1
            convertQueue.async { [weak self] in
                self?.beginConvert(files: files, index: next)
            }
            
            return;
        }
        convertSingle(filePath: file, index: index, allFiles: files)
        
    }
    
    private func notifyMsg(msg:String){
        DispatchQueue.main.async {
            self.delegate?.converter(onMsg: msg);
        }
      
    }
    
    private func notfiyComplete(){
        DispatchQueue.main.async {
            self.delegate?.converter(onCompleteToDir: self.targetDirUrl)
        }
    }
    
    private func notifyFail(msg:String){
        DispatchQueue.main.async {
            self.delegate?.converter(onFail:msg)
        }
    }
    
    private func isConverted(_ file:String) -> Bool{
        let fileUrl = URL.init(fileURLWithPath: file)
        let covertedName = getConvertedName(fileUrl)
        let covertedFileUrl = self.targetDirUrl.appendingPathComponent(covertedName)
        let fileManager = FileManager.default
        return fileManager.fileExists(atPath: covertedFileUrl.path)
    }
    
    private func getConvertedName(_ fileUrl:URL) ->String{
        let lastPathComponent = fileUrl.lastPathComponent
        let ext = fileUrl.pathExtension
        var filename = lastPathComponent
        filename = filename.replacingOccurrences(of: ext, with: "bin")
        return filename
    }
    
    private func getPixelName(_ fileUrl:URL) ->String{
        let lastPathComponent = fileUrl.lastPathComponent
        let ext = fileUrl.pathExtension
        var filename = lastPathComponent
        filename = filename.replacingOccurrences(of: ext, with: "pixel")
        return filename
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
    
    private func convertSingle(filePath:String,index:Int,allFiles:Array<String>){
        SFLog.i("convertSingle:\(index)/\(allFiles.count).path=\(filePath)")
        autoreleasepool {
            let fileUrl = URL.init(fileURLWithPath: filePath)
            self.notifyMsg(msg: "正在转换\(index)/\(allFiles.count)..." + fileUrl.lastPathComponent)
            //        delegate?.converter(onMsg: "正在转换\(index)/\(allFiles.count)..." + fileUrl.lastPathComponent)
            do{
                let srcData = try Data.init(contentsOf: fileUrl);
                let srcImage = UIImage.init(data: srcData);
                if(srcImage == nil){
                    let next = index + 1;
                    convertQueue.async {
                        self.beginConvert(files: allFiles, index: next)
                    }
                    
                    return;
                }
                
                //            let width = Int(srcImage!.size.width);
                //            let height = Int(srcImage!.size.height);
//                let width = Int(320);
//                let height = Int(160);
                
                //            let pixelData = imagePixelMaker.uiImageToRGB565Pixels(inputImage: srcImage!)
//                let pixelData = imagePixelMaker.makeDetailedTestRGB3553Data(width: width, height: height)
                
//                let pixelfilename = getPixelName(fileUrl)
                
//                let pixelwriteFileUrl = targetDirUrl.appendingPathComponent(pixelfilename)
//                do{
//                    try pixelData.write(to: pixelwriteFileUrl)
//                }catch{
//                    
//                }
                
                
                
                
                SFLog.i("原始 length: \(srcData.count)")
                
                SFLog.i("rgbType=\(rgbType),etype=\(eType),binType=\(binType),boardType=\(boardType)")
                
                            let convertedResult = ImageConvertor.eBin(fromPNGData: srcData, eColor: rgbType, eType: UInt8(eType), binType: UInt8(binType), boardType: boardType)
//                let convertedResult = ImageConvertor.eBin(fromPixelData: pixelData,eColor: rgbType, eType: UInt8(eType), binType: UInt8(binType), boardType: boardType, width: width, height: height)
                
                //ImageConvertor.eBin(fromPNGData: srcData, eColor: "rgb888", eType: 0, binType: 1)
                //ImageConvertor.eBin(fromPNGData: srcData, eColor: "rgb888", eType: 0, binType: 1)
                if let resultData = convertedResult{
                    SFLog.i("convert complete.length: \(resultData.count)")
                    if(resultData.count == 0){
                        self.notifyMsg(msg: "转换结果为0字节,下一个...")
                        let next = index + 1;
                        convertQueue.async {
                            self.beginConvert(files: allFiles, index: next)
                        }
                        return
                    }
                    //PrintToHex(prefixContent: "转换后Image", data: resultData)
                    let msg = String.init(format: "转换成功,原始length=%d,转换后长度=%d", srcData.count,resultData.count)
                    let msgi = "converting...\(index)/\(allFiles.count)"
                    self.notifyMsg(msg: msgi)
                    let filename = getConvertedName(fileUrl)
                    
                    let writeFileUrl = targetDirUrl.appendingPathComponent(filename)
                    
                    do {
                        try resultData.write(to: writeFileUrl);
                        let next = index + 1
                        
                        convertQueue.async {
                            self.beginConvert(files: allFiles, index: next)
                        }
                    }catch{
                        let msg = "write file error.\(error)"
                        SFLog.e(msg)
                        self.notifyFail(msg: msg)
                    }
                    
                }else{
                    SFLog.e("EZip 转换失败")
                    let msg = String.init(format: "转换失败,原始length=%d", srcData.count)
                    SFBugly.reportError(errorCode: .EZIPFail, errorMsg: "EZip 转换失败")
                    self.notifyFail(msg: msg)
                }
            }
            catch {
                let msg = "ezip test error.\(error)"
                SFLog.e(msg)
                self.notifyFail(msg: msg)
            }
        }
        
    }

}


