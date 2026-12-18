//
//  PeerCheckViewController.swift
//  SFIntegration
//
//  Created by Sean on 2024/11/21.
//

import UIKit

class PeerCheckViewController: BaseViewController {
    private lazy var backBtn = UIButton.init(type:.system)
    private lazy var chooseDevBtn = UIButton.init(type: .system)
    private lazy var deviceLabel = UILabel.init()
    private lazy var targetLabel = UILabel.init()
    private var targetDevIdentifier:String?
    
    private lazy var startBtn = UIButton.init(type: .system)
    private let tester:BluetoothPeerChecker = BluetoothPeerChecker.init()
    
    override func viewDidLoad() {
        super.viewDidLoad()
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
        
        self.startBtn.titleLabel?.font = UIFont.systemFont(ofSize: 17)
        self.startBtn.setTitle("Connect And Set Notify", for: .normal)
        self.startBtn.titleLabel?.textColor = SFColor.mainBlueColor
        self.startBtn.backgroundColor = .clear
        self.startBtn.addTarget(self, action: #selector(onConnectBtnTouch(sender:)), for: .touchUpInside)
        self.view.addSubview(self.startBtn)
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
        
        self.startBtn.snp.makeConstraints { make in
            make.left.equalTo(self.targetLabel);
            make.top.equalTo(self.targetLabel.snp_bottomMargin).offset(20);
            make.width.equalTo(120);
            make.height.equalTo(40);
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
    
    @objc private func onConnectBtnTouch(sender:Any){
        SFLog.i("")
        if let identifer = self.targetDevIdentifier{
            self.tester.startScan(withServicesFilter: false, deviceUUID: identifer)
        }
       
     }
}
