//
//  VideoCamera.swift
//  SFIntegration
//
//  Created by Sean on 2023/11/4.
//

import UIKit
import AVFoundation
import AVKit
import MediaPlayer
import SFWatchfaceSDK


class VideoCamera: NSObject,AVCaptureVideoDataOutputSampleBufferDelegate
{
    let captureSession = AVCaptureSession()
    var currentDevice: AVCaptureDevice?
    var videoFileOutput: AVCaptureMovieFileOutput?
    var cameraPreviewLayer: AVCaptureVideoPreviewLayer?
    var videoDataOutput : AVCaptureVideoDataOutput?
    let videoDataQueue = DispatchQueue.global()
    public var isMakeJpg:Bool = false
    var imgView:UIImageView?
    
    
    
    public func startPriview(view:UIView){
        if(captureSession.isRunning){
            return
        }
        captureSession.sessionPreset = AVCaptureSession.Preset.high
        videoDataOutput = AVCaptureVideoDataOutput()
        videoDataOutput?.setSampleBufferDelegate(self, queue: videoDataQueue)
        //取得預設相機
        
        
        if let device = AVCaptureDevice.default(AVCaptureDevice.DeviceType.builtInDuoCamera, for: AVMediaType.video, position: AVCaptureDevice.Position.back)/*position: .back*/ {
            
            //iPhone7 plus 內建雙鏡頭，針對雙鏡頭相機就使用builtInDuoCamera
            currentDevice = device
        } else if let device = AVCaptureDevice.default(AVCaptureDevice.DeviceType.builtInWideAngleCamera,for: AVMediaType.video, position: .front) {
            //單一個鏡頭裝置
            currentDevice = device
        }
        if(currentDevice == nil){
            return
        }
        
        //取得輸入資料源
        guard let captureDeviceInput = try? AVCaptureDeviceInput(device: currentDevice!) else {
            return
        }
        
        /* 設置輸出的session來擷取影片->用來將資料儲存至QuickTime影片檔
         * maxRecordeDuration 設定最長錄製時間
         */
        //        videoFileOutput = AVCaptureMovieFileOutput()
        //        let preferredTimeScale: Int32 = 1
        //        videoFileOutput?.maxRecordedDuration = CMTime(seconds: 6.2, preferredTimescale: preferredTimeScale)
        
        captureSession.addInput(captureDeviceInput)
        //        captureSession.addOutput(videoFileOutput)
        if(self.captureSession.canAddOutput(videoDataOutput!)){
            self.captureSession.addOutput(videoDataOutput!);
        }
        
        //提供相機預覽
        cameraPreviewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
       
        cameraPreviewLayer?.videoGravity = AVLayerVideoGravity.resizeAspectFill
        cameraPreviewLayer?.frame = CGRect(x: 0, y: 0, width: view.frame.width, height: view.frame.height)
        view.layer.addSublayer(cameraPreviewLayer!)
        view.layer.masksToBounds = true
        //將相機按鈕帶到前面
        captureSession.startRunning()
    }
    
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection){
        //        if(!isMakeJpg){
        
//        let image = CovertVideoToImage.image(from: sampleBuffer,fitTo: CGSize(width: 500, height: 500));
//        if let data = image.jpegData(compressionQuality: 0.5){
            if #available(iOS 13.0, *) {
//                SFLog.i("sampleBuffer size=\(sampleBuffer.totalSampleSize),jpg size=\(data.count),width=\(image.size.width),height=\(image.size.height)")
            } else {
                // Fallback on earlier versions
            }
            DispatchQueue.main.async {
                if let img = self.imgView {
                    
//                    img.image = image;
                }
               
            }
            isMakeJpg = true;
        SFPreviewVideoManager.shared().previewVideoSample(sampleBuffer);
//        }
        //        }
        
        
        
    }
    
    
}
