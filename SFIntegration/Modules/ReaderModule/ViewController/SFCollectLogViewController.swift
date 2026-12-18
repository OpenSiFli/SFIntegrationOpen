////
////  SFCollectLogViewController.swift
////  SFIntegration
////
////  Created by Sean on 2023/11/23.
////
//
//import UIKit
//import SFReaderSDK
//
//class SFCollectLogViewController: BaseViewController,SFCollectLogManagerDelegate {
//    private lazy var backBtn = UIButton.init(type:.system)
//    private lazy var chooseDevBtn = UIButton.init(type: .system)
//    private lazy var logView:SFLogView = SFLogView.init(frame: CGRect())
//    private lazy var progressBar:SFProgressBar = SFProgressBar.init(frame: CGRect())
//    private lazy var deviceLabel = UILabel.init()
//    private lazy var targetLabel = UILabel.init()
//    private lazy var codeLabel = UILabel.init()
//    private lazy var codeDescLabel = UILabel.init()
//    private var targetDevIdentifier:String?
//    private let onceUploader:SFWatchLogUploader = SFWatchLogUploader()
//    private let collectManager:SFCollectLogManager = SFCollectLogManager.init()
//    
//    private lazy var uploadBtn = UIButton.init(type:.custom)
//    private lazy var retryBtn = UIButton.init(type:.custom)
//    private var isCollectDone = false
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        self.collectManager.delegate = self;
//        self.retryBtn.isHidden = true;
//    }
//    
//    override func setupView() {
//        self.view.backgroundColor = .white
//        self.backBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
//        self.backBtn.setTitle("back", for: .normal)
//        self.backBtn.titleLabel?.textColor = SFColor.mainBlueColor
//        self.backBtn.backgroundColor = .clear
//        self.backBtn.addTarget(self, action: #selector(onBackTouch(sender:)), for: .touchUpInside)
//        self.backBtn.titleLabel?.textAlignment = .left
//        self.view.addSubview(self.backBtn)
//        
//        self.chooseDevBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
//        self.chooseDevBtn.setTitle("Choose Device", for: .normal)
//        self.chooseDevBtn.titleLabel?.textColor = SFColor.mainBlueColor
//        self.chooseDevBtn.backgroundColor = .clear
//        self.chooseDevBtn.addTarget(self, action: #selector(onChooseDevBtnTouch(sender:)), for: .touchUpInside)
//        self.view.addSubview(self.chooseDevBtn)
//        
//        self.deviceLabel.text = "目标设备";
//        self.deviceLabel.textColor = SFColor.color333333
//        self.deviceLabel.font = UIFont.systemFont(ofSize: 15)
//        self.view.addSubview(self.deviceLabel)
//        
//       
//        self.targetLabel.text = "";
//        self.targetLabel.textColor = SFColor.color333333
//        self.targetLabel.font = UIFont.systemFont(ofSize: 15)
//        self.view.addSubview(self.targetLabel)
//        self.view.addSubview(self.logView)
//        
//        self.view.addSubview(self.progressBar)
//        
//        self.uploadBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
//        self.uploadBtn.setTitle("Collect Log And Upload", for: .normal)
//        self.uploadBtn.titleLabel?.textColor = .white
//        self.uploadBtn.backgroundColor = SFColor.mainBlueColor
//        self.uploadBtn.addTarget(self, action: #selector(onUploadBtnTouch(sender:)), for: .touchUpInside)
//        self.uploadBtn.titleLabel?.textAlignment = .left
//        self.uploadBtn.layer.masksToBounds = true;
//        self.uploadBtn.layer.cornerRadius = 20;
//        self.view.addSubview(self.uploadBtn)
//        
//        self.retryBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
//        self.retryBtn.setTitle("Retry", for: .normal)
//        self.retryBtn.titleLabel?.textColor = .white
//        self.retryBtn.backgroundColor = SFColor.mainBlueColor
//        self.retryBtn.addTarget(self, action: #selector(onUploadBtnTouch(sender:)), for: .touchUpInside)
//        self.retryBtn.titleLabel?.textAlignment = .left
//        self.retryBtn.layer.masksToBounds = true;
//        self.retryBtn.layer.cornerRadius = 20;
//        self.view.addSubview(self.retryBtn)
//        
//        self.codeDescLabel.text = "上传成功后，文件码会出现在下方，长按可复制";
//        self.codeDescLabel.textColor = SFColor.color999999
//        self.codeDescLabel.font = UIFont.boldSystemFont(ofSize: 14)
//        self.view.addSubview(self.codeDescLabel)
//        
//        self.codeLabel.text = "";
//        self.codeLabel.textColor = SFColor.color333333
//        self.codeLabel.font = UIFont.boldSystemFont(ofSize: 17)
//        self.codeLabel.backgroundColor = SFColor.colorf5f5f5
//        self.codeLabel.isUserInteractionEnabled = true
//        let tapGesture = UITapGestureRecognizer.init(target:self, action: #selector(onTouchCodeLabel(sender:)))
//        self.codeLabel.addGestureRecognizer(tapGesture)
//        self.view.addSubview(self.codeLabel)
//    }
//    
//    override func makeConstraint() {
//        let statusBarHeight = UIDevice.vg_statusBarHeight()
//        self.backBtn.snp.makeConstraints { make in
//            make.left.equalTo(10)
//            make.top.equalTo(statusBarHeight)
//            make.width.equalTo(60)
//            make.height.equalTo(30)
//        }
//        
//        self.chooseDevBtn.snp.makeConstraints { make in
//            make.right.equalTo(-20)
//            make.top.equalTo(self.backBtn)
//            make.width.equalTo(120)
//            make.height.equalTo(30)
//        }
//        
//        self.deviceLabel.snp.makeConstraints { make in
//            make.left.equalTo(20)
//            make.top.equalTo(self.backBtn.snp_bottomMargin).offset(20);
//        }
//        
//        self.targetLabel.snp.makeConstraints { make in
//            make.left.equalTo(self.deviceLabel)
//            make.top.equalTo(self.deviceLabel.snp_bottomMargin).offset(10);
//            make.right.equalTo(-20)
//        }
//        
//        self.logView.snp.makeConstraints { make in
//            make.leading.trailing.equalTo(self.view)
//            make.top.equalTo(self.targetLabel.snp_bottomMargin).offset(10)
//            make.height.equalTo(200)
//        }
//        
//        self.progressBar.snp.makeConstraints { make in
//            make.leading.equalTo(20)
//            make.trailing.equalTo(-20)
//            make.top.equalTo(self.logView.snp_bottomMargin).offset(5)
//            make.height.equalTo(20)
//        }
//        
//        self.uploadBtn.snp.makeConstraints { make in
//            make.leading.equalTo(20)
//            make.trailing.equalTo(-20)
//            make.top.equalTo(self.progressBar.snp_bottomMargin).offset(20)
//            make.height.equalTo(40)
//        }
//        
//        self.retryBtn.snp.makeConstraints { make in
//            make.leading.equalTo(20)
//            make.trailing.equalTo(-20)
//            make.top.equalTo(self.uploadBtn.snp_bottomMargin).offset(10)
//            make.height.equalTo(40)
//        }
//        
//        self.codeDescLabel.snp.makeConstraints { make in
//            make.leading.equalTo(20)
//            make.trailing.equalTo(-20)
//            make.top.equalTo(self.retryBtn.snp_bottomMargin).offset(20)
//            make.height.equalTo(30)
//        }
//        
//        self.codeLabel.snp.makeConstraints { make in
//            make.leading.equalTo(20)
//            make.trailing.equalTo(-20)
//            make.top.equalTo(self.codeDescLabel.snp_bottomMargin).offset(10)
//            make.height.equalTo(40)
//        }
//        
//    }
//    
//    @objc private func onBackTouch(sender:Any){
//        SFLog.i("")
//        self.navigationController?.popViewController(animated: true)
//     }
//
//    @objc private func onChooseDevBtnTouch(sender:Any){
//        SFLog.i("")
//        let searchVC = GeneralOTASearchVC.init()
//        searchVC.completion = {[weak self]identifierString in
//            self?.targetLabel.text = identifierString
//            self?.targetDevIdentifier = identifierString
//        }
//        self.navigationController?.pushViewController(searchVC, animated: true)
//     }
//    
//    @objc private func onUploadBtnTouch(sender:Any){
//        SFLog.i("")
//        if let identifier = self.targetDevIdentifier{
//            self.retryBtn.isHidden = true;
//            self.isCollectDone = false
//            self.codeLabel.text = ""
//            self.collectManager.readAllLogWithIdentifier(identifier)
//        }else{
//            SVProgressHUD.showInfo(withStatus: "请先选择设备")
//        }
//        
//     }
//    
//    @objc private func onRetryBtnTouch(sender:Any){
//        SFLog.i("")
//        if(self.isCollectDone){
//            self.uploadToServer(watchInfo:self.collectManager.watchInfo!)
//        }else{
//            self.collectManager.retry()
//        }
//        
//     }
//    
//    @objc private func onTouchCodeLabel(sender:Any){
//        SFLog.i("")
//        if(self.codeLabel.text?.count == 0){
//            return
//        }
//        let pastboard = UIPasteboard.general
//        pastboard.string = self.codeLabel.text
//        SVProgressHUD.showInfo(withStatus: "已复制")
//     }
//    
//    func collectLogManager(manager: SFReaderSDK.SFCollectLogManager, updateStatus state: SFReaderSDK.SFCollectLogManagerStatus) {
//        SFLog.i("collectLogManager updateStatus=\(state)")
//        self.logView.appendLog("update status = \(state.desc())")
//        progressBar.setDesc(state.desc())
//    }
//    
//    func collectLogManager(manager: SFReaderSDK.SFCollectLogManager, progress totalBytes: Int, completedBytes: Int) {
//        let progress = Float(completedBytes) / Float(totalBytes);
//        SFLog.i("progress:current=\(completedBytes),total=\(totalBytes),percent=\(progress)")
//        progressBar.setProgress(progress)
//       
//    }
//    
//    func collectLogManager(manager: SFReaderSDK.SFCollectLogManager, complete success: Bool, error: SFReaderSDK.SFReaderError?) {
//     
//        var log = "task complete.success=\(success)"
//        if(error != nil){
//            log = "❌\(log),error=\(error!.errorDes)"
//        }
//        SFLog.i(log)
//        self.logView.appendLog(log)
//        var msg = ""
//        if(success){
//            msg = "收集日志成功"
//            self.isCollectDone = true
//            self.uploadToServer(watchInfo:manager.watchInfo!)
//        }else{
//            msg = "收集日志失败：\(log)"
//            SFBugly.reportError(errorCode: .SFReaderError, errorMsg: msg)
//            self.retryBtn.isHidden = false;
//        }
//    }
//    
//    private func uploadToServer(watchInfo:SFReaderWatchInfoGetResponsePacket){
//        if let zipUrl = self.collectManager.makeZipFile() {
//            SFLog.i("uploadToServer");
//            self.logView.appendLog("upload To Server...")
//           
//            NetManager.upldad(url: "upload", fileUrl: zipUrl) { responseModel in
//                let msg = "upload done. code=\(responseModel.errorCode),desc=\(responseModel.errorMessage),unique_code=\(responseModel.model?.unique_code)"
//                SFLog.i(msg)
//                self.logView.appendLog(msg)
//                if(!responseModel.isSuccess()){
//                    self.retryBtn.isHidden = false
//                }else{
//                    SFLog.i("unique_code=\(String(describing: responseModel.model?.unique_code))")
//                    self.postLog(responseModel.model?.unique_code,watchInfo: watchInfo)
//                }
//            }
//        }else{
//            let log = "make zip file error"
//            SFLog.i(log)
//            self.logView.appendLog(log)
//        }
//    }
//    
//    private func postLog(_ code:String?,watchInfo:SFReaderWatchInfoGetResponsePacket){
//        SFLog.i("postLog =\(String(describing: code))")
//      
//        if let fileCode = code{
//            var p:[String:String] = Dictionary.init()
//            let deviceId = UIDevice.current.identifierForVendor?.uuidString
//            let deviceType = UIDevice.current.model
//            let os_version = UIDevice.current.systemVersion
//            let app_ver = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
//            p.updateValue(deviceId ?? "", forKey: "mobile_deviceId")
//            p.updateValue(deviceType, forKey: "mobile_device_model")
//            p.updateValue(os_version, forKey: "mobile_os_version")
//            
//            p.updateValue(app_ver ?? "", forKey: "mobile_app_version")
//            p.updateValue(watchInfo.SN, forKey: "watch_deviceId")
//            p.updateValue(watchInfo.boradTyppe, forKey: "watch_board_type")
//            
//            p.updateValue(watchInfo.watch_app_version, forKey: "watch_version")
//            p.updateValue(fileCode, forKey: "log_unique_code")
//            
//            NetManager.post(url: "device-info",parameters: p) { responseModel in
//                let msg = "postLog done. code=\(responseModel.errorCode),desc=\(responseModel.errorMessage)"
//                SFLog.i(msg)
//                self.logView.appendLog(msg)
//                if(responseModel.isSuccess()){
//                    self.codeLabel.text = fileCode;
//                }
//            }
//        }else{
//            SFLog.i("code is nil")
//        }
//        
//    }
//    
//}
