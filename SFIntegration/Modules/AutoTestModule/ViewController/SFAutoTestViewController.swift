//
//  SFAutoTestViewController.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/19.
//

import UIKit
import SnapKit
import CocoaAsyncSocket

class SFAutoTestViewController: BaseViewController,SFGCDTCPServerDelegate,SFAutoTesterDelegate {
  
    
    private lazy var backBtn = UIButton.init(type:.system)
    private lazy var titleTxtLabel = UILabel.init()
    private lazy var deviceIdBtn = UIButton.init(type:.system)
    private lazy var deviceLabel = UILabel.init()
    private lazy var hostIpLabel = UILabel.init()
    private lazy var targetLabel = UILabel.init()
    private lazy var logView:SFLogView = SFLogView.init(frame: CGRect())
    private lazy var progressBar:SFProgressBar = SFProgressBar.init(frame: CGRect())
    var tcpServer:SFGCDTCPServer?
    var autoTester:SFAutoTester?
    
    override func viewDidLoad() {
        super.viewDidLoad()
//        tcpServer.delegate = self;
//        tcpServer.start()
        tcpServer = SFGCDTCPServer.init()
        tcpServer?.delegate = self;
        bind()
    }
    
    func bind(){
        tcpServer?.start()
        let ip = tcpServer?.server?.localHost;
        self.logView.appendLog("开启TCP 监听:\(String(describing: ip)):9000,deviceId:\(SFAutoTestDevice.deviceId() ?? "-")")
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
        
        self.titleTxtLabel.text = "Test Automation"
        self.titleTxtLabel.font = UIFont.systemFont(ofSize: 17)
        self.titleTxtLabel.textColor = SFColor.color333333
        self.view.addSubview(self.titleTxtLabel)
        
        self.deviceIdBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.deviceIdBtn.setTitle("DeviceId", for: .normal)
        self.deviceIdBtn.titleLabel?.textColor = SFColor.mainBlueColor
        self.deviceIdBtn.backgroundColor = .clear
        self.deviceIdBtn.addTarget(self, action: #selector(onDevviceIdBtnTouch(sender:)), for: .touchUpInside)
        self.deviceIdBtn.titleLabel?.textAlignment = .left
        self.view.addSubview(self.deviceIdBtn)
        
        self.deviceLabel.text = "目标设备";
        self.deviceLabel.textColor = SFColor.color333333
        self.deviceLabel.font = UIFont.systemFont(ofSize: 15)
        self.view.addSubview(self.deviceLabel)
        
        self.hostIpLabel.text = "主机:未连接";
        self.hostIpLabel.textColor = SFColor.color333333
        self.hostIpLabel.font = UIFont.systemFont(ofSize: 15)
        self.view.addSubview(self.hostIpLabel)
        
        self.targetLabel.text = "---";
        self.targetLabel.textColor = SFColor.color333333
        self.targetLabel.font = UIFont.systemFont(ofSize: 15)
        self.view.addSubview(self.targetLabel)
        self.view.addSubview(self.logView)
        
        self.view.addSubview(self.progressBar)
        
        
    }
    
    override func makeConstraint() {
        let statusBarHeight = UIDevice.vg_statusBarHeight()
        self.backBtn.snp.makeConstraints { make in
            make.left.equalTo(10)
            make.top.equalTo(statusBarHeight)
            make.width.equalTo(60)
            make.height.equalTo(30)
        }
        
        self.titleTxtLabel.snp.makeConstraints { make in
            make.centerX.equalTo(self.view)
            make.centerY.equalTo(self.backBtn)
           
        }
        
        self.deviceIdBtn.snp.makeConstraints { make in
            make.trailing.equalTo(-20)
            make.centerY.equalTo(self.backBtn)
            make.height.equalTo(30)
            make.width.equalTo(80)
        }
        
        self.deviceLabel.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.backBtn.snp_bottomMargin).offset(20);
        }

        self.hostIpLabel.snp.makeConstraints { make in
            make.trailing.equalTo(-20)
            make.top.equalTo(self.deviceLabel)
        }

        self.targetLabel.snp.makeConstraints { make in
            make.left.equalTo(self.deviceLabel)
            make.top.equalTo(self.deviceLabel.snp_bottomMargin).offset(10);
            make.right.equalTo(-20)
        }
        
        self.logView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(self.view)
            make.top.equalTo(self.targetLabel.snp_bottomMargin).offset(10)
            make.bottom.equalTo(self.progressBar.snp.top).offset(-10)
        }
        
        self.progressBar.snp.makeConstraints { make in
            make.leading.equalTo(20)
            make.trailing.equalTo(-20)
            make.bottom.equalTo(self.view.snp_bottomMargin).offset(-30)
            make.height.equalTo(20)
        }
    }
    
    @objc private func onBackTouch(sender:Any){
        SFLog.i("")
   
        self.navigationController?.popViewController(animated: true)
     }
    
    @objc private func onDevviceIdBtnTouch(sender:Any){
        SFLog.i("")
        self.showTextInput(title: "DeviceId", message: "请输入DeviceId") { text in
            SFAutoTestDevice.saveDeviceId(text)
            self.logView.appendLog("save DeviceId=>\(text)")
        }
     }
    //执行测试任务，排他性
    func makeTester(cmd:SFAutoTestCommand){
        if(self.autoTester != nil){
            SFLog.e("❌当前正在测试，拒绝执行收到的自动测试任务.")
            return
        }
        if cmd.type == .otaNand {
            self.autoTester = SFOTANandTester.init()
            self.autoTester?.delegate = self;
            self.autoTester?.startCommand(cmd)
        } else if cmd.type == .otaNorV2 {
            self.autoTester = SFOTANorV2Tester.init()
            self.autoTester?.delegate = self;
            self.autoTester?.startCommand(cmd)
        } else if cmd.type == .watchFace {
            self.autoTester = SFDiaplateTester.init()
            self.autoTester?.delegate = self;
            self.autoTester?.startCommand(cmd)
        }
    }
    
    //执行命令
    func excuteCmd(cmd:SFAutoTestCommand){
        SFLog.i("excuteCmd=\(cmd.desc())")
        if cmd.type == .stopAll {
            if let rsp = self.autoTester?.stop() {
                self.tcpServer?.sendResponse(rsp)
            }
        }else if cmd.type == .queryState {
            let runing = self.autoTester != nil;
            var taskId:String?
            if let tester = self.autoTester {
                taskId = tester.currentTaskId()
            }
            let rsp = SFAutoTestQueryStateResponse.init(runing: runing,taskId: taskId)
            self.tcpServer?.sendResponse(rsp)
        }
    }
    
    func sendSucessResponse(_ rsp:SFAutoTestResponse){
       
        self.tcpServer?.sendResponse(rsp)
    }
    
    func sendFailResponse(_ rsp:SFAutoTestResponse){
        self.tcpServer?.sendResponse(rsp)
    }

    func tcpServer(server: SFGCDTCPServer, onReceiveCmd: SFAutoTestCommand) {
        let hasTester = self.autoTester != nil;
        self.logView.appendLog("received cmd1 from \(String(describing: server.client?.client.connectedHost)),hasTester=\(hasTester)")
        self.logView.appendLog(onReceiveCmd.desc())
        self.makeTester(cmd: onReceiveCmd)
        self.excuteCmd(cmd: onReceiveCmd)
    }
    
    func tcpServer(server: SFGCDTCPServer, onUserConnected ip: String) {
        self.hostIpLabel.text = "主机:\(ip)"
    }
    
    func tcpServer(server: SFGCDTCPServer, onUserDisConnected ip: String) {
        self.hostIpLabel.text = "主机:未连接"
    }
    
    //MARK: SFAutoTesterDelegate
    func autoTester(_ tester:SFAutoTester,onLog log:String){
        self.logView.appendLog(log)
    }
    func autoTester(_ tester:SFAutoTester,onResult success:Bool,error:String?,task:SFAutoTestCommand,rsp:SFAutoTestResponse){
        SFLog.i("测试结束.success=\(success),error=\(String(describing: error))")
        if success {
            self.logView.appendLog("✅测试成功")
            self.sendSucessResponse(rsp)
        }else {
            self.logView.appendLog("❌测试失败,error=\(String(describing: error))")
            self.sendFailResponse(rsp)
        }
        self.autoTester = nil;
    }
    func autoTester(_ tester:SFAutoTester,progress percent:Float,name:String){
        self.progressBar.setDesc(name)
        self.progressBar.setProgress(percent)
    }
    
    func autoTester(_ tester: SFAutoTester, willBeginOnDevice dev: String) {
        self.targetLabel.text = dev
    }

}
