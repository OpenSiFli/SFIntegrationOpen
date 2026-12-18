//
//  PrivewVideoViewController.swift
//  SFIntegration
//
//  Created by Sean on 2023/11/4.
//

import UIKit
import SifliPreviewSDK
import SifliSol2Model
import SifliImageLib

class PreviewVideoV3ViewController: BaseViewController,SFPreviewImageManagerDelegate,SFOLogManagerDelegate {
   
    
    private lazy var backBtn = UIButton.init(type:.system)
    private lazy var titleLabel = UILabel.init()
    private lazy var chooseDevBtn = UIButton.init(type: .system)
    private lazy var logView:SFLogView = SFLogView.init(frame: CGRect())
    private lazy var progressBar:SFProgressBar = SFProgressBar.init(frame: CGRect())
    private lazy var deviceLabel = UILabel.init()
    private lazy var targetLabel = UILabel.init()
    public var targetDevIdentifier:String?
    private lazy var videoView:UIView = UIView.init()
    private lazy var imgView:UIImageView = UIImageView.init()
    
    private lazy var startBtn = UIButton.init(type:.custom)
    private lazy var videoCamera:VideoCameraV3 = VideoCameraV3()
    private lazy var watchfaceManager = SFPreviewImageManager.shared()
    private lazy var stopBtn = UIButton.init(type:.custom)
    private lazy var stopSendBtn = UIButton.init(type:.custom)
    private lazy var qrTextBtn = UIButton.init(type:.custom)
    
    private lazy var qualityTextFiled = UITextField.init()
    private lazy var widthTextFiled = UITextField.init()
    private lazy var heightTextFiled = UITextField.init()
    private lazy var maxFpsTextFled = UITextField.init()
    private lazy var ipTextFled = UITextField.init()
    private lazy var portTextFled = UITextField.init()
    private  var isCameraOpen:Bool = false;
    public var transMode = SFTransmissionMode.socketServer;
    private var isWorking:Bool = false;
    private let speedView = SpeedView.init()
    private var fps:Float = 0;
    private let imageHelper = SifliImageHelperIml.init();
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        self.watchfaceManager.delegate = self;
        self.watchfaceManager.initSdk(with: self.transMode, imageHelper: self.imageHelper);
        SFOLogManager.shared().logEnable = true;
//        SFOLogManager.shared().delegate = self;
        self.logView.appendLog(self.getTransModeTxt())
        self.deviceLabel.text = self.targetDevIdentifier;
        
    }
    
    override func setupView() {
        self.videoView.backgroundColor = .black;
        self.videoView.isHidden = false;
        self.view.addSubview(videoView)
        
        self.view.backgroundColor = .white
        self.backBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.backBtn.setTitle("back", for: .normal)
        self.backBtn.titleLabel?.textColor = SFColor.mainBlueColor
        self.backBtn.backgroundColor = .clear
        self.backBtn.addTarget(self, action: #selector(onBackTouch(sender:)), for: .touchUpInside)
        self.view.addSubview(self.backBtn)
        
        self.titleLabel.textColor = .white;
        self.titleLabel.font = UIFont.systemFont(ofSize: 17)
        self.titleLabel.text = "拍照预览";
        self.view.addSubview(self.titleLabel);
        
        self.chooseDevBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.chooseDevBtn.setTitle("Choose Device", for: .normal)
        self.chooseDevBtn.titleLabel?.textColor = SFColor.mainBlueColor
        self.chooseDevBtn.backgroundColor = .clear
        self.chooseDevBtn.addTarget(self, action: #selector(onChooseDevBtnTouch(sender:)), for: .touchUpInside)
        self.view.addSubview(self.chooseDevBtn)
        
        self.deviceLabel.text = "目标设备";
        self.deviceLabel.textColor = SFColor.color333333
        self.deviceLabel.font = UIFont.systemFont(ofSize: 15)
        self.view.addSubview(self.deviceLabel)
        
        self.targetLabel.text = "";
        self.targetLabel.textColor = SFColor.color333333
        self.targetLabel.font = UIFont.systemFont(ofSize: 15)
        self.view.addSubview(self.targetLabel)
        self.view.addSubview(self.logView)
      
        self.view.addSubview(self.progressBar)
        
        self.imgView.backgroundColor = .black
        self.imgView.contentMode = .scaleAspectFit
        self.view.addSubview(self.imgView)
        
        
        self.startBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.startBtn.setTitle("开始传输", for: .normal)
        self.startBtn.titleLabel?.textColor = .white
        self.startBtn.backgroundColor = SFColor.mainBlueColor
        self.startBtn.addTarget(self, action: #selector(onStartBtnTouch(sender:)), for: .touchUpInside)
        self.view.addSubview(self.startBtn)
        
        self.stopSendBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.stopSendBtn.setTitle("停止传输", for: .normal)
        self.stopSendBtn.titleLabel?.textColor = .white
        self.stopSendBtn.backgroundColor = SFColor.mainBlueColor
        self.stopSendBtn.addTarget(self, action: #selector(onStopSendBtnTouch(sender:)), for: .touchUpInside)
        self.view.addSubview(self.stopSendBtn)
        
        self.stopBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.stopBtn.setTitle("停止", for: .normal)
        self.stopBtn.titleLabel?.textColor = .white
        self.stopBtn.backgroundColor = SFColor.mainBlueColor
        self.stopBtn.addTarget(self, action: #selector(onStopBtnTouch(sender:)), for: .touchUpInside)
        self.view.addSubview(self.stopBtn)
        
        self.qrTextBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.qrTextBtn.setTitle("QRText Test", for: .normal)
        self.qrTextBtn.titleLabel?.textColor = .white
        self.qrTextBtn.backgroundColor = SFColor.mainBlueColor
        self.qrTextBtn.addTarget(self, action: #selector(onQRTextBtnTouch(sender:)), for: .touchUpInside)
        self.view.addSubview(self.qrTextBtn)
        
       
        
        self.qualityTextFiled.placeholder = "Jpeg Quality";
        self.qualityTextFiled.text = "0.5";
        self.qualityTextFiled.textColor = .red
        self.view.addSubview(self.qualityTextFiled)
        
        self.widthTextFiled.placeholder = "watch width";
        self.widthTextFiled.text = "320";
        self.widthTextFiled.textColor = .red
        self.view.addSubview(self.widthTextFiled)
        
        self.heightTextFiled.placeholder = "watch height";
        self.heightTextFiled.text = "320";
        self.heightTextFiled.textColor = .red
        self.view.addSubview(self.heightTextFiled)
        
        self.maxFpsTextFled.placeholder = "maxFps";
        self.maxFpsTextFled.text = "20";
        self.maxFpsTextFled.textColor = .red
        self.maxFpsTextFled.backgroundColor = .lightGray;
        self.maxFpsTextFled.keyboardType = .numberPad;
        self.view.addSubview(self.maxFpsTextFled)
        
        self.ipTextFled.placeholder = "IP";
        self.ipTextFled.text = "192.168.49.1";
        self.ipTextFled.textColor = .black
        self.ipTextFled.backgroundColor = .lightGray;
        self.ipTextFled.keyboardType = .numberPad;
        self.view.addSubview(self.ipTextFled)
        
        self.portTextFled.placeholder = "Port";
        self.portTextFled.text = "2025";
        self.portTextFled.textColor = .black
        self.portTextFled.backgroundColor = .lightGray;
        self.portTextFled.keyboardType = .numberPad;
        self.view.addSubview(self.portTextFled)
    }
    
    override func makeConstraint() {
        let statusTop = UIDevice.vg_statusBarHeight();
        self.backBtn.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(statusTop)
            make.width.equalTo(60)
            make.height.equalTo(30)
        }
        
        self.titleLabel.snp.makeConstraints { make in
            make.centerY.equalTo(self.backBtn)
            make.centerX.equalTo(self.view)
        }
        
        self.chooseDevBtn.snp.makeConstraints { make in
            make.right.equalTo(-20)
            make.top.equalTo(self.backBtn)
            make.width.equalTo(120)
            make.height.equalTo(30)
        }
        
        self.deviceLabel.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.backBtn.snp_bottomMargin).offset(20);
        }
        
        self.targetLabel.snp.makeConstraints { make in
            make.left.equalTo(self.deviceLabel)
            make.top.equalTo(self.deviceLabel.snp_bottomMargin).offset(10);
            make.right.equalTo(-20)
        }
        
        self.logView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(self.view)
            make.top.equalTo(self.targetLabel.snp_bottomMargin).offset(10)
            make.height.equalTo(200)
        }
        
        self.progressBar.snp.makeConstraints { make in
            make.leading.equalTo(20)
            make.trailing.equalTo(-20)
            make.top.equalTo(self.logView.snp_bottomMargin).offset(5)
            make.height.equalTo(20)
        }
        
        self.videoView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(self.view)
            make.top.equalTo(self.progressBar.snp.bottom).offset(10);
            make.height.equalTo(200)
        }
        self.imgView.snp.makeConstraints { make in
            make.leading.equalTo(20);
            make.top.equalTo(self.videoView.snp.bottom).offset(5);
            make.width.height.equalTo(200);
        }
        
        self.startBtn.snp.makeConstraints { make in
            make.width.equalTo(160)
            make.height.equalTo(30)
            make.top.equalTo(self.imgView)
            make.left.equalTo(self.imgView.snp.right).offset(10)
        }
        
        self.stopSendBtn.snp.makeConstraints { make in
            make.width.equalTo(160)
            make.height.equalTo(30)
            make.leading.equalTo(self.startBtn);
            make.top.equalTo(self.startBtn.snp.bottom).offset(20);
        }
        
        self.stopBtn.snp.makeConstraints { make in
            make.width.equalTo(160)
            make.height.equalTo(30)
            make.leading.equalTo(self.stopSendBtn);
            make.top.equalTo(self.stopSendBtn.snp.bottom).offset(20);
        }
        
        self.qrTextBtn.snp.makeConstraints { make in
            make.width.equalTo(160)
            make.height.equalTo(30)
            make.leading.equalTo(self.stopSendBtn);
            make.top.equalTo(self.stopBtn.snp.bottom).offset(20);
        }
        
        self.qualityTextFiled.snp.makeConstraints { make in
            make.width.equalTo(100)
            make.height.equalTo(30)
            make.left.equalTo(self.imgView)
            make.top.equalTo(self.imgView)
        }
        
        self.widthTextFiled.snp.makeConstraints { make in
            make.width.equalTo(100)
            make.height.equalTo(30)
            make.left.equalTo(self.imgView)
            make.top.equalTo(self.qualityTextFiled.snp.bottom).offset(10)
        }
        
        self.heightTextFiled.snp.makeConstraints { make in
            make.width.equalTo(100)
            make.height.equalTo(30)
            make.left.equalTo(self.imgView)
            make.top.equalTo(self.widthTextFiled.snp.bottom).offset(10);
        }
        
        self.maxFpsTextFled.snp.makeConstraints { make in
            make.width.equalTo(100)
            make.height.equalTo(30)
            make.left.equalTo(self.imgView)
            make.top.equalTo(self.heightTextFiled.snp.bottom).offset(10);
        }
        
        self.ipTextFled.snp.makeConstraints { make in
            make.width.equalTo(160)
            make.height.equalTo(30)
            make.left.equalTo(self.imgView)
            make.top.equalTo(self.imgView.snp.bottom).offset(10);
        }
        
        self.portTextFled.snp.makeConstraints { make in
            make.width.equalTo(80)
            make.height.equalTo(30)
            make.left.equalTo(self.imgView)
            make.top.equalTo(self.ipTextFled.snp.bottom).offset(10);
        }
    }
   
    @objc private func onBackTouch(sender:Any){
        SFLog.i("")
        self.navigationController?.popViewController(animated: true)
     }
    
    @objc private func onStartBtnTouch(sender:Any){
        SFLog.i("")
        if(self.targetDevIdentifier == nil){
            SVProgressHUD .showInfo(withStatus: "请先选择设备")
            return;
        }
        if(!isCameraOpen){
            self.videoCamera.imgView = self.imgView;
            self.videoCamera.startPriview(view: self.videoView);
            isCameraOpen = true;
        }
        self.watchfaceManager.setSocketMtu(16);
        if(self.transMode == SFTransmissionMode.socketServer){
            let port = UInt16.init(self.portTextFled.text ?? "2025", radix: 10);
            SFLog.i("startTcpListen \(port!)");
            self.logView.appendLog("startTcpListen \(port!)");
            self.watchfaceManager.startTcpListen(port!);
           
        }else{
            self.startPreview()
        }
       
    }
    
    public func setBleTransMode(){
        self.transMode = SFTransmissionMode.ble;
    }
    
    public func setSocketServerTransMode(){
        self.transMode = SFTransmissionMode.socketServer;
    }
    
    public func setSocketClientTransMode(){
        self.transMode = SFTransmissionMode.socketClient;
    }
    
    private func getTransModeTxt() -> String{
        var result = "unkown";
        switch(self.transMode){
        case .ble:
            result = "ble"
        case .socketServer:
            result = "socket server"
        case .socketClient:
            result = "socket client"
        @unknown default:
            result = "unkown"
        }
        return result;
    }
    
    @objc private func startPreview(){
        let width =  Int.init(self.widthTextFiled.text ?? "250", radix: 10);
        let height = Int.init(self.heightTextFiled.text ?? "250", radix: 10)
        let quality = Float.init(self.qualityTextFiled.text ?? "0.5")
        let maxFps =  Int.init(self.maxFpsTextFled.text ?? "10", radix: 10);
        let ip = self.ipTextFled.text;
        let port = UInt16.init(self.portTextFled.text ?? "2025", radix: 10);
        if(width == nil || height == nil || quality == nil || maxFps == nil){
            SVProgressHUD .showError(withStatus: "参数有误")
            return
        }
        let config = SFPreviewImageConfigration.init()
        config.previewType = SFPreviewImageType.video;
        config.maxFps = maxFps!;
        config.watchScreenSize = CGSize(width: width!, height: height!);
        config.jpegQuality = quality!;
        config.imageContentMode = SFImageContentMode.scaleAspectFill;
        if(self.transMode == SFTransmissionMode.ble){
            if let dev = self.targetDevIdentifier{
                self.isWorking = true;
                self.logView .appendLog("开始传输视频预览 size=\(config.watchScreenSize),quality=\(config.jpegQuality)")
    //            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    self.watchfaceManager.startPreviewVideo(config, targetIdentifier: dev)
    //            }
             
            }else{
                SVProgressHUD .showInfo(withStatus: "请先选择设备")
            }
        }else if(self.transMode == SFTransmissionMode.socketServer){
            self.watchfaceManager.startPreviewVideo(asSocketServer: config);
        }else if(self.transMode == SFTransmissionMode.socketClient){
            if(ip == nil || port == nil){
                SVProgressHUD .showError(withStatus: "ip/port参数有误")
                return
            }
            self.watchfaceManager.startPreviewVideo(asSocketClient: config, ip: ip!, port: port!)
        }
       
    }
    
    @objc private func onStopSendBtnTouch(sender:Any){
        SFLog.i("")
        self.isWorking = false;
        self.watchfaceManager.endPreviewVideo()
      
    }
    
    @objc private func onQRTextBtnTouch(sender:Any){
        SFLog.i("")
        let helper = SFPreviewQRHelper.init()
        self.anaQRText(text: "WIFI:T:WPA;S:sifli_p2p_rl;P:12345678;;|TransType:8;Quality:0.3;Size:1024x600;Type:1;Ip:192.168.49.1;Port:2025", helper: helper);
        self.anaQRText(text: "TransType:3;Mac:0a000a001500;Quality:0.3;Size:1024x600;Type:1", helper: helper)
      
    }
    
    private func anaQRText(text:String,helper:SFPreviewQRHelper){
        SFLog.i("anaQRText \(text)");
        if let result = helper.analyzeQRText(text){
            if(result.wifiInfo != nil){
                SFLog.i("wifiinfo:SSID=\(result.wifiInfo!.ssid),issecret=\(result.wifiInfo!.isSecret),password=\(result.wifiInfo!.password)")
            }
            
            let dict = result.allCustomInfo();
            SFLog.i("customDict:\(dict)")
        }
    }
    
    @objc private func onStopBtnTouch(sender:Any){
        SFLog.i("")
        self.watchfaceManager.stop()
      
    }
    
    @objc private func onChooseDevBtnTouch(sender:Any){
        SFLog.i("")
        let searchVC = GeneralOTASearchVC.init()
        searchVC.completion = {[weak self]identifierString in
            self?.targetLabel.text = identifierString
            self?.targetDevIdentifier = identifierString
        }
        self.navigationController?.pushViewController(searchVC, animated: true)
     }
    
//    func previewVideoManager(_ manager: SFPreviewVideoManager, updateBleState state: SFBleCoreManagerState) {
//        SFLog.i("updateBleState =\(state)")
//        self.logView.appendLog("updateBleState state=\(state)")
//    }
//    
//    func previewVideoManager(_ manager: SFPreviewVideoManager, progress completeBytes: UInt, total totalBytes: UInt) {
//        let progress = Float(completeBytes) / Float(totalBytes);
//        SFLog.i("progress:current=\(completeBytes),total=\(totalBytes),percent=\(progress)")
//        progressBar.setProgress(progress)
//    }
//    
//    func previewVideoManager(_ manager: SFPreviewVideoManager, completeWitherror error: SFCoreError?) {
//        if let err = error{
//            SFLog.i("completeWitherror.\(err.debugDescription)")
//        }else{
//            SFLog.i("completeWitherror.no error")
//        }
//        self.logView.appendLog("completeWitherror err=\(error.debugDescription)")
//       
//    }
//    func previewVideoManager(_ manager: SFPreviewVideoManager, updateManagerState state: SFBleShellStatus) {
//        self.logView.appendLog("updateManagerState state=\(state)")
//    }
//    
//    func previewVideoManager(_ manager: SFPreviewVideoManager, fps: Float) {
//        self.progressBar.setDesc("fps:\(fps)")
//    }
//    
//    func previewVideoManager(_ manager: SFPreviewVideoManager, onImageMake jpgData: Data) {
//        let image = UIImage.init(data: jpgData);
//        self.imgView.image = image;
//    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, updateBleState state: SFBleCoreManagerState) {
        SFLog.i("updateBleState =\(state)")
        self.logView.appendLog("updateBleState state=\(state)")
    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, progress completeBytes: UInt, total totalBytes: UInt) {
        let progress = Float(completeBytes) / Float(totalBytes);
        SFLog.i("progress:current=\(completeBytes),total=\(totalBytes),percent=\(progress)")
        progressBar.setProgress(progress)
    }

    func previewImageManager(_ manager: SFPreviewImageManager, success: Bool, errror error: SFOtaV3Error?) {
        self.isWorking = false;
        if let err = error{
            SFLog.i("completeWitherror.\(err.debugDescription)")
        }else{
            SFLog.i("completeWitherror.no error")
        }
        self.logView.appendLog("completeWitherror err=\(error.debugDescription)")
        self.watchfaceManager.stop();
    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, updateManagerState state: SFBleShellStatus) {
        self.logView.appendLog("updateManagerState state=\(state)")
        if(self.transMode == SFTransmissionMode.socketServer){
            if state == SFBleShellStatus.socketClientConnected {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.startPreview();
                }
            }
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
        self.progressBar.setDesc("fps:\(fpsTxt) speed:\(speed)")
    }
    
    func logManager(_ manager: SFOLogManager, level: SFOLogLevel, log: String) {
        SFLog.i(log);
    }
}
