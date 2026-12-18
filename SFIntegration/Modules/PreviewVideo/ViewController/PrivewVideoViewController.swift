//
//  PrivewVideoViewController.swift
//  SFIntegration
//
//  Created by Sean on 2023/11/4.
//

import UIKit
import SFWatchfaceSDK

class PrivewVideoViewController: BaseViewController,SFPreviewVideoManagerDelegate,SFOLogManagerDelegate {
   
    
    private lazy var backBtn = UIButton.init(type:.system)
    private lazy var titleLabel = UILabel.init()
    private lazy var chooseDevBtn = UIButton.init(type: .system)
    private lazy var logView:SFLogView = SFLogView.init(frame: CGRect())
    private lazy var progressBar:SFProgressBar = SFProgressBar.init(frame: CGRect())
    private lazy var deviceLabel = UILabel.init()
    private lazy var targetLabel = UILabel.init()
    private var targetDevIdentifier:String?
    private lazy var videoView:UIView = UIView.init()
    private lazy var imgView:UIImageView = UIImageView.init()
    
    private lazy var startBtn = UIButton.init(type:.custom)
    private lazy var videoCamera:VideoCamera = VideoCamera()
    private lazy var watchfaceManager = SFPreviewVideoManager.shared()
    private lazy var stopBtn = UIButton.init(type:.custom)
    private lazy var stopSendBtn = UIButton.init(type:.custom)
    private lazy var qualityTextFiled = UITextField.init()
    private lazy var widthTextFiled = UITextField.init()
    private lazy var heightTextFiled = UITextField.init()
    private  var isCameraOpen:Bool = false;
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        self.watchfaceManager.delegate = self;
        SFOLogManager.shared().logEnable = true;
//        SFOLogManager.shared().delegate = self;
       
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
        
       
        
        self.qualityTextFiled.placeholder = "Jpeg Quality";
        self.qualityTextFiled.text = "0.5";
        self.qualityTextFiled.textColor = .red
        self.view.addSubview(self.qualityTextFiled)
        
        self.widthTextFiled.placeholder = "watch width";
        self.widthTextFiled.text = "206";
        self.widthTextFiled.textColor = .red
        self.view.addSubview(self.widthTextFiled)
        
        self.heightTextFiled.placeholder = "watch height";
        self.heightTextFiled.text = "166";
        self.heightTextFiled.textColor = .red
        self.view.addSubview(self.heightTextFiled)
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
            make.bottom.equalTo(-130)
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
       
        
        let width =  Int.init(self.widthTextFiled.text ?? "250", radix: 10);
        let height = Int.init(self.heightTextFiled.text ?? "250", radix: 10)
        let quality = Float.init(self.qualityTextFiled.text ?? "0.5")
        if(width == nil || height == nil || quality == nil){
            SVProgressHUD .showError(withStatus: "参数有误")
            return
        }
        let config = SFPreviewVideoConfigration()
        config.watchScreenSize = CGSize(width: width!, height: height!);
        config.jpegQuality = quality!;
        if let dev = self.targetDevIdentifier{
            self.logView .appendLog("开始传输视频预览 size=\(config.watchScreenSize),quality=\(config.jpegQuality)")
//            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                self.watchfaceManager.startPreviewVideo(config, targetIdentifier: dev)
//            }
         
        }else{
            SVProgressHUD .showInfo(withStatus: "请先选择设备")
        }
        
        
        
    }
    
    @objc private func onStopSendBtnTouch(sender:Any){
        SFLog.i("")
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
    
    func previewVideoManager(_ manager: SFPreviewVideoManager, updateBleState state: SFBleCoreManagerState) {
        SFLog.i("updateBleState =\(state)")
        self.logView.appendLog("updateBleState state=\(state)")
    }
    
    func previewVideoManager(_ manager: SFPreviewVideoManager, progress completeBytes: UInt, total totalBytes: UInt) {
        let progress = Float(completeBytes) / Float(totalBytes);
        SFLog.i("progress:current=\(completeBytes),total=\(totalBytes),percent=\(progress)")
        progressBar.setProgress(progress)
    }
    
    func previewVideoManager(_ manager: SFPreviewVideoManager, completeWitherror error: SFCoreError?) {
        if let err = error{
            SFLog.i("completeWitherror.\(err.debugDescription)")
        }else{
            SFLog.i("completeWitherror.no error")
        }
        self.logView.appendLog("completeWitherror err=\(error.debugDescription)")
       
    }
    func previewVideoManager(_ manager: SFPreviewVideoManager, updateManagerState state: SFBleShellStatus) {
        self.logView.appendLog("updateManagerState state=\(state)")
    }
    
    func previewVideoManager(_ manager: SFPreviewVideoManager, fps: Float) {
        self.progressBar.setDesc("fps:\(fps)")
    }
    
    func previewVideoManager(_ manager: SFPreviewVideoManager, onImageMake jpgData: Data) {
        let image = UIImage.init(data: jpgData);
        self.imgView.image = image;
    }
    
    func logManager(_ manager: SFOLogManager, level: SFOLogLevel, log: String) {
        SFLog.i(log);
    }
}
