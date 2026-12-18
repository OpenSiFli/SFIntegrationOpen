//
//  PreviewBadageViewController.swift
//  SFIntegration
//
//  Created by Sean on 2026/7/14.
//

import UIKit
import HMSegmentedControl
import SnapKit
import SifliPreviewSDK;
import SifliImageLib;

class PreviewBadageViewController: BaseViewController,SFPreviewImageManagerDelegate,BadageCameraDelegate {
    
    
    private lazy var videoCamera:BadageCamera = BadageCamera.init()
    private var isCameraOpen:Bool = false;
    private var isWorking:Bool = false;
    private let watchfaceManager:SFPreviewImageManager = SFPreviewImageManager.shared()
    private let imageHelper = SifliImageHelperIml.init();
    private let speedView = SpeedView.init()
    private var fps:Float = 0;
    
    public var targetDevIdentifier:String?
    public var transMode:SFTransmissionMode = .ble;
    public var ip:String = "192.168.49.1"
    public var port:UInt16 = 2025;
    public var targetWidth:Int = 800;
    public var targetHeight:Int = 480;
    public var maxFps:Int = 10;
    public var jpegQuality:Float = 0.2;
    
    private(set) var isPreview: Bool = false {
        didSet {
            updateBadgeView()
        }
    }
    
//    private(set) var badageState: BadageState = .PhotoPreview {
//        didSet {
//
//        }
//    }
    
    // MARK: - UI Components
    private lazy var videoView: UIView = {
        let view = UIView()
        view.backgroundColor = .black
        return view
    }()
    
    private lazy var badgeView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.image = UIImage(named: "badge_grey")
        imageView.layer.cornerRadius = 30;
        imageView.layer.masksToBounds = true;
//        imageView.tintColor = .gray // 默认灰色（未连接）
        return imageView
    }()
    
    private lazy var badgeButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = .clear
   
        button.addTarget(self, action: #selector(onBadgeButtonTouch(sender:)), for: .touchUpInside)
        return button
    }()
    
    private lazy var backButton: UIButton = {
        let button = UIButton(type: .custom)
        button.backgroundColor = UIColor.init(red: 0, green: 0, blue: 0, alpha: 0.5)
        button.layer.cornerRadius = 6
        button.layer.masksToBounds = true;
        button.setTitle("返回", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.addTarget(self, action: #selector(onBackButtonTouch(sender:)), for: .touchUpInside)
        return button
    }()
    
    // 拍照/录像按钮
    private lazy var captureButton: SFCaputureButton = {
        let button = SFCaputureButton(type: .custom)
        button.backgroundColor = .clear
        button.layer.cornerRadius = 35
//        button.layer.borderWidth = 4
//        button.layer.borderColor = UIColor.white.cgColor
//        button.layer.shadowColor = UIColor.black.withAlphaComponent(0.3).cgColor
//        button.layer.shadowOffset = CGSize(width: 0, height: 2)
//        button.layer.shadowRadius = 4
//        button.layer.shadowOpacity = 0.3
        button.layer.masksToBounds = true;
        button.updateUIForPhoto()
        button.addTarget(self, action: #selector(onCaptureButtonTouch(sender:)), for: .touchUpInside)
        return button
    }()
    
    private lazy var speedLabel:UILabel = {
        let label = UILabel.init()
        label.font = UIFont.systemFont(ofSize: 15)
        label.backgroundColor = UIColor.init(white: 0.5, alpha: 0.5)
        label.layer.cornerRadius = 4;
        label.layer.masksToBounds = true;
        label.textColor = .white
        label.text = "fps:0 0KB/s"
        return label;
    }()
    
    private lazy var recordTimeLabel:UILabel = {
        let label = UILabel.init()
        label.font = UIFont.systemFont(ofSize: 15)
        label.backgroundColor = UIColor(red: 0.824, green: 0.173, blue: 0.173, alpha: 1.0)
        label.layer.cornerRadius = 4;
        label.layer.masksToBounds = true;
        label.textColor = .white
        label.text = "00:00"
        label.isHidden = true;
        return label;
    }()
    
   
    // 底部模式切换栏
    private lazy var modeSegmentedControl: HMSegmentedControl = {
        let titles = ["延时摄影", "视频", "照片", "人像", "夜景"]
        let control = HMSegmentedControl(sectionTitles: titles)
        control.backgroundColor = .clear
        control.selectionIndicatorLocation = .down
        control.selectionIndicatorColor = .systemYellow
        control.selectionIndicatorHeight = 2.0
        control.selectionIndicatorEdgeInsets = UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 10)
        
        // 未选中状态样式
        control.titleTextAttributes = [
            NSAttributedString.Key.foregroundColor: UIColor.lightGray,
            NSAttributedString.Key.font: UIFont.systemFont(ofSize: 14, weight: .medium)
        ]
        // 选中状态样式
        control.selectedTitleTextAttributes = [
            NSAttributedString.Key.foregroundColor: UIColor.white,
            NSAttributedString.Key.font: UIFont.systemFont(ofSize: 14, weight: .semibold)
        ]
        control.shouldAnimateUserSelection = true
        control.isUserDraggable = true
        control.segmentEdgeInset = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 8)
        control.indexChangeBlock = { [weak self] index in
            // 模式切换回调
            self?.onModeChanged(index: Int(index))
        }
        return control
    }()
    
    deinit {
        self.videoCamera.delegate = nil;
        self.watchfaceManager.stop()
        NotificationCenter.default.removeObserver(self)
        SVProgressHUD.dismiss();
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        self.videoCamera.delegate = self;
        // 初始化时默认选择"照片"模式（索引2）
        modeSegmentedControl.selectedSegmentIndex = 2
        self.watchfaceManager.delegate = self;
        self.watchfaceManager.initSdk(with: self.transMode, imageHelper: self.imageHelper);
        
        setupAppLifecycleNotifications()
       
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.openCamera()
        }
  
    }
    
    // MARK: - App 生命周期通知
    private func setupAppLifecycleNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationWillEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }
    
    @objc private func applicationDidEnterBackground() {
        SFLog.i("📱 ViewController: App 进入后台")
        videoCamera.applicationDidEnterBackground()
    }
    
    @objc private func applicationWillEnterForeground() {
        SFLog.i("📱 ViewController: App 即将进入前台")
        videoCamera.applicationWillEnterForeground()
    }
    
    @objc private func applicationDidBecomeActive() {
        SFLog.i("📱 ViewController: App 已激活")
        videoCamera.applicationDidBecomeActive()
    }
    
    // MARK: - Setup
    override func setupView() {
        self.view.backgroundColor = .black
        
    
        
        // 视频预览
        self.videoView.backgroundColor = .black
        self.videoView.isHidden = false
        self.view.addSubview(videoView)
        
        // Badge连接状态图标
        self.badgeView.backgroundColor = .clear
        self.view.addSubview(badgeView)
        
        self.view.addSubview(self.speedLabel)
        self.view.addSubview(self.recordTimeLabel)
        
        // 拍照/录像按钮
        self.view.addSubview(captureButton)
        
        // 底部模式切换栏
        self.modeSegmentedControl.backgroundColor = .clear
        self.view.addSubview(modeSegmentedControl)
        
        self.view.addSubview(backButton)
        self.view.addSubview(badgeButton)
    }
    
    override func makeConstraint() {
        // 1. 视频预览区域 - 铺满全屏
        self.videoView.snp.makeConstraints { make in
            make.left.top.right.equalToSuperview()
            make.bottom.equalTo(self.modeSegmentedControl.snp.top).offset(-10)
        }
        
        self.backButton.snp.makeConstraints { make in
            make.left.equalToSuperview().offset(20)
            make.top.equalTo(self.view.safeAreaLayoutGuide.snp.top).offset(16)
            make.width.equalTo(60)
            make.height.equalTo(30)
        }
        
        self.speedLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(15)
            make.centerX.equalToSuperview()
        }
        
        self.recordTimeLabel.snp.makeConstraints { make in
            make.top.equalTo(self.speedLabel.snp.bottom).offset(10)
            make.centerX.equalToSuperview()
        }
        
        // 2. Badge连接状态图标 - 右上角
        self.badgeView.snp.makeConstraints { make in
            make.centerY.equalTo(self.backButton)
            make.right.equalToSuperview().offset(-20)
            make.width.height.equalTo(60)
        }
        
        self.badgeButton.snp.makeConstraints { make in
            make.width.height.equalTo(40)
            make.center.equalTo(self.badgeView)
        }
        
        // 3. 拍照/录像按钮 - 底部中间（在模式切换栏上方）
        self.captureButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(self.modeSegmentedControl.snp.top).offset(-30)
            make.width.height.equalTo(70)
        }
        
        // 4. 底部模式切换栏
        self.modeSegmentedControl.snp.makeConstraints { make in
            make.left.right.equalToSuperview()
            make.bottom.equalTo(self.view.safeAreaLayoutGuide.snp.bottom).offset(-20)
            make.height.equalTo(50)
        }
    }
    
    // MARK: - Actions
    @objc private func onCaptureButtonTouch(sender: Any) {
        // 拍照/录像按钮点击响应
        if(self.videoCamera.currentMode == .photo){
            self.videoCamera.capturePhoto()
        }else if(self.videoCamera.currentMode == .night){
            self.videoCamera.capturePhoto()
        }else if(self.videoCamera.currentMode == .portrait){
            self.videoCamera.capturePhoto()
        }else if(self.videoCamera.currentMode == .video){
            self.startOrStopRecording()
        }else if(self.videoCamera.currentMode == .timeLapse){
            self.startOrStopTimeLapse()
        }
    }
    
    @objc private func onBadgeButtonTouch(sender: Any) {
        SFLog.i("onBadgeButtonTouch")
        self.startPreview()
    }
    
    @objc private func onBackButtonTouch(sender: Any) {
        SFLog.i("onBackButtonTouch")
        self.videoCamera.isExiting = true
        SVProgressHUD.show(withStatus: "正在退出...")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    private func updateBadgeView(){
        SFLog.i("updateBadgeView")
        if(self.isPreview){
            self.badgeView.image = UIImage.init(named: "badge")
        }else{
            self.badgeView.image = UIImage.init(named: "badge_grey")
        }
    }
    
    private func capturePhoto(){
        SFLog.i("capturePhoto");
        self.videoCamera.capturePhoto();
    }
    
    private func startOrStopRecording(){
        SFLog.i("startOrStopRecording")
        if(self.videoCamera.isRecording()){
            self.videoCamera.stopRecording()
        }else{
            self.videoCamera.startRecording();
        }
    }
    
    private func startOrStopTimeLapse(){
        SFLog.i("startOrStopTimeLapse")
        if(self.videoCamera.status == .timeLapseRecording){
            self.videoCamera.stopTimeLapse();
        }else{
            self.videoCamera.startTimeLapse(interval: 0.5)
        }
    }
    
    private func updateCaputureButton(){
        
    }
    
    private func openCamera(){
        if(!isCameraOpen){
            do{
                try self.videoCamera.startPreview(in: self.videoView);
                isCameraOpen = true;
            }catch{
                
            }
        }
    }
    
    private func onModeChanged(index: Int) {
        SFLog.i("onModeChanged start")
        // 模式切换响应
        switch index {
        case 0:
            // 延时摄影
            self.videoCamera.switchMode(.timeLapse)
            break
        case 1:
            // 视频
            self.videoCamera.switchMode(.video)
            break
        case 2:
            // 照片
            self.videoCamera.switchMode(.photo)
            break
        case 3:
            // 人像
            self.videoCamera.switchMode(.portrait)
            break
        case 4:
            // 夜景
            self.videoCamera.switchMode(.night)
            break
        default:
            break
        }
        SFLog.i("onModeChanged end")
    }
    
    private func switchMode(cameraMode:Int){
        let index = cameraMode - 1;
        if(index >= 0 && index <= 4){
            self.modeSegmentedControl .setSelectedSegmentIndex(UInt(index), animated: true)
            self.onModeChanged(index: index)
        }else{
            SFLog.e("switchMode unknown index \(index)")
        }
    }
    
    // MARK: - Public Methods
    func updateBadgeConnectionStatus(isConnected: Bool) {
        self.badgeView.tintColor = isConnected ? .systemGreen : .gray
    }
    
    @objc private func startPreview(){
        let config = SFPreviewImageConfigration.init()
        config.previewType = SFPreviewImageType.video;
        config.isMirroredHorizontally = false;//水平镜像
        config.rotation = 90;
        config.maxFps = self.maxFps;
        config.watchScreenSize = CGSize(width: self.targetWidth, height: self.targetHeight);
        config.jpegQuality = self.jpegQuality;
        if(self.transMode == SFTransmissionMode.ble){
            if let dev = self.targetDevIdentifier{
                self.isWorking = true;
                SFLog.i("开始传输视频预览 size=\(config.watchScreenSize),quality=\(config.jpegQuality)")
                self.watchfaceManager.startPreviewVideo(config, targetIdentifier: dev)
             
            }else{
                SVProgressHUD .showInfo(withStatus: "请先选择设备")
            }
        }else if(self.transMode == SFTransmissionMode.socketServer){
            self.watchfaceManager.startPreviewVideo(asSocketServer: config);
        }else if(self.transMode == SFTransmissionMode.socketClient){
          
            self.watchfaceManager.startPreviewVideo(asSocketClient: config, ip: self.ip, port:self.port)
        }
       
    }
    
    private func sendContrlFrame(){
        SFLog.i("sendContrlFrame")
        let cameraMode = self.videoCamera.currentMode;
        let cameraStatus = self.videoCamera.status;
        var badageState:BadageState = .photoPreview;
        if(cameraMode == .photo || cameraMode == .night || cameraMode == .portrait){
            if(cameraStatus == .previewing){
                badageState = .photoPreview;
            }
        }else if(cameraMode == .video || cameraMode == .timeLapse){
            badageState = .videoPreview
            if(cameraStatus == .recording || cameraStatus == .timeLapseRecording){
                badageState = .recording
            }
        }
        SFLog.i("sendContrlFrame ")
        let ts: TimeInterval = Date().timeIntervalSince1970
        self.watchfaceManager.previewBadageState(badageState.rawValue, cameraType: cameraMode.rawValue, timeStamp: ts)
    }
    
    private func sendCaputureDone(){
        SFLog.i("sendCaputureDone ")
        let ts: TimeInterval = Date().timeIntervalSince1970
        let cameraMode = self.videoCamera.currentMode;
        
        self.watchfaceManager.previewBadageState(BadageState.takePhotoDone.rawValue, cameraType: cameraMode.rawValue, timeStamp: ts)
    }
    
    private func isCaputureMode()->Bool{
        let isCaputureMode:Bool = self.videoCamera.currentMode == .night ||
        self.videoCamera.currentMode == .photo ||
        self.videoCamera.currentMode == .portrait;
        return isCaputureMode;
    }
    
    private func isRecodMode()->Bool{
        let isRecord:Bool = self.videoCamera.currentMode == .video ||
        self.videoCamera.currentMode == .timeLapse;
        return isRecord;
    }
    
    private func onReceiveCaputureCmd(){
        
        let isCaputureMode = self.isCaputureMode();
        SFLog.i("onReceiveCaputureCmd status \(self.videoCamera.status),mode=\(self.videoCamera.currentMode)")
        if(self.videoCamera.status == .previewing && isCaputureMode){
            self.onCaptureButtonTouch(sender: self.captureButton);
        }else{
            SFLog.e("onReceiveCaputureCmd invalid status")
        }
    }
    
    private func onReceiveRecordCmd(){
        SFLog.i("onReceiveRecordCmd status \(self.videoCamera.status),mode=\(self.videoCamera.currentMode)")
        let isRecordMode:Bool = self.isRecodMode();
        
        if(self.videoCamera.status == .previewing && isRecordMode){
            self.onCaptureButtonTouch(sender: self.captureButton);
        }else{
            SFLog.e("onReceiveRecordCmd invalid status")
        }
    }
    
    private func onReceiveStopRecordCmd(){
        SFLog.i("onReceiveStopRecordCmd status \(self.videoCamera.status),mode=\(self.videoCamera.currentMode)")
        
        let isRecordMode:Bool = self.isRecodMode();
        
        if(self.videoCamera.status == .recording || self.videoCamera.status == .timeLapseRecording){
            self.onCaptureButtonTouch(sender: self.captureButton);
        }else{
            SFLog.e("onReceiveStopRecordCmd invalid status")
        }
    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, updateBleState state: SFBleCoreManagerState) {
        SFLog.i("updateBleState =\(state)")
     
    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, progress completeBytes: UInt, total totalBytes: UInt) {
        let progress = Float(completeBytes) / Float(totalBytes);
        SFLog.i("progress:current=\(completeBytes),total=\(totalBytes),percent=\(progress)")
      
    }

    func previewImageManager(_ manager: SFPreviewImageManager, success: Bool, errror error: SFOtaV3Error?) {
        self.isWorking = false;
        if let err = error{
            SFLog.i("completeWitherror.\(err.debugDescription)")
        }else{
            SFLog.i("completeWitherror.no error")
        }
       
        self.watchfaceManager.stop();
    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, updateManagerState state: SFBleShellStatus) {
        SFLog.i("updateManagerState state=\(state)")
        self.isPreview = state == .moduleWorking;
      
        if(self.transMode == SFTransmissionMode.socketServer){
            if state == SFBleShellStatus.socketClientConnected {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.startPreview();
                }
            }
        }
        if(self.isPreview){
            self.sendContrlFrame()
        }
    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, fps: Float) {
       
        self.fps = fps;
    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, onImageMake jpgData: Data) {
//        let image = UIImage.init(data: jpgData);
//        self.imgView.image = image;
    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, makeNextFrame process: Float,cacheSize:Int) {
        SFLog.i("makeNextFrame")
       
    }
    
    func previewImageManageReadyToSendImage() {
        SFLog.i("previewImageManageReadyToSendImage")
       
    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, imageCount: Int,sendBytes:UInt64) {
        SFLog.i("imageCount \(imageCount),sendBytes \(sendBytes)")
        self.speedView.viewSpeedByCompleteBytes(Int64(sendBytes));
        let speed:String = self.speedView.getSpeedText();
        let fpsTxt:String = String(format: "%.1f",self.fps);
        self.speedLabel.text = "fps:\(fpsTxt) speed:\(speed)";
    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, onPreviewModeChanged mode: Int) {
        SFLog.i("onPreviewModeChanged \(mode)")
        DispatchQueue.main.async {
            if(mode == 3){
                //拍照
                self.onReceiveCaputureCmd();
            }else if(mode == 4){
                //开始录像
                self.onReceiveRecordCmd();
                
            }else if(mode == 5){
                //停止录像
                self.onReceiveStopRecordCmd();
            }else if(mode >= 6 && mode <= 10){
                let cameraMode:Int = mode - 5;
                
                self.switchMode(cameraMode: cameraMode);
            }
        }
        
    }
    
    //---BadageCameraDelegate
    func badageCamera(camera: BadageCamera, onPhotoCaptureCompletion image: UIImage?, error: (any Error)?) {
        SFLog.i("badageCamera onPhotoCaptureCompletion")
        self.sendCaputureDone()
    }
    
    func badageCamera(camera: BadageCamera, onVideoRecordingCompletion url: URL?, error: (any Error)?) {
        SFLog.i("badageCamera onVideoRecordingCompletion \(url) \(error)")
    }
    
    func badageCamera(camera: BadageCamera, onTimeLapseCompletion url: URL?, error: (any Error)?) {
        SFLog.i("badageCamera onTimeLapseCompletion \(url) \(error)")
    }
    
    func badageCamera(camera: BadageCamera, onRecordingTimer time: TimeInterval) {
        self.recordTimeLabel.text = self.videoCamera.formattedRecordingTime;
    }
    
    func badageCamera(camera: BadageCamera, onTimeLapseTimer time: TimeInterval) {
        self.recordTimeLabel.text = self.videoCamera.formattedRecordingTime1(time: time);
    }
    
    func badageCamera(camera: BadageCamera, onStatusChanged mode: CameraMode, status: CameraStatus) {
        SFLog.i("badageCamera onStatusChanged \(mode) \(status)");
        DispatchQueue.main.async {
            self.captureButton.updateWithCameraMode(mode: mode, status: status)
            self.sendContrlFrame()
            let isVideo:Bool = self.isRecodMode();
            self.recordTimeLabel.isHidden = !isVideo;
        }
    }
}
