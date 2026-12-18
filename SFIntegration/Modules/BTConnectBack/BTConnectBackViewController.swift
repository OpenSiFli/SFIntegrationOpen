//
//  BTConnectBackViewController.swift
//  SFIntegration
//
//  Created by Sean on 2024/3/8.
//

import UIKit
import CoreBluetooth

class BTConnectBackViewController: BaseViewController, BTConnectBackManagerDelegate {
    private lazy var backBtn = UIButton.init(type:.system)
    private lazy var chooseDevBtn = UIButton.init(type: .system)
    private lazy var logView:SFLogView = SFLogView.init(frame: CGRect())
    private lazy var deviceLabel = UILabel.init()
    private lazy var targetLabel = UILabel.init()
    private var targetDevIdentifier:String?
    
    private lazy var startBtn = UIButton.init(type: .system)
    private lazy var stopBtn = UIButton.init(type: .system)
    private var connectBackManager:BTConnectBackManager?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.connectBackManager = BTConnectBackManager.init()
        self.connectBackManager?.delegate = self;
        // Do any additional setup after loading the view.
    }
    
    override func setupView() {
        self.view.backgroundColor = .white
        self.backBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.backBtn.setTitle("back", for: .normal)
        self.backBtn.titleLabel?.textColor = SFColor.mainBlueColor
        self.backBtn.backgroundColor = .clear
        self.backBtn.addTarget(self, action: #selector(onBackTouch(sender:)), for: .touchUpInside)
        self.backBtn.titleLabel?.textAlignment = .left
        self.view.addSubview(self.backBtn)
        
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
        
        self.startBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.startBtn.setTitle("start", for: .normal)
        self.startBtn.titleLabel?.textColor = SFColor.mainBlueColor
        self.startBtn.backgroundColor = .clear
        self.startBtn.addTarget(self, action: #selector(onStartBtnTouch(sender:)), for: .touchUpInside)
        self.startBtn.titleLabel?.textAlignment = .left
        
        self.startBtn.backgroundColor = SFColor.mainBlueColor;
        self.startBtn.setTitleColor(.white, for: .normal)
        self.startBtn.layer.masksToBounds = true
        self.startBtn.layer.cornerRadius = 10
        self.view.addSubview(self.startBtn)
        
        self.stopBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.stopBtn.setTitle("0/0", for: .normal)
        self.stopBtn.titleLabel?.textColor = SFColor.mainBlueColor
        self.stopBtn.backgroundColor = .clear
        self.stopBtn.addTarget(self, action: #selector(onStopBtnTouch(sender:)), for: .touchUpInside)
        self.stopBtn.titleLabel?.textAlignment = .left
        self.stopBtn.backgroundColor = SFColor.mainBlueColor;
        self.stopBtn.setTitleColor(.white, for: .normal)
        self.stopBtn.layer.masksToBounds = true
        self.stopBtn.layer.cornerRadius = 10
        self.view.addSubview(self.stopBtn)
    }
    
    override func makeConstraint() {
        let statusBarHeight = UIDevice.vg_statusBarHeight()
        self.backBtn.snp.makeConstraints { make in
            make.left.equalTo(10)
            make.top.equalTo(statusBarHeight)
            make.width.equalTo(60)
            make.height.equalTo(30)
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
        
        self.startBtn.snp.makeConstraints { make in
            make.left.equalTo(10)
            make.top.equalTo(self.logView.snp.bottom).offset(20)
            make.width.equalTo(60)
            make.height.equalTo(30)
        }
        
        self.stopBtn.snp.makeConstraints { make in
            make.left.equalTo(self.startBtn.snp.right).offset(10)
            make.top.equalTo(self.startBtn)
            make.width.equalTo(100)
            make.height.equalTo(30)
        }
    }
    
    @objc private func onBackTouch(sender:Any){
        SFLog.i("")
        self.navigationController?.popViewController(animated: true)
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
    
    @objc private func onStartBtnTouch(sender:Any){
        SFLog.i("")
        if(self.targetDevIdentifier == nil){
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
            return;
        }
        self.logView.appendLog("start listen\(String(describing: self.targetDevIdentifier))")
        self.connectBackManager?.startTestUUID(UUID: self.targetDevIdentifier!)
     }
    
    @objc private func onStopBtnTouch(sender:Any){
        SFLog.i("")
        
     }
    
    func connectBackManager(manager: BTConnectBackManager, didUpdateState state: CBManagerState) {
        self.logView.appendLog("ble state:\(state.rawValue)")
    }
    
    func connectBackManager(manager: BTConnectBackManager, didFoundDevice: String, successCount: Int, totalCount: Int) {
        let msg:String = "test:successCount=\(successCount),failCount=\(totalCount-successCount),total=\(totalCount)";
        self.logView.appendLog(msg)
        self.stopBtn.setTitle("\(successCount)/\(totalCount)", for: .normal)
    }
}
