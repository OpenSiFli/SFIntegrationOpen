//
//  SFFileDownloader.swift
//  SFIntegration
//  负责管理测试需要的资源文件下载
//  Created by Sean on 2023/8/21.
//

import UIKit
import Tiercel

protocol SFFileDownloaderDelegate:NSObjectProtocol{
    func fileDownloaderAllTaskDone()
    func fileDownloader(_ fileDownloader:SFFileDownloader, onFailure url:String,error:String?)
    func fileDownloader(_ fileDownloader:SFFileDownloader, onSuccess url:String,filePath:String)
    func fileDownloader(_ fileDownloader:SFFileDownloader, onProcess url:String,percent:Float)
    func fileDownloader(_ fileDownloader:SFFileDownloader, onLog:String)
}


class SFFileDownloader: NSObject {
    weak var delegate:SFFileDownloaderDelegate?
   
    var sessionManager:SessionManager?
    var urlsToDown:Array<String> = Array<String>.init()
    var currentDownIndex:Int = 0
    
    override init() {
        var config = SessionConfiguration.init()
      
        sessionManager = SessionManager("sfdownloader", configuration: config)
    }
    
    
    /// 下载多个资源文件
    /// - Parameter urls: 资源文件地址列表
    func downloadUrls(_ urls:Array<String>){
        self.urlsToDown.removeAll()
        self.currentDownIndex = 0;
        self.urlsToDown.append(contentsOf: urls)
        self.beginDownload()
    }
    
    private func beginDownload(){
        if(self.urlsToDown.count == 0){
            self.delegate?.fileDownloader(self, onLog: "file list is empty")
            self.delegate?.fileDownloaderAllTaskDone()
            return;
        }
        if self.currentDownIndex >= self.urlsToDown.count {
            self.delegate?.fileDownloaderAllTaskDone()
            return
        }
        let url = self.urlsToDown[self.currentDownIndex]
        self.downloadUrl(url)
    }
    
    private func downloadUrl(_ url:String){
        let task = sessionManager?.download(url);
        task?.progress(onMainQueue: true) { (task) in
            let progress = task.progress.fractionCompleted
            print("下载中, 进度：\(progress)")
            self.delegate?.fileDownloader(self, onProcess:url, percent: Float(progress))
        }.success { (task) in
            self.delegate?.fileDownloader(self, onLog: "dowonload complete.url=\(url),fileName=\(task.fileName)")
            self.delegate?.fileDownloader(self, onSuccess: url,filePath: task.filePath)
            self.currentDownIndex += 1
            self.beginDownload()
        }.failure { (task) in
            print("下载失败")
            self.delegate?.fileDownloader(self, onFailure: url, error: "下载失败")
        }
    }
}
