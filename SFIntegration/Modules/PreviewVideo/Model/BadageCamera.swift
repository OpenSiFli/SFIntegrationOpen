//
//  BadageCamera.swift
//  SFIntegration
//
//  Created by Sean on 2026/7/15.
//

import UIKit
import AVFoundation
import AVKit
import MediaPlayer
import SifliPreviewSDK
import Photos

// MARK: - 相机模式枚举
enum CameraMode: UInt32 {
    case timeLapse = 1   // 延时摄影
    case video = 2       // 视频
    case photo = 3       // 照片
    case portrait = 4    // 人像
    case night = 5       // 夜景
}

enum BadageState: UInt32 {
    case videoPreview = 1   // 视频预览中
    case recording = 3      // 录制中
    case photoPreview = 4   // 拍照预览中
    case takePhotoDone = 6  // 拍照完成
}

// MARK: - 相机状态枚举
enum CameraStatus {
    case idle                // 空闲
    case previewing          // 预览中
    case recording           // 录制中
    case capturing           // 拍照中
    case timeLapseRecording  // 延时摄影录制中
}

// MARK: - 相机错误枚举
enum BadageCameraError: Error {
    case cameraUnavailable
    case sessionConfigurationFailed
    case photoOutputUnavailable
    case movieOutputUnavailable
    case recordingAlreadyStarted
    case timeLapseAlreadyStarted
    case timeLapseWriterFailed
}

protocol BadageCameraDelegate: NSObjectProtocol {
    func badageCamera(camera: BadageCamera, onPhotoCaptureCompletion image: UIImage?, error: Error?)
    func badageCamera(camera: BadageCamera, onVideoRecordingCompletion url: URL?, error: Error?)
    func badageCamera(camera: BadageCamera, onTimeLapseCompletion url: URL?, error: Error?)
    func badageCamera(camera: BadageCamera, onRecordingTimer time: TimeInterval)
    func badageCamera(camera: BadageCamera, onTimeLapseTimer time: TimeInterval)
    func badageCamera(camera: BadageCamera, onStatusChanged mode: CameraMode, status: CameraStatus)
}

class BadageCamera: NSObject {
    
    // MARK: - Delegate
    public weak var delegate: BadageCameraDelegate?
    
    // MARK: - Singleton
    override init() {
        super.init()
        setupNotifications()
    }
    
    deinit {
        stopPreview()
        NotificationCenter.default.removeObserver(self)
        print("BadageCamera deinit ✅")
    }
    
    // MARK: - Session
    private let captureSession = AVCaptureSession()
    private var currentDevice: AVCaptureDevice?
    private var currentInput: AVCaptureDeviceInput?
    
    // MARK: - Outputs
    private var videoDataOutput: AVCaptureVideoDataOutput?
    private var photoOutput: AVCapturePhotoOutput?
    private var movieFileOutput: AVCaptureMovieFileOutput?
    
    // MARK: - Preview
    private var cameraPreviewLayer: AVCaptureVideoPreviewLayer?
    private weak var previewView: UIView?
    public var debugImageView: UIImageView?
    
    // MARK: - Status
    private(set) var currentMode: CameraMode = .photo {
        didSet {
            notifyStatusChanged()
        }
    }
    
    private(set) var status: CameraStatus = .idle {
        didSet {
            notifyStatusChanged()
        }
    }
    
    // MARK: - Data Queue
    private let videoDataQueue = DispatchQueue(label: "com.sf.badageCamera.videoQueue")
    private let photoDataQueue = DispatchQueue(label: "com.sf.badageCamera.photoQueue")
    
    // MARK: - 延时摄影相关（新实现）
    private var timeLapseInterval: TimeInterval = 0.5
    private var timeLapseLastCaptureTime: TimeInterval = 0
    private var timeLapseFrameCount: Int = 0
    
    // 视频写入器
    private var timeLapseVideoWriter: AVAssetWriter?
    private var timeLapseVideoWriterInput: AVAssetWriterInput?
    private var timeLapsePixelBufferAdaptor: AVAssetWriterInputPixelBufferAdaptor?
    private var timeLapseIsWriting: Bool = false
    private var timeLapseStartTime: CMTime?
    private var timeLapseStartTimeDate: Date?
    private var timeLapseOutputURL: URL?
    
    // 帧缓存（用于生成缩略图或调试）
    private var timeLapseLatestImage: UIImage?
    
    // MARK: - 录制时间管理
    private var recordingTimer: Timer?
    private var recordingDuration: TimeInterval = 0
    private var recordingStartTime: Date?
    private var recordedVideoURL: URL?
    
    // MARK: - 后台标志
    private var isEnteringBackground = false
    public var isExiting: Bool = false
    
    public var currentRecordingDuration: TimeInterval {
        if isRecording(), let startTime = recordingStartTime {
            return Date().timeIntervalSince(startTime)
        }
        return recordingDuration
    }
    
    private func startRecordingTimer() {
        self.recordingStartTime = Date()
        recordingTimer?.invalidate()
        let timer = Timer.scheduledTimer(
            timeInterval: 1.0,
            target: self,
            selector: #selector(updateRecordingTime),
            userInfo: nil,
            repeats: true
        )
        // 🔥 关键：加入 CommonModes，使其在滚动等场景下仍能触发
        RunLoop.current.add(timer, forMode: .common)
        recordingTimer = timer
    }
    
    private func stopRecordingTimer() {
        recordingTimer?.invalidate()
        recordingTimer = nil
        recordingStartTime = nil
    }
    
    @objc private func updateRecordingTime() {
        let duration = self.currentRecordingDuration
        delegate?.badageCamera(camera: self, onRecordingTimer: duration)
    }
    
    /// 更新延时摄影时间
    @objc private func updateTimeLapseTime() {
        guard status == .timeLapseRecording,
              let startTime = timeLapseStartTimeDate else {
            return
        }
        
        let duration = Date().timeIntervalSince(startTime)
        DispatchQueue.main.async {
            self.delegate?.badageCamera(camera: self, onTimeLapseTimer: duration)
        }
        
    }
    
    public var formattedRecordingTime: String {
        let minutes = Int(currentRecordingDuration) / 60
        let seconds = Int(currentRecordingDuration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    public func formattedRecordingTime1(time:TimeInterval)->String{
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // MARK: - 通知管理
    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleSessionInterruption),
            name: .AVCaptureSessionWasInterrupted,
            object: captureSession
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleSessionInterruptionEnded),
            name: .AVCaptureSessionInterruptionEnded,
            object: captureSession
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleSessionRuntimeError),
            name: .AVCaptureSessionRuntimeError,
            object: captureSession
        )
    }
    
    private func notifyStatusChanged() {
        delegate?.badageCamera(camera: self, onStatusChanged: currentMode, status: status)
    }
    
    // MARK: - App 生命周期接口（由外部 ViewController 调用）
    
    /// App 进入后台时调用
    public func applicationDidEnterBackground() {
        print("📱 BadageCamera: App 进入后台")
        
        // 标记进入后台，用于录制回调中判断
        self.isEnteringBackground = true
        
        // 如果正在录制视频，自动停止（不立即回调，等待系统回调）
        if status == .recording {
            print("⏹ 后台自动停止视频录制")
            stopRecording()
        }
        
        // 如果正在延时摄影，自动停止（不立即回调，等待写入完成回调）
        if status == .timeLapseRecording {
            print("⏹ 后台自动停止延时摄影")
            stopTimeLapse()
        }
        
        // ✅ 关键修复：立即停止 Session，避免进入"待恢复"状态
            // 使用同步方式停止，确保进入后台时 Session 已完全停止
            if captureSession.isRunning {
                print("⏹ 主动停止 Session（同步）")
                captureSession.stopRunning()
                print("✅ Session 已停止")
            }
    }
    
    /// App 即将进入前台时调用
    public func applicationWillEnterForeground() {
        print("📱 BadageCamera: App 即将进入前台")
        // 标记需要恢复会话（由 applicationDidBecomeActive 实际执行恢复）
    }
    
    /// App 已激活时调用
    public func applicationDidBecomeActive() {
        print("📱 BadageCamera: App 已激活")
        if isExiting {
            print("⏭ 正在退出页面，跳过会话恢复")
            return
        }
        
        // 如果处于预览状态且会话未运行，重启会话
        if (status == .previewing || status == .idle) && !captureSession.isRunning {
            print("🔄 恢复会话...")
            DispatchQueue.global().async { [weak self] in
                guard let self = self else { return }
                self.captureSession.startRunning()
                DispatchQueue.main.async {
                    self.status = .previewing
                    print("✅ 会话已恢复")
                }
            }
        }
    }
    
    // MARK: - 设备获取
    private func getBackCamera() -> AVCaptureDevice? {
        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) {
            return device
        }
        
        var deviceTypes: [AVCaptureDevice.DeviceType] = [.builtInWideAngleCamera, .builtInTelephotoCamera]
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
        
        if let wideAngleDevice = discoverySession.devices.first(where: { $0.deviceType == .builtInWideAngleCamera }) {
            return wideAngleDevice
        }
        return discoverySession.devices.first
    }
    
    private func getFrontCamera() -> AVCaptureDevice? {
        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) {
            return device
        }
        
        var deviceTypes: [AVCaptureDevice.DeviceType] = [.builtInWideAngleCamera]
        if #available(iOS 11.1, *) {
            deviceTypes = [.builtInWideAngleCamera, .builtInTrueDepthCamera]
        }
        
        let discoverySession = AVCaptureDevice.DiscoverySession(
            deviceTypes: deviceTypes,
            mediaType: .video,
            position: .front
        )
        return discoverySession.devices.first
    }
    
    private func getTelephotoCamera() -> AVCaptureDevice? {
        if #available(iOS 10.0, *) {
            return AVCaptureDevice.default(.builtInTelephotoCamera, for: .video, position: .back)
        }
        return nil
    }
    
    // MARK: - 权限检查
    public class func checkCameraPermission(completion: @escaping (Bool) -> Void) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            completion(true)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        case .denied, .restricted:
            completion(false)
        @unknown default:
            completion(false)
        }
    }
    
    public class func checkMicrophonePermission(completion: @escaping (Bool) -> Void) {
        switch AVAudioSession.sharedInstance().recordPermission {
        case .granted:
            completion(true)
        case .undetermined:
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        case .denied:
            completion(false)
        @unknown default:
            completion(false)
        }
    }
    
    // MARK: - 配置相机
    private func configureSession() throws {
        captureSession.beginConfiguration()
        defer {
            captureSession.commitConfiguration()
        }
        
        for input in captureSession.inputs {
            captureSession.removeInput(input)
        }
        for output in captureSession.outputs {
            captureSession.removeOutput(output)
        }
        
        currentDevice = getBackCamera()
        if currentDevice == nil {
            currentDevice = getFrontCamera()
        }
        guard let device = currentDevice else {
            throw BadageCameraError.cameraUnavailable
        }
        
        let input = try AVCaptureDeviceInput(device: device)
        guard captureSession.canAddInput(input) else {
            throw BadageCameraError.sessionConfigurationFailed
        }
        captureSession.addInput(input)
        currentInput = input
        
        try configureOutputs(for: currentMode)
    }
    
    private func configureOutputs(for mode: CameraMode) throws {
        switch mode {
        case .photo:
            try configurePhotoOutputs()
        case .video:
            try configureVideoOutputs()
        case .timeLapse:
            try configureTimeLapseOutputs()
        case .portrait:
            try configurePortraitOutputs()
        case .night:
            try configureNightOutputs()
        }
    }
    
    private func configurePhotoOutputs() throws {
        captureSession.sessionPreset = .photo
        setupVideoDataOutput()
        
        photoOutput = AVCapturePhotoOutput()
        guard let output = photoOutput, captureSession.canAddOutput(output) else {
            throw BadageCameraError.photoOutputUnavailable
        }
        captureSession.addOutput(output)
        
        setFocusMode(.autoFocus)
        setExposureMode(.autoExpose)
    }
    
    private func configureVideoOutputs() throws {
        captureSession.sessionPreset = .high
        setupVideoDataOutput()
        
        movieFileOutput = AVCaptureMovieFileOutput()
        guard let output = movieFileOutput, captureSession.canAddOutput(output) else {
            throw BadageCameraError.movieOutputUnavailable
        }
        captureSession.addOutput(output)
        
        setFocusMode(.continuousAutoFocus)
        setExposureMode(.continuousAutoExposure)
    }
    
    // MARK: - 延时摄影配置（移除 photoOutput）
    private func configureTimeLapseOutputs() throws {
        captureSession.sessionPreset = .high
        
        // ✅ 只使用视频数据输出，不再使用 photoOutput
        setupVideoDataOutput()
        
        // ❌ 移除 photoOutput，避免快门声
        // photoOutput = AVCapturePhotoOutput()
        // captureSession.addOutput(photoOutput!)
        
        // 锁定对焦和曝光，保持画面一致性
        setFocusMode(.locked)
        setExposureMode(.locked)
    }
    
    private func configurePortraitOutputs() throws {
        captureSession.sessionPreset = .photo
        
        if let telephotoDevice = getTelephotoCamera() {
            try switchCamera(to: telephotoDevice)
        }
        
        setupVideoDataOutput()
        
        photoOutput = AVCapturePhotoOutput()
        guard let output = photoOutput, captureSession.canAddOutput(output) else {
            throw BadageCameraError.photoOutputUnavailable
        }
        captureSession.addOutput(output)
        
        setFocusMode(.autoFocus)
        setExposureMode(.autoExpose)
    }
    
    private func configureNightOutputs() throws {
        captureSession.sessionPreset = .photo
        setupVideoDataOutput()
        
        photoOutput = AVCapturePhotoOutput()
        guard let output = photoOutput, captureSession.canAddOutput(output) else {
            throw BadageCameraError.photoOutputUnavailable
        }
        if #available(iOS 12.0, *) {
            output.isHighResolutionCaptureEnabled = true
        }
        captureSession.addOutput(output)
        
        setFocusMode(.autoFocus)
        setExposureMode(.autoExpose)
    }
    
    private func setupVideoDataOutput() {
        videoDataOutput = AVCaptureVideoDataOutput()
        videoDataOutput?.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarFullRange
        ]
        videoDataOutput?.setSampleBufferDelegate(self, queue: videoDataQueue)
        if let output = videoDataOutput, captureSession.canAddOutput(output) {
            captureSession.addOutput(output)
        }
    }
    
    // MARK: - 切换摄像头
    private func switchCamera(to device: AVCaptureDevice) throws {
        guard let oldInput = currentInput else { return }
        
        captureSession.beginConfiguration()
        defer {
            captureSession.commitConfiguration()
        }
        
        captureSession.removeInput(oldInput)
        let newInput = try AVCaptureDeviceInput(device: device)
        guard captureSession.canAddInput(newInput) else {
            captureSession.addInput(oldInput)
            throw BadageCameraError.sessionConfigurationFailed
        }
        captureSession.addInput(newInput)
        currentInput = newInput
        currentDevice = device
    }
    
    // MARK: - 设备参数设置
    private func setFocusMode(_ mode: AVCaptureDevice.FocusMode) {
        guard let device = currentDevice else { return }
        do {
            try device.lockForConfiguration()
            if device.isFocusModeSupported(mode) {
                device.focusMode = mode
            }
            device.unlockForConfiguration()
        } catch {
            print("Failed to set focus mode: \(error)")
        }
    }
    
    private func setExposureMode(_ mode: AVCaptureDevice.ExposureMode) {
        guard let device = currentDevice else { return }
        do {
            try device.lockForConfiguration()
            if device.isExposureModeSupported(mode) {
                device.exposureMode = mode
            }
            device.unlockForConfiguration()
        } catch {
            print("Failed to set exposure mode: \(error)")
        }
    }
    
    // MARK: - 预览控制
    public func startPreview(in view: UIView) throws {
        guard status == .idle || status == .previewing else {
            return
        }
        
        if captureSession.isRunning {
            return
        }
        
        previewView = view
        try configureSession()
        
        cameraPreviewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        cameraPreviewLayer?.videoGravity = .resizeAspectFill
        cameraPreviewLayer?.frame = view.bounds
        view.layer.addSublayer(cameraPreviewLayer!)
        view.layer.masksToBounds = true
        
        DispatchQueue.global().async {
            self.captureSession.startRunning()
            self.status = .previewing
        }
    }
    
    public func stopPreview() {
        SFLog.i("stopPreview");
        // 停止所有录制
        if status == .recording {
            stopRecording()
        }
        if status == .timeLapseRecording {
            stopTimeLapse()
        }
        
        captureSession.stopRunning()
        SFLog.i("stopPreview captureSession stop");
        status = .idle
        cameraPreviewLayer?.removeFromSuperlayer()
        cameraPreviewLayer = nil
        previewView = nil
        isEnteringBackground = false
    }
    
    public func updatePreviewFrame() {
        guard let view = previewView else { return }
        cameraPreviewLayer?.frame = view.bounds
    }
    
    // MARK: - 模式切换
    public func switchMode(_ mode: CameraMode) -> Bool {
        if status == .recording {
            stopRecording()
        }
        if status == .timeLapseRecording {
            stopTimeLapse()
        }
        
        let wasRunning = captureSession.isRunning
        
        currentMode = mode
        do {
            try configureSession()
        } catch {
            return false
        }
        
        if wasRunning && !captureSession.isRunning {
            captureSession.startRunning()
        }
        status = .previewing
        return true
    }
    
    // MARK: - 拍照
    public func capturePhoto() {
        SFLog.i("capturePhoto")
        guard let photoOutput = photoOutput else {
            delegate?.badageCamera(camera: self, onPhotoCaptureCompletion: nil, error: BadageCameraError.photoOutputUnavailable)
            return
        }
        
        status = .capturing
        
        let settings = AVCapturePhotoSettings()
        
        if currentMode == .portrait {
            // 人像模式配置
        }
        
        if currentMode == .night {
            if #available(iOS 12.0, *) {
                settings.isAutoStillImageStabilizationEnabled = true
            }
        }
        
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
    
    // MARK: - 视频录制
    public func startRecording() -> Bool {
        guard let movieFileOutput = movieFileOutput else {
            return false
        }
        guard !movieFileOutput.isRecording else {
            return false
        }
        guard currentMode == .video else {
            print("Warning: Recording started in non-video mode: \(currentMode)")
            return false
        }
        
        // 重置后台标志
        isEnteringBackground = false
        
        self.startRecordingTimer()
        status = .recording
        
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let fileUrl = paths[0].appendingPathComponent("badage_video_\(Int(Date().timeIntervalSince1970)).mov")
        recordedVideoURL = fileUrl
        movieFileOutput.startRecording(to: fileUrl, recordingDelegate: self)
        return true
    }
    
    public func stopRecording() {
        guard let movieFileOutput = movieFileOutput,
              movieFileOutput.isRecording else {
            return
        }
        self.stopRecordingTimer()
        movieFileOutput.stopRecording()
    }
    
    public func isRecording() -> Bool {
        return movieFileOutput?.isRecording ?? false
    }
    
    // MARK: - 延时摄影（新实现 - 基于视频帧）
    
    /// 开始延时摄影
    /// - Parameter interval: 帧间隔时间（秒），默认 0.5
    /// - Returns: 是否成功开始
    public func startTimeLapse(interval: TimeInterval = 0.5) -> Bool {
        guard status != .timeLapseRecording else {
            return false
        }
        guard currentMode == .timeLapse else {
            print("Warning: TimeLapse started in non-timeLapse mode: \(currentMode)")
            return false
        }
        
        // 重置后台标志
        isEnteringBackground = false
        
        // 重置状态
        timeLapseInterval = interval
        timeLapseLastCaptureTime = 0
        timeLapseFrameCount = 0
        timeLapseIsWriting = false
        timeLapseLatestImage = nil
        
        // 初始化视频写入器
        guard setupTimeLapseVideoWriter() else {
            return false
        }
        
        self.timeLapseStartTimeDate = Date()
        status = .timeLapseRecording
        
        // 锁定对焦和曝光
        setFocusMode(.locked)
        setExposureMode(.locked)
        
        print("✅ 延时摄影已开始，间隔: \(interval)秒")
        return true
    }
    
    /// 停止延时摄影
    public func stopTimeLapse() {
        guard status == .timeLapseRecording else {
            return
        }
        
        status = .previewing
        finishTimeLapseVideo()
    }
    
    // MARK: - 延时摄影 - 视频写入器设置
    private func setupTimeLapseVideoWriter() -> Bool {
        let videoURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
            .first?
            .appendingPathComponent("badage_timelapse_\(Int(Date().timeIntervalSince1970)).mov")
        
        guard let url = videoURL else {
            return false
        }
        
        timeLapseOutputURL = url
        
        do {
            // 使用 1080p 分辨率（横屏尺寸）
            let size = CGSize(width: 1920, height: 1080)
            
            let settings: [String: Any] = [
                AVVideoCodecKey: AVVideoCodecType.h264,
                AVVideoWidthKey: size.width,
                AVVideoHeightKey: size.height,
                AVVideoCompressionPropertiesKey: [
                    AVVideoAverageBitRateKey: 8000000,
                    AVVideoMaxKeyFrameIntervalKey: 30
                ]
            ]
            
            timeLapseVideoWriter = try AVAssetWriter(outputURL: url, fileType: .mov)
            
            timeLapseVideoWriterInput = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
            timeLapseVideoWriterInput?.expectsMediaDataInRealTime = true
            
            // ✅ 关键修复：设置视频变换矩阵，使竖屏视频正确显示
            let transform = getVideoTransform()
            timeLapseVideoWriterInput?.transform = transform
            
            guard let input = timeLapseVideoWriterInput,
                  timeLapseVideoWriter?.canAdd(input) == true else {
                return false
            }
            timeLapseVideoWriter?.add(input)
            
            // 像素缓冲区适配器
            timeLapsePixelBufferAdaptor = AVAssetWriterInputPixelBufferAdaptor(
                assetWriterInput: input,
                sourcePixelBufferAttributes: [
                    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
                    kCVPixelBufferWidthKey as String: size.width,
                    kCVPixelBufferHeightKey as String: size.height
                ]
            )
            
            return true
            
        } catch {
            print("❌ 创建视频写入器失败: \(error)")
            return false
        }
    }

    // MARK: - 计算视频变换矩阵
    private func getVideoTransform() -> CGAffineTransform {
        // 获取当前设备方向
        let deviceOrientation = UIDevice.current.orientation
        let cameraPosition = currentDevice?.position ?? .back
        
        var rotationAngle: CGFloat = 0
        
        switch deviceOrientation {
        case .portrait:
            // 竖屏：后置摄像头顺时针旋转90°，前置摄像头逆时针旋转90°（因为前置是镜像）
            rotationAngle = (cameraPosition == .front) ? -CGFloat.pi / 2 : CGFloat.pi / 2
            
        case .portraitUpsideDown:
            rotationAngle = (cameraPosition == .front) ? CGFloat.pi / 2 : -CGFloat.pi / 2
            
        case .landscapeLeft:
            // 横屏左：设备逆时针旋转，后置需旋转180°
            rotationAngle = (cameraPosition == .front) ? 0 : CGFloat.pi
            
        case .landscapeRight:
            rotationAngle = (cameraPosition == .front) ? CGFloat.pi : 0
            
        case .faceUp, .faceDown, .unknown:
            // 无法确定时，默认竖屏旋转（后置顺时针90°）
            rotationAngle = (cameraPosition == .front) ? -CGFloat.pi / 2 : CGFloat.pi / 2
            
        @unknown default:
            rotationAngle = (cameraPosition == .front) ? -CGFloat.pi / 2 : CGFloat.pi / 2
        }
        
        return CGAffineTransform(rotationAngle: rotationAngle)
    }
    
    // MARK: - 延时摄影 - 处理视频帧
    private func processTimeLapseFrame(_ sampleBuffer: CMSampleBuffer) {
        guard status == .timeLapseRecording else { return }
        
        let currentTime = CACurrentMediaTime()
        
        // 检查是否到达拍摄间隔
        if currentTime - timeLapseLastCaptureTime < timeLapseInterval {
            return
        }
        timeLapseLastCaptureTime = currentTime
        
        // 获取像素缓冲
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return
        }
        
        // 保存最新帧用于调试
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let context = CIContext()
        if let cgImage = context.createCGImage(ciImage, from: ciImage.extent) {
            timeLapseLatestImage = UIImage(cgImage: cgImage)
            DispatchQueue.main.async { [weak self] in
                self?.debugImageView?.image = self?.timeLapseLatestImage
            }
        }
        
        timeLapseFrameCount += 1
        updateTimeLapseTime()
        
        // 写入视频帧
        appendPixelBufferToTimeLapseVideo(pixelBuffer)
    }
    
    // MARK: - 延时摄影 - 写入帧
    private func appendPixelBufferToTimeLapseVideo(_ pixelBuffer: CVPixelBuffer) {
        guard let writer = timeLapseVideoWriter,
              let input = timeLapseVideoWriterInput,
              let adaptor = timeLapsePixelBufferAdaptor else {
            return
        }
        
        // 开始写入
        if !timeLapseIsWriting {
            let startTime = CMTimeMake(value: 0, timescale: 30)
            writer.startWriting()
            writer.startSession(atSourceTime: startTime)
            timeLapseStartTime = startTime
            timeLapseIsWriting = true
            print("✅ 延时摄影写入器已启动")
        }
        
        guard input.isReadyForMoreMediaData else { return }
        
        // 计算当前帧的时间戳（以帧计数 * 帧间隔）
        // 注意：为了更平滑，使用帧计数除以目标帧率
        let presentationTime = CMTimeMake(value: Int64(timeLapseFrameCount), timescale: 30)
        adaptor.append(pixelBuffer, withPresentationTime: presentationTime)
    }
    
    // MARK: - 延时摄影 - 完成视频
    private func finishTimeLapseVideo() {
        guard let writer = timeLapseVideoWriter,
              let input = timeLapseVideoWriterInput,
              timeLapseIsWriting else {
            // 没有写入任何帧
            if isEnteringBackground {
                // 后台中断，回调自定义错误
                delegate?.badageCamera(camera: self, onTimeLapseCompletion: nil, error: NSError(
                    domain: "BadageCamera",
                    code: -101,
                    userInfo: [NSLocalizedDescriptionKey: "App 进入后台，延时摄影已停止"]
                ))
            } else {
                delegate?.badageCamera(camera: self, onTimeLapseCompletion: nil, error: BadageCameraError.timeLapseWriterFailed)
            }
            cleanupTimeLapseResources()
            return
        }
        
        input.markAsFinished()
        
        writer.finishWriting { [weak self] in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if writer.status == .completed, let url = self.timeLapseOutputURL {
                    print("✅ 延时摄影视频生成成功: \(url)")
                    
                    // 保存到相册
                    self.saveVideo(url) { success, error in
                        if success {
                            print("✅ 延时摄影视频已保存到相册")
                        } else {
                            print("❌ 保存延时摄影视频到相册失败: \(error?.localizedDescription ?? "")")
                        }
                    }
                    
                    // 如果是后台中断，也视为成功（文件已保存）
                    if self.isEnteringBackground {
                        print("⏹ 延时摄影因后台中断，但文件已成功保存")
                    }
                    self.delegate?.badageCamera(camera: self, onTimeLapseCompletion: url, error: nil)
                } else {
                    print("❌ 延时摄影视频生成失败: \(writer.error?.localizedDescription ?? "")")
                    
                    if self.isEnteringBackground {
                        // 后台中断且写入失败，回调自定义错误
                        self.delegate?.badageCamera(camera: self, onTimeLapseCompletion: nil, error: NSError(
                            domain: "BadageCamera",
                            code: -101,
                            userInfo: [NSLocalizedDescriptionKey: "App 进入后台，延时摄影已停止"]
                        ))
                    } else {
                        self.delegate?.badageCamera(camera: self, onTimeLapseCompletion: nil, error: writer.error ?? BadageCameraError.timeLapseWriterFailed)
                    }
                }
                
                self.cleanupTimeLapseResources()
            }
        }
    }
    
    // MARK: - 延时摄影 - 资源清理
    private func cleanupTimeLapseResources() {
        timeLapseVideoWriter = nil
        timeLapseVideoWriterInput = nil
        timeLapsePixelBufferAdaptor = nil
        timeLapseIsWriting = false
        timeLapseStartTime = nil
        timeLapseStartTimeDate = nil
        timeLapseOutputURL = nil
        timeLapseFrameCount = 0
        // 后台标志在录制回调完成后由外部重置，这里不重置，避免干扰
    }
    
    // MARK: - 通知处理
    @objc private func handleSessionInterruption(notification: Notification) {
        print("Session was interrupted")
    }
    
    @objc private func handleSessionInterruptionEnded(notification: Notification) {
        print("Session interruption ended")

    }
    
    @objc private func handleSessionRuntimeError(notification: Notification) {
        guard let error = notification.userInfo?[AVCaptureSessionErrorKey] as? Error else {
            return
        }
        print("Session runtime error: \(error)")
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate
extension BadageCamera: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        // 处理视频流数据，用于电子吧唧远程预览
        switch currentMode {
        case .photo, .video, .portrait, .night:
            SFPreviewImageManager.shared().previewVideoSample(sampleBuffer)
            
        case .timeLapse:
            // ✅ 延时摄影模式：处理帧数据
            if status == .timeLapseRecording {
                processTimeLapseFrame(sampleBuffer)
            }
            // 仍然传输预览
            SFPreviewImageManager.shared().previewVideoSample(sampleBuffer)
        }
        
        // 调试：更新显示
        DispatchQueue.main.async { [weak self] in
            if let _ = self?.debugImageView {
                // 用于调试显示
            }
        }
    }
}

// MARK: - AVCapturePhotoCaptureDelegate
extension BadageCamera: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error = error {
            delegate?.badageCamera(camera: self, onPhotoCaptureCompletion: nil, error: error)
            status = .previewing
            return
        }
        
        guard let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else {
            delegate?.badageCamera(camera: self, onPhotoCaptureCompletion: nil, error: BadageCameraError.photoOutputUnavailable)
            status = .previewing
            return
        }
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.debugImageView?.image = image
            self.delegate?.badageCamera(camera: self, onPhotoCaptureCompletion: image, error: nil)
            self.status = .previewing
            self.savePhoto(photo)
        }
    }
}

// MARK: - AVCaptureFileOutputRecordingDelegate
extension BadageCamera: AVCaptureFileOutputRecordingDelegate {
    func fileOutput(_ output: AVCaptureFileOutput, didStartRecordingTo fileURL: URL, from connections: [AVCaptureConnection]) {
        print("Started recording to: \(fileURL)")
    }
    
    func fileOutput(_ output: AVCaptureFileOutput, didFinishRecordingTo outputFileURL: URL, from connections: [AVCaptureConnection], error: Error?) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // ✅ 判断是否因进入后台而停止
            if self.isEnteringBackground {
                self.isEnteringBackground = false
                
                // 检查系统错误是否为"录制成功完成"
                let isSuccessfullyFinished = (error as NSError?)?.userInfo[AVErrorRecordingSuccessfullyFinishedKey] as? Bool ?? false
                
                if let error = error, !isSuccessfullyFinished {
                    // 真正的问题错误
                    print("Recording error (后台中断): \(error)")
                    self.delegate?.badageCamera(camera: self, onVideoRecordingCompletion: nil, error: error)
                } else {
                    // 录制成功（包括后台中断但文件有效）
                    print("Finished recording to (后台中断但文件有效): \(outputFileURL)")
                    UISaveVideoAtPathToSavedPhotosAlbum(outputFileURL.path, self, #selector(self.video(_:didFinishSavingWithError:contextInfo:)), nil)
                    self.delegate?.badageCamera(camera: self, onVideoRecordingCompletion: outputFileURL, error: nil)
                }
                
                // 录制完成后，再停止预览会话（如果还没有停止）
                if self.captureSession.isRunning {
                    self.captureSession.stopRunning()
                    print("⏹ 后台停止预览（录制完成后）")
                }
                self.status = .previewing
                return
            }
            
            // ✅ 正常情况下的回调（非后台）
            if let error = error {
                print("Recording error: \(error)")
                self.delegate?.badageCamera(camera: self, onVideoRecordingCompletion: nil, error: error)
            } else {
                print("Finished recording to: \(outputFileURL)")
                UISaveVideoAtPathToSavedPhotosAlbum(outputFileURL.path, self, #selector(self.video(_:didFinishSavingWithError:contextInfo:)), nil)
                self.delegate?.badageCamera(camera: self, onVideoRecordingCompletion: outputFileURL, error: nil)
            }
            self.status = .previewing
        }
    }
    
    @objc private func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            print("❌ 保存照片失败: \(error.localizedDescription)")
        } else {
            print("✅ 照片已保存到相册")
        }
    }
    
    @objc func video(_ videoPath: String, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let error = error {
            print("Save to album error: \(error)")
        } else {
            print("Video saved to album")
        }
    }
}

// MARK: - 对外接口
extension BadageCamera {
    
    public func switchCamera() throws {
        guard let currentDevice = currentDevice else {
            throw BadageCameraError.cameraUnavailable
        }
        
        let newDevice: AVCaptureDevice?
        if currentDevice.position == .back {
            newDevice = getFrontCamera()
        } else {
            newDevice = getBackCamera()
        }
        
        guard let device = newDevice else {
            throw BadageCameraError.cameraUnavailable
        }
        
        try switchCamera(to: device)
        try configureOutputs(for: currentMode)
    }
    
    public func currentCameraPosition() -> AVCaptureDevice.Position {
        return currentDevice?.position ?? .back
    }
}

// MARK: - 保存到相册
extension BadageCamera {
    
    public func savePhoto(_ photo: AVCapturePhoto, completion: ((Bool, Error?) -> Void)? = nil) {
        checkPhotoLibraryPermission { [weak self] granted in
            guard let self = self else { return }
            
            if !granted {
                let error = NSError(
                    domain: "BadageCamera",
                    code: -1,
                    userInfo: [NSLocalizedDescriptionKey: "相册访问被拒绝"]
                )
                DispatchQueue.main.async {
                    completion?(false, error)
                }
                return
            }
            
            self.performSavePhoto(photo, completion: completion)
        }
    }
    
    private func performSavePhoto(_ photo: AVCapturePhoto, completion: ((Bool, Error?) -> Void)?) {
        guard let imageData = photo.fileDataRepresentation() else {
            let error = NSError(
                domain: "BadageCamera",
                code: -2,
                userInfo: [NSLocalizedDescriptionKey: "无法获取照片数据"]
            )
            DispatchQueue.main.async {
                completion?(false, error)
            }
            return
        }
        
        if #available(iOS 11.0, *) {
            PHPhotoLibrary.shared().performChanges({
                let request = PHAssetCreationRequest.forAsset()
                request.addResource(with: .photo, data: imageData, options: nil)
            }) { success, error in
                DispatchQueue.main.async {
                    if success {
                        print("✅ 照片已保存到相册（带元数据）")
                        completion?(true, nil)
                    } else {
                        print("❌ 保存照片失败: \(error?.localizedDescription ?? "")")
                        completion?(false, error)
                    }
                }
            }
        } else {
            guard let image = UIImage(data: imageData) else {
                completion?(false, nil)
                return
            }
            UIImageWriteToSavedPhotosAlbum(image, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)
            completion?(true, nil)
        }
    }
    
    public func saveVideo(_ videoURL: URL, completion: ((Bool, Error?) -> Void)? = nil) {
        checkPhotoLibraryPermission { [weak self] granted in
            guard let self = self else { return }
            
            if !granted {
                let error = NSError(
                    domain: "BadageCamera",
                    code: -1,
                    userInfo: [NSLocalizedDescriptionKey: "相册访问被拒绝"]
                )
                DispatchQueue.main.async {
                    completion?(false, error)
                }
                return
            }
            
            self.performSaveVideo(videoURL, completion: completion)
        }
    }
    
    private func performSaveVideo(_ videoURL: URL, completion: ((Bool, Error?) -> Void)?) {
        if #available(iOS 9.0, *) {
            PHPhotoLibrary.shared().performChanges({
                let request = PHAssetCreationRequest.forAsset()
                request.addResource(with: .video, fileURL: videoURL, options: nil)
            }) { success, error in
                DispatchQueue.main.async {
                    if success {
                        print("✅ 视频已保存到相册")
                        completion?(true, nil)
                    } else {
                        print("❌ 保存视频失败: \(error?.localizedDescription ?? "")")
                        completion?(false, error)
                    }
                }
            }
        } else {
            UISaveVideoAtPathToSavedPhotosAlbum(videoURL.path, self, #selector(video(_:didFinishSavingWithError:contextInfo:)), nil)
            completion?(true, nil)
        }
    }
    
    private func checkPhotoLibraryPermission(completion: @escaping (Bool) -> Void) {
        let status = PHPhotoLibrary.authorizationStatus()
        
        switch status {
        case .authorized, .limited:
            completion(true)
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization { newStatus in
                DispatchQueue.main.async {
                    if #available(iOS 14, *) {
                        completion(newStatus == .authorized || newStatus == .limited)
                    } else {
                        completion(newStatus == .authorized)
                    }
                }
            }
        case .denied, .restricted:
            completion(false)
        @unknown default:
            completion(false)
        }
    }
}
