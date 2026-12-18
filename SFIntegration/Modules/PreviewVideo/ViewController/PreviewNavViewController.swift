//
//  PreviewNavViewController.swift
//  SFIntegration
//
//  Created by Sean on 2025/6/3.
//

import UIKit
import SifliPreviewSDK
import SifliSol2Model
import SFSSZipArchivePlugin
import SifliImageLib

class PreviewNavViewController: BaseViewController,SFPreviewImageManagerDelegate,SFOLogManagerDelegate  {
   
    
   
    private lazy var backBtn = UIButton.init(type:.system)
    private lazy var titleLabel = UILabel.init()
    private lazy var chooseDevBtn = UIButton.init(type: .system)
    private lazy var chooseFileBtn = UIButton.init(type: .system)
    private lazy var logView:SFLogView = SFLogView.init(frame: CGRect())
    private lazy var progressBar:SFProgressBar = SFProgressBar.init(frame: CGRect())
    private lazy var speedLabel = UILabel.init()
    private lazy var deviceLabel = UILabel.init()
    private lazy var targetLabel = UILabel.init()

    private lazy var filenameLabel = UILabel.init()
    public var targetDevIdentifier:String?
    private lazy var imgView:UIImageView = UIImageView.init()
    
    private lazy var startBtn = UIButton.init(type:.custom)
    private lazy var watchfaceManager = SFPreviewImageManager.shared()
    private lazy var stopBtn = UIButton.init(type:.custom)
    private lazy var stopSendBtn = UIButton.init(type:.custom)
    private lazy var qualityTextFiled = UITextField.init()
    private lazy var widthTextFiled = UITextField.init()
    private lazy var heightTextFiled = UITextField.init()
    private lazy var socketMtuTextFiled = UITextField.init()
    
    private lazy var ipTextFled = UITextField.init()
    private lazy var portTextFled = UITextField.init()
    
    private  var isCameraOpen:Bool = false;
    private var zipUrl:URL?
    private lazy var imageList:[UIImage] = []
    private lazy var imageFiles:[String] = []
    private var isWorking:Bool = false;
    private var imageIndex = 0;
    private let speedView = SpeedView.init()
    private var transMode = SFTransmissionMode.ble;
    private let imageHelper = SifliImageHelperIml.init();
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        self.watchfaceManager.delegate = self;
        self.watchfaceManager.initSdk(with: self.transMode,imageHelper:self.imageHelper);
        SFZipHelper.shared().zipDelegate = SFSSZipArchiver.shared();
        SFOLogManager.shared().logEnable = true;
        SFOLogManager.shared().logLevel = .debug;
//        SFOLogManager.shared().delegate = self;
        self.logView.appendLog(self.getTransModeTxt())
        self.deviceLabel.text = self.targetDevIdentifier;
       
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
    
    override func setupView() {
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
        
        self.chooseFileBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.chooseFileBtn.setTitle("Select File", for: .normal)
        self.chooseFileBtn.titleLabel?.textColor = SFColor.mainBlueColor
        self.chooseFileBtn.backgroundColor = .clear
        self.chooseFileBtn.addTarget(self, action: #selector(onChooseFileBtnTouch(sender:)), for: .touchUpInside)
        self.view.addSubview(self.chooseFileBtn)
        
        self.filenameLabel.text = "---";
        self.filenameLabel.textColor = SFColor.color333333
        self.filenameLabel.font = UIFont.systemFont(ofSize: 15)
        self.view.addSubview(self.filenameLabel)
        
        self.view.addSubview(self.logView)
      
        self.view.addSubview(self.progressBar)
        self.speedLabel.font = UIFont.systemFont(ofSize: 15)
        self.speedLabel.textColor = SFColor.color333333
        self.speedLabel.text = "瞬时 0KB/s 平均 0KB/s";
        self.view.addSubview(self.speedLabel)
        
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
        
        self.qualityTextFiled.placeholder = "Jpeg Quality";
        self.qualityTextFiled.text = "0.3";
        self.qualityTextFiled.textColor = .red
        self.view.addSubview(self.qualityTextFiled)
        
        self.widthTextFiled.placeholder = "watch width";
        self.widthTextFiled.text = "800";
        self.widthTextFiled.textColor = .red
        self.view.addSubview(self.widthTextFiled)
        
        self.heightTextFiled.placeholder = "watch height";
        self.heightTextFiled.text = "480";
        self.heightTextFiled.textColor = .red
        self.view.addSubview(self.heightTextFiled)
        
        self.socketMtuTextFiled.placeholder = "socket mtu";
        self.socketMtuTextFiled.text = "16";
        self.socketMtuTextFiled.textColor = .red
        self.socketMtuTextFiled.backgroundColor = .lightGray
        self.view.addSubview(self.socketMtuTextFiled)
        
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
        
        self.chooseFileBtn.snp.makeConstraints { make in
            make.left.equalTo(self.deviceLabel)
            make.top.equalTo(self.targetLabel.snp_bottomMargin).offset(10)
            make.width.equalTo(120)
            make.height.equalTo(30)
        }
        
        self.filenameLabel.snp.makeConstraints { make in
            make.left.equalTo(self.chooseFileBtn.snp_rightMargin).offset(10)
            make.centerY.equalTo(self.chooseFileBtn);
            make.right.equalTo(-20)
        }
        
        self.logView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(self.view)
            make.top.equalTo(self.chooseFileBtn.snp_bottomMargin).offset(10)
            make.height.equalTo(200)
        }
        
        self.progressBar.snp.makeConstraints { make in
            make.leading.equalTo(20)
            make.trailing.equalTo(-20)
            make.top.equalTo(self.logView.snp_bottomMargin).offset(5)
            make.height.equalTo(20)
        }
        
        self.speedLabel.snp.makeConstraints { make in
            make.leading.equalTo(20)
            make.trailing.equalTo(-20)
            make.top.equalTo(self.progressBar.snp_bottomMargin).offset(10)
            make.height.equalTo(20)
        }
        
        self.imgView.snp.makeConstraints { make in
            make.leading.equalTo(20);
            make.top.equalTo(self.speedLabel.snp.bottom).offset(20);
            make.width.height.equalTo(200);
        }
        
        self.startBtn.snp.makeConstraints { make in
            make.width.equalTo(160)
            make.height.equalTo(30)
            make.top.equalTo(self.imgView)
            make.centerX.equalTo(self.view).offset(100)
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
        self.socketMtuTextFiled.snp.makeConstraints { make in
            make.width.equalTo(100)
            make.height.equalTo(30)
            make.left.equalTo(self.imgView)
            make.top.equalTo(self.imgView.snp.bottom).offset(10);
        }
        
        self.ipTextFled.snp.makeConstraints { make in
            make.width.equalTo(160)
            make.height.equalTo(30)
            make.left.equalTo(self.imgView)
            make.top.equalTo(self.socketMtuTextFiled.snp.bottom).offset(10);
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
        self.speedView.clear()
        let width =  Int.init(self.widthTextFiled.text ?? "250", radix: 10);
        let height = Int.init(self.heightTextFiled.text ?? "250", radix: 10)
        let quality = Float.init(self.qualityTextFiled.text ?? "0.5")
        let socketMtu = Int.init(self.socketMtuTextFiled.text ?? "8", radix: 10)
        if(width == nil || height == nil || quality == nil || socketMtu == nil){
            SVProgressHUD .showError(withStatus: "参数有误")
            return
        }
        if(self.transMode == SFTransmissionMode.socketServer){
            let port = UInt16.init(self.portTextFled.text ?? "2025", radix: 10);
            self.logView.appendLog("startTcpListen \(port!)");
            self.watchfaceManager.startTcpListen(port!);
            self.watchfaceManager.setSocketMtu(UInt16(socketMtu!));
        }else{
            self.startPreview();
        }
       
    }
    
    private func startPreview(){
        SFLog.i("startPreview")
        let width =  Int.init(self.widthTextFiled.text ?? "250", radix: 10);
        let height = Int.init(self.heightTextFiled.text ?? "250", radix: 10)
        let quality = Float.init(self.qualityTextFiled.text ?? "0.5")
        let socketMtu = Int.init(self.socketMtuTextFiled.text ?? "8", radix: 10)
        let ip = self.ipTextFled.text;
        let port = UInt16.init(self.portTextFled.text ?? "2025", radix: 10);
        if(width == nil || height == nil || quality == nil || socketMtu == nil){
            SVProgressHUD .showError(withStatus: "参数有误")
            return
        }
        let config = SFPreviewImageConfigration()
        config.watchScreenSize = CGSize(width: width!, height: height!);
        config.jpegQuality = quality!;
        config.maxFps = 0;
        config.rotation = 90;
        config.maxFps = 30;
//        config.sliceLevel = 2;
        if(self.transMode == SFTransmissionMode.ble){
            if let dev = self.targetDevIdentifier{
                self.isWorking = true;
    //            self.cycleImage()
                self.logView .appendLog("开始传输视频预览 size=\(config.watchScreenSize),quality=\(config.jpegQuality)")
    //            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    self.watchfaceManager.startPreviewVideo(config, targetIdentifier: dev)
    //            }
             
            }else{
                SVProgressHUD .showInfo(withStatus: "请先选择设备")
            }
        }else if(self.transMode == SFTransmissionMode.socketServer){
            self.isWorking = true;
            self.watchfaceManager.startPreviewVideo(asSocketServer: config)
        }else if(self.transMode == SFTransmissionMode.socketClient){
            if(ip == nil || port == nil){
                SVProgressHUD .showError(withStatus: "ip/port参数有误")
                return
            }
            self.isWorking = true;
            self.watchfaceManager.startPreviewVideo(asSocketClient: config, ip: ip!, port: port!)
        }
        
    }
    
    @objc private func onStopSendBtnTouch(sender:Any){
        SFLog.i("")
        self.isWorking = false
        self.watchfaceManager.endPreviewVideo()
      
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
    
    @objc private func onChooseFileBtnTouch(sender:Any){
        SFLog.i("")
        let fileVC = DialPlateFilesVC.init(nibName: "DialPlateFilesVC", bundle: Bundle.main)
        fileVC.completion = {[weak self] fileURL in
            guard let s = self else{
                return
            }
            s.filenameLabel.text = nil
           
            
            guard let url = fileURL else{
                return
            }
            s.zipUrl = url
            s.filenameLabel.text = url.lastPathComponent
            s.unzipFile()
        }
        self.navigationController?.pushViewController(fileVC, animated: true)
    }
    
    private func unzipFile(){
        guard let url = zipUrl else{
            return;
        }
        let imageDirectory:String = FolderHelper.previewNavFilePath()
        SFFolderUtil.createTempDir(imageDirectory)
        let uzipSuc = SFZipHelper.shared().unzipFile(atPath: url.path, toDestination: imageDirectory)
        if uzipSuc {
            let allFiles = SFFileUtil.listFiles(inDir: imageDirectory)
            self.imageFiles.removeAll()
            self.imageFiles.append(contentsOf: allFiles)
        }
        self.loadImages()
        
    }
    
    private func loadImages(){
        self.imageList.removeAll()
        for imageFile in self.imageFiles {
            let image = self.loadImage(imageFile)
            if(image != nil){
                self.imageList.append(image!)
            }
        }
        SFLog.i("loadimages count=\(self.imageList.count)")
        self.logView.appendLog("loadimages count=\(self.imageList.count)")
    }
    
    //1秒轮询检查，
//    private func cycleImage(){
//        if(!isWorking){
//            return
//        }
//        if(self.imageList.count == 0){
//            SFLog.i(".imageList.count == 0")
//            return
//        }
//        if self.imageIndex < self.imageList.count - 1{
//            self.imageIndex += 1
//        }else{
//            self.imageIndex = 0;
//        }
//        let img = self.imageList[self.imageIndex]
//        self.watchfaceManager.previewVideoSample(img)
//        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
//            self.cycleImage()
//        }
//        
//    }
    
    private func sendSingleImage(){
        SFLog.i("sendSingleImage")
        if(!isWorking){
            return
        }
        if(self.imageList.count == 0){
            SFLog.i(".imageList.count == 0")
            return
        }
        if self.imageIndex < self.imageList.count - 1{
            self.imageIndex += 1
        }else{
            self.imageIndex = 0;
        }
        let img = self.imageList[self.imageIndex]
        let timestamp = Date().timeIntervalSince1970  // 毫秒，8字节
//        let timestamp32 = UInt32(truncatingIfNeeded: timestamp)     // 截断为4字节
        self.watchfaceManager.previewVideoSample(img, timeStamp: timestamp)
    }
    
   
    private func loadImage(_ path: String) -> UIImage? {
        guard let image = UIImage(contentsOfFile: path) else {
            return nil;
        }
        return image
    }

    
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
        self.progressBar.setDesc("fps:\(fps)")
    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, onImageMake jpgData: Data) {
//        let image = UIImage.init(data: jpgData);
//        self.imgView.image = image;
        let text = SFDataUtil.hexString(from: jpgData)
        SFLog.i("onImageMake:\(text)")
    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, makeNextFrame process: Float,cacheSize:Int) {
        SFLog.i("makeNextFrame")
        self.sendSingleImage()
    }
    
    func previewImageManageReadyToSendImage() {
        SFLog.i("previewImageManageReadyToSendImage")
        self.sendSingleImage()
    }
    
    func previewImageManager(_ manager: SFPreviewImageManager, imageCount: Int,sendBytes:UInt64) {
        SFLog.i("imageCount \(imageCount),sendBytes \(sendBytes)")
        self.speedView.viewSpeedByCompleteBytes(Int64(sendBytes));
        self.speedLabel.text = self.speedView.getSpeedText();
    }
    
    
    
    func logManager(_ manager: SFOLogManager, level: SFOLogLevel, log: String) {
        SFLog.i(log);
    }

}
