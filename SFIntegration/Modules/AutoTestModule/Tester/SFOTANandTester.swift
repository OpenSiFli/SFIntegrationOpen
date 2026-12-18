//
//  SFOTATester.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/21.
//

import UIKit
import SifliOTAManagerSDK
import CoreBluetooth

class SFOTANandTester: SFAutoTester,SFOTAManagerDelegate,SFFileDownloaderDelegate,SFOTALogManagerDelegate {
    let manager = SFOTAManager.share
    private var otaStatus:OTAStatus = .none
    private var currentTask:SFAutoTestNandTask?
    private var fileDownloader:SFFileDownloader?
    
    override func startCommand(_ cmd: SFAutoTestCommand) {
        self.fileDownloader = SFFileDownloader.init()
        self.fileDownloader?.delegate = self;
        manager.delegate = self;
        SFOTALogManager.share.logEnable = false;
        SFOTALogManager.share.delegate = self;
        if cmd.type == .otaNand{
            if let task:SFAutoTestNandTask = cmd as? SFAutoTestNandTask{
                self.otaStatus = .starting
                self.addNewLog(content: "准备开始Nand OTA...")
                self.currentTask = task
//
                if let urlsToDownload = self.currentTask?.urlsToDownload() {
                    self.fileDownloader?.downloadUrls(urlsToDownload)
                }else{
                    SFLog.e("❌没有可供测试的文件清单")
                }
            }else{
                SFLog.e("❌nand测试任务转换失败")
            }
        }else{
            SFLog.e("❌错误的测试任务类型:\(String(describing: cmd.type)),此处需要otaNand")
        }
    }
    
    override func stop() -> SFAutoTestResponse{
        SFLog.i("STOP here")
        self.manager.stop()
        let rsp = SFAutoTestSimpleResponse.init(state: .success)
        rsp.requestType = .stopAll
        return rsp
    }
    
    override func currentTaskId() -> String? {
        return self.currentTask?.taskId
    }
    
    private func startOTA(){
        guard let identifier = currentTask?.deviceIdentifier else{
            let msg = "❌目标设备不存在"
            SFLog.e(msg)
            self.delegate?.autoTester(self, onResult: false, error:"❌目标设备不存在",task: self.currentTask!,rsp: makeFailRsp(msg: msg))
            return
        }
        self.delegate?.autoTester(self, willBeginOnDevice: identifier)
        var resURL:URL? = nil
        var ctrlURL:URL? = nil
        var tryResume = false
        var freq:UInt8 = 4
        if let resUrl = currentTask?.resourceZipUrl{
            if let resFilePath = SFFileCacheManager.share.getCache(url: resUrl) {
                resURL = URL.init(fileURLWithPath: resFilePath)
            }
        }
        
        if let ctrlUrl = currentTask?.ctrlFileUrl {
            if let ctrlFilePath = SFFileCacheManager.share.getCache(url: ctrlUrl) {
                ctrlURL = URL.init(fileURLWithPath: ctrlFilePath)
            }
        }
        var imageFileArray = Array<SFNandImageFileInfo>.init()
        if let imageFiles = currentTask?.imageFileInfos {
            for imageFile in imageFiles {
                if let fileURL = self.convertUrlToLocalURL(url: imageFile.fileUrl) {
                    let imageId = NandImageID.init(rawValue: UInt16(imageFile.imageType ?? 0))
                    let imageFileInfo = SFNandImageFileInfo.init(path: fileURL, imageID: imageId!)
                    imageFileArray.append(imageFileInfo)
                }
            }
        }
        
        if let resume = currentTask?.tryResume {
            tryResume = resume
        }
        
        if let frequncy = currentTask?.responseFrequency {
            freq = UInt8(frequncy)
        }
        if ctrlURL == nil {
            let msg = "❌缺少控制文件，测试结束"
            SFLog.e(msg)
            self.delegate?.autoTester(self, onResult: false, error: msg,task: currentTask!,rsp: makeFailRsp(msg: msg))
            return
        }
        
        if imageFileArray.count == 0 {
            let msg = "❌缺少ImageFiles，测试结束";
            SFLog.e(msg)
            self.delegate?.autoTester(self, onResult: false, error:msg,task: currentTask!,rsp: makeFailRsp(msg: msg))
            return
        }
        
        self.manager.startOTANand(targetDeviceIdentifier: identifier, resourcePath: resURL, controlImageFilePath: ctrlURL, imageFileInfos: imageFileArray, tryResume: tryResume, imageResponseFrequnecy: freq)
    }
    
    private func convertUrlToLocalURL(url:String?) -> URL?{
        if let urlStr = url {
            if let filePath = SFFileCacheManager.share.getCache(url: urlStr) {
                let fileURL = URL.init(fileURLWithPath: filePath)
                return fileURL
            }
        }
        return nil
    }
    
    func makeSucRsp() ->SFAutoTestOTARespnose{
        let rsp = SFAutoTestOTARespnose.init(state: .success, taskId: currentTask?.taskId ?? "", sdkVersion: SFOTAManager.SDKVersion)
        rsp.requestType = .otaNand
        return rsp
    }
    
    func makeFailRsp(msg:String) -> SFAutoTestOTARespnose{
        let rsp = SFAutoTestOTARespnose.init(state: .fail, taskId: currentTask?.taskId ?? "", sdkVersion: SFOTAManager.SDKVersion)
        rsp.msg = msg
        rsp.requestType = .otaNand
        return rsp
    }
    
    func makeFailRsp(msg:String,error:SFOTAError) -> SFAutoTestOTARespnose{
        let rsp = SFAutoTestOTARespnose.init(state: .fail, taskId: currentTask?.taskId ?? "", sdkVersion: SFOTAManager.SDKVersion)
        rsp.msg = msg
        rsp.error = "\(error.debugDescription)"
        rsp.requestType = .otaNand
        return rsp
    }
   
    
    private func addNewLog(content:String) {
        self.delegate?.autoTester(self, onLog: content);
    }
    
    func otaManager(manager: SFOTAManager, updateBleState state: BleCoreManagerState) {
        SFLog.i("OTAManager蓝牙状态更新:\(state)")
        self.addNewLog(content: "蓝牙状态更新:\(state)")
    }
    func otaManager(manager: SFOTAManager, stage: SFOTAProgressStage, totalBytes: Int, completedBytes: Int) {
        var newStatus:OTAStatus = self.otaStatus
        var stageName = ""
        if stage == .nand_res {
            stageName = "NandResource"
            newStatus = .nandRes
        }else if stage == .nand_image {
            stageName = "NandImage"
            newStatus = .nandHCPU
        }else if stage == .nor {
            stageName = "Nor"
            newStatus = .nor
        }
        if self.otaStatus != newStatus {
            
            self.otaStatus = newStatus
            
            //状态有更新，UI中需要进行展示
            var log:String?
            switch newStatus {
            case .nandRes:
                log = "开始发送Nand Resource..."
            case .nandHCPU:
                log = "开始发送Nand HCPU..."
            case .nor:
                log = "开始发送Nor..."
            default: break
            }
            if let l = log {
                self.addNewLog(content: l)
                SFLog.i(l)
            }
        }
       
         let percent = Float(completedBytes) / Float(totalBytes);
        self.delegate?.autoTester(self, progress: percent, name: stageName)
    }
    func otaManager(manager: SFOTAManager, complete error: SFOTAError?) {
        
        self.otaStatus = .none
        
        var log = ""
        if let err = error {
            log = "NandOTA失败:\(err.errorDes)"
            SFLog.e(log)
            SFBugly.reportError(errorCode: .OTANandSendFail, errorMsg: log)
            self.delegate?.autoTester(self, onResult: false, error: log, task: currentTask!, rsp: makeFailRsp(msg: log,error: err))
        }else{
            log = "NandOTA成功!"
            self.delegate?.autoTester(self, onResult: true, error: nil, task: currentTask!, rsp: makeSucRsp())
        }
        SFLog.i(log)
        self.addNewLog(content: log)
        
    }
    
    //SFOTALogManagerDelegate
    func otaLogManager(manager: SifliOTAManagerSDK.SFOTALogManager, onLog log:SFOTALogModel!, logLevel level:OTALogLevel) {
        SFLog.msg(log.message,level: .info)
    }
    
    //MARK: SFFileDownloaderDelegate
    func fileDownloaderAllTaskDone(){
        SFLog.i("✅所有文件下载完毕")
        self.startOTA()
    }
    func fileDownloader(_ fileDownloader:SFFileDownloader, onFailure url:String,error:String?){
        self.delegate?.autoTester(self, onLog: "❌下载失败:\(url)")
    }
    func fileDownloader(_ fileDownloader:SFFileDownloader, onSuccess url:String,filePath:String){
        SFFileCacheManager.share.add(url: url, value: filePath)
        SFLog.i("下载成功:\(url),path=\(filePath)")
        self.delegate?.autoTester(self, onLog: "下载成功:\(url)")
    }
    func fileDownloader(_ fileDownloader:SFFileDownloader, onProcess url:String,percent:Float){
        self.delegate?.autoTester(self, progress: percent, name: "下载文件")
    }
    func fileDownloader(_ fileDownloader:SFFileDownloader, onLog:String){
        self.delegate?.autoTester(self, onLog: onLog)
    }
}
