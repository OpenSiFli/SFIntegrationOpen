//
//  SFDiaplateTester.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/21.
//

import UIKit
import SFDialPlateSDK
import CoreBluetooth

class SFDiaplateTester: SFAutoTester,SFDialPlateManagerDelegate,SFFileDownloaderDelegate,SFLogManagerDelegate {
  
    let manager = SFDialPlateManager.share
    private var fileDownloader:SFFileDownloader?
    private var currentTask:SFAutoTestWatchFaceTask?
    
    override func startCommand(_ cmd: SFAutoTestCommand) {
        self.fileDownloader = SFFileDownloader.init()
        self.fileDownloader?.delegate = self;
        manager.delegate = self;
        SFLogManager.share.openLog = false;
        SFLogManager.share.delegate = self;
        if cmd.type == .watchFace{
            if let task:SFAutoTestWatchFaceTask = cmd as? SFAutoTestWatchFaceTask{
                self.addNewLog(content: "准备开始推送WatchFace...")
                self.currentTask = task
//
                if let urlsToDownload = self.currentTask?.urlsToDownload() {
                    self.fileDownloader?.downloadUrls(urlsToDownload)
                }else{
                    SFLog.e("❌没有可供测试的文件清单")
                }
            }else{
                SFLog.e("❌WatchFace测试任务转换失败")
            }
        }else{
            SFLog.e("❌错误的测试任务类型:\(String(describing: cmd.type)),此处需要WatchFace")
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
    
    func startWatchFace(){
        guard let identifier = currentTask?.deviceIdentifier else{
            let msg = "❌目标设备不存在"
            SFLog.e(msg)
            self.delegate?.autoTester(self, onResult: false, error:msg,task: self.currentTask!,rsp: makeFailRsp(msg: msg))
            return
        }
        guard let fileType = currentTask?.fileType else {
            let msg = "❌未指定文件类型"
            SFLog.e(msg)
            self.delegate?.autoTester(self, onResult: false, error:msg,task: self.currentTask!,rsp: makeFailRsp(msg: msg))
            return
        }
        
        guard let fileURL = convertUrlToLocalURL(url: currentTask?.fileUrl) else {
            let msg = "❌未指定任务文件或者下载失败:url=\(String(describing: currentTask?.fileUrl))"
            SFLog.e(msg)
            self.delegate?.autoTester(self, onResult: false, error:msg,task: self.currentTask!,rsp: makeFailRsp(msg: msg))
            return
        }
        
        var fileSliceLength = 1024
        if let slice = currentTask?.maxFileSliceLength {
            fileSliceLength = slice
        }
        
        var withCRCAlign = false
        if let crcAlign = currentTask?.withByteAlign {
            withCRCAlign = crcAlign
        }
        
        
        manager.pushDialPlate(devIdentifier: identifier, type:fileType, zipPath: fileURL, maxFileSliceLength: fileSliceLength,withByteAlign: withCRCAlign)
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
    
    private func addNewLog(content:String) {
        self.delegate?.autoTester(self, onLog: content);
    }
    
    func makeSucRsp() ->SFAutoTestWatchFaceResponse{
        let rsp = SFAutoTestWatchFaceResponse.init(state: .success, taskId: currentTask?.taskId ?? "", sdkVersion: SFDialPlateManager.SDKVersion)
        rsp.requestType = .watchFace
        return rsp
    }
    
    func makeFailRsp(msg:String) -> SFAutoTestWatchFaceResponse{
        let rsp = SFAutoTestWatchFaceResponse.init(state: .fail, taskId: currentTask?.taskId ?? "", sdkVersion: SFDialPlateManager.SDKVersion)
        rsp.msg = msg
        rsp.requestType = .watchFace
        return rsp
    }
    
    func makeFailRsp(msg:String,error:SFError) -> SFAutoTestWatchFaceResponse{
        let rsp = SFAutoTestWatchFaceResponse.init(state: .fail, taskId: currentTask?.taskId ?? "", sdkVersion: SFDialPlateManager.SDKVersion)
        rsp.msg = msg
        rsp.error = "\(error.description)"
        rsp.requestType = .watchFace
        return rsp
    }
    
    //SFDialPlateManagerDelegate
    func dialPlateManager(manager: SFDialPlateManager, didUpdateBLEState bleState: DPBleCoreManagerState) {
        let log = "SFDialPlateManager蓝牙状态改变: \(bleState.rawValue)"
        SFLog.i(log)
        self.delegate?.autoTester(self, onLog: log)
    }
    func dialPlateManager(manager: SFDialPlateManager, progress: Int) {
        NSLog("表盘推送进度: \(progress)%")
        let percent = Float(progress)/100
        self.delegate?.autoTester(self, progress: percent, name: "表盘推送")
    }
    func dialPlateManager(manager: SFDialPlateManager, complete error: SFError?) {
        if let err = error {
            let log = "❌推送失败:\(err)"
            SFLog.e(log)
            let rsp = makeFailRsp(msg: log,error: err)
            if(err.errType == .ErrorCode){
                rsp.devCode = err.devErrorCode?.intValue
                rsp.msg = "\(log),devmsg=\(err.devErrorMsg())"
            }
            self.delegate?.autoTester(self, onResult: false, error: log, task: currentTask!, rsp:rsp )
            SFBugly.reportError(errorCode: .DiallateSendFail, errorMsg: log)
            return
        }
        self.delegate?.autoTester(self, onResult: true, error: nil, task: currentTask!, rsp: makeSucRsp())
        SFLog.i("✅表盘推送成功")
       
    }
    
    func sfLogManager(manager: SFDialPlateSDK.SFLogManager, onLog log: SFDialPlateSDK.SFCommonLogModel!, logLevel level: SFDialPlateSDK.DialPlateLogLevel) {
        SFLog.msg(log.message,level: .info)
    }
    
    //MARK: SFFileDownloaderDelegate
    func fileDownloaderAllTaskDone(){
        SFLog.i("✅所有文件下载完毕")
        self.startWatchFace()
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
