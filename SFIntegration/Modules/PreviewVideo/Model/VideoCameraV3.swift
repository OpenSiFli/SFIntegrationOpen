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
import SifliPreviewSDK


class VideoCameraV3: NSObject,AVCaptureVideoDataOutputSampleBufferDelegate
{
    let captureSession = AVCaptureSession()
    var currentDevice: AVCaptureDevice?
    var videoFileOutput: AVCaptureMovieFileOutput?
    var cameraPreviewLayer: AVCaptureVideoPreviewLayer?
    var videoDataOutput : AVCaptureVideoDataOutput?
    let videoDataQueue = DispatchQueue.global()
    public var isMakeJpg:Bool = false
    var imgView:UIImageView?
    
    // ✅ 新增方法：获取后置摄像头（兼容所有设备）
        private func getBackCamera() -> AVCaptureDevice? {
            // 方案1：使用 default 方法（最简单，iOS 10+）
            if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) {
                return device
            }
            
            var deviceTypes: [AVCaptureDevice.DeviceType] = [
                .builtInWideAngleCamera,
                .builtInTelephotoCamera
            ]
            // 方案2：如果方案1失败，遍历所有摄像头类型（兼容性最好）
            if #available(iOS 13.0, *) {
                 deviceTypes = [
                    .builtInWideAngleCamera,
                    .builtInUltraWideCamera,
                    .builtInTelephotoCamera,
                    .builtInDualCamera,
                    .builtInDualWideCamera,
                    .builtInTripleCamera,
                    .builtInTrueDepthCamera
                ]
            }
            
            let discoverySession = AVCaptureDevice.DiscoverySession(
                deviceTypes: deviceTypes,
                mediaType: .video,
                position: .back
            )
            
            // 优先返回广角摄像头（主摄）
            if let wideAngleDevice = discoverySession.devices.first(where: { $0.deviceType == .builtInWideAngleCamera }) {
                return wideAngleDevice
            }
            
            // 如果没有广角，返回第一个可用的后置摄像头
            return discoverySession.devices.first
        }
        
        // ✅ 新增方法：获取前置摄像头（备用）
        private func getFrontCamera() -> AVCaptureDevice? {
            if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) {
                return device
            }
            
            var deviceTypes: [AVCaptureDevice.DeviceType] = [
                .builtInWideAngleCamera
            ]
            if #available(iOS 11.1, *) {
                 deviceTypes = [
                    .builtInWideAngleCamera,
                    .builtInTrueDepthCamera
                ]
            }
            
            let discoverySession = AVCaptureDevice.DiscoverySession(
                deviceTypes: deviceTypes,
                mediaType: .video,
                position: .front
            )
            
            return discoverySession.devices.first
        }
    
    public func startPriview(view:UIView){
        if(captureSession.isRunning){
            return
        }
        captureSession.sessionPreset = AVCaptureSession.Preset.high
        videoDataOutput = AVCaptureVideoDataOutput()
        // 🔧 添加这一行：强制指定像素格式 kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
//        videoDataOutput?.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        videoDataOutput?.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange]
        videoDataOutput?.setSampleBufferDelegate(self, queue: videoDataQueue)
        //取得預設相機
        
        // ✅ 修改：统一获取后置摄像头的方法（兼容所有iOS设备）
               currentDevice = getBackCamera()
               
               if(currentDevice == nil){
                   // 如果没有后置摄像头，才使用前置
                   currentDevice = getFrontCamera()
               }
//        if let device = AVCaptureDevice.default(AVCaptureDevice.DeviceType.builtInDuoCamera, for: AVMediaType.video, position: AVCaptureDevice.Position.back)/*position: .back*/ {
//            
//            //iPhone7 plus 內建雙鏡頭，針對雙鏡頭相機就使用builtInDuoCamera
//            currentDevice = device
//        } else if let device = AVCaptureDevice.default(AVCaptureDevice.DeviceType.builtInWideAngleCamera,for: AVMediaType.video, position: .front) {
//            //單一個鏡頭裝置
//            currentDevice = device
//        }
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
        SFPreviewImageManager.shared().previewVideoSample(sampleBuffer);
//        }
        //        }
        
        
        
    }
    
    
}
