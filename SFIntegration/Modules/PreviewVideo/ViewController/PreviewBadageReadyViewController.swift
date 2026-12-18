//
//  PreviewBadageReadyViewController.swift
//  SFIntegration
//
//  Created by congqiang on 2026/7/17.
//

import UIKit
import SifliOtaSDK

class PreviewBadageReadyViewController: BaseViewController {

    // MARK: - UI Components
    private lazy var backBtn = UIButton(type: .system)
    
    // 通信方式选择
    private lazy var communicationSegmented: UISegmentedControl = {
        let items = ["BLE", "Socket Client"]
        let segmented = UISegmentedControl(items: items)
        segmented.selectedSegmentIndex = 0
//        segmented.backgroundColor = .white
////        segmented.selectedSegmentTintColor = SFColor.mainBlueColor
//        segmented.setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
//        segmented.setTitleTextAttributes([.foregroundColor: UIColor.darkGray], for: .normal)
        segmented.addTarget(self, action: #selector(onCommunicationModeChanged(sender:)), for: .valueChanged)
        return segmented
    }()
    
    // 搜索蓝牙设备
    private lazy var searchDeviceBtn: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("搜索蓝牙设备", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = SFColor.mainBlueColor
        button.layer.cornerRadius = 6
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(onSearchDeviceTouch(sender:)), for: .touchUpInside)
        return button
    }()
    
    // 显示搜索到的设备UUID
    private lazy var deviceLabel: UILabel = {
        let label = UILabel()
        label.text = "---"
        label.textColor = SFColor.color333333
        label.font = UIFont.systemFont(ofSize: 15)
        label.textAlignment = .center
        label.backgroundColor = UIColor(white: 0.95, alpha: 1)
        label.layer.cornerRadius = 6
        label.layer.masksToBounds = true
        return label
    }()
    
    // IP 输入
    private lazy var ipLabel: UILabel = {
        let label = UILabel()
        label.text = "IP"
        label.textColor = SFColor.color333333
        label.font = UIFont.systemFont(ofSize: 15)
        return label
    }()
    
    private lazy var ipTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "请输入IP地址"
        textField.text = "192.168.49.1"
        textField.textColor = .black
        textField.backgroundColor = UIColor(white: 0.95, alpha: 1)
        textField.layer.cornerRadius = 6
        textField.layer.masksToBounds = true
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 0))
        textField.leftViewMode = .always
        textField.keyboardType = .numbersAndPunctuation
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    // Port 输入
    private lazy var portLabel: UILabel = {
        let label = UILabel()
        label.text = "Port"
        label.textColor = SFColor.color333333
        label.font = UIFont.systemFont(ofSize: 15)
        return label
    }()
    
    private lazy var portTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "请输入端口号"
        textField.text = "2025"
        textField.textColor = .black
        textField.backgroundColor = UIColor(white: 0.95, alpha: 1)
        textField.layer.cornerRadius = 6
        textField.layer.masksToBounds = true
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 0))
        textField.leftViewMode = .always
        textField.keyboardType = .numberPad
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    private lazy var widthLabel: UILabel = {
        let label = UILabel()
        label.text = "Width"
        label.textColor = SFColor.color333333
        label.font = UIFont.systemFont(ofSize: 15)
        return label
    }()
    
    private lazy var widthTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "投屏宽度"
        textField.text = "400"
        textField.textColor = .black
        textField.backgroundColor = UIColor(white: 0.95, alpha: 1)
        textField.layer.cornerRadius = 6
        textField.layer.masksToBounds = true
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 0))
        textField.leftViewMode = .always
        textField.keyboardType = .numberPad
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    private lazy var heightLabel: UILabel = {
        let label = UILabel()
        label.text = "Height"
        label.textColor = SFColor.color333333
        label.font = UIFont.systemFont(ofSize: 15)
        return label
    }()
    
    private lazy var heightTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "投屏高度"
        textField.text = "400"
        textField.textColor = .black
        textField.backgroundColor = UIColor(white: 0.95, alpha: 1)
        textField.layer.cornerRadius = 6
        textField.layer.masksToBounds = true
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 0))
        textField.leftViewMode = .always
        textField.keyboardType = .numberPad
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    private lazy var qualityLabel: UILabel = {
        let label = UILabel()
        label.text = "Quality"
        label.textColor = SFColor.color333333
        label.font = UIFont.systemFont(ofSize: 15)
        return label
    }()
    
    private lazy var qualityTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "JpegQuality"
        textField.text = "0.5"
        textField.textColor = .black
        textField.backgroundColor = UIColor(white: 0.95, alpha: 1)
        textField.layer.cornerRadius = 6
        textField.layer.masksToBounds = true
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 0))
        textField.leftViewMode = .always
        textField.keyboardType = .numbersAndPunctuation
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    private lazy var maxFpsLabel: UILabel = {
        let label = UILabel()
        label.text = "Max Fps"
        label.textColor = SFColor.color333333
        label.font = UIFont.systemFont(ofSize: 15)
        return label
    }()
    
    private lazy var maxFpsTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "fps"
        textField.text = "20"
        textField.textColor = .black
        textField.backgroundColor = UIColor(white: 0.95, alpha: 1)
        textField.layer.cornerRadius = 6
        textField.layer.masksToBounds = true
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 0))
        textField.leftViewMode = .always
        textField.keyboardType = .numberPad
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    // 跳转到电子吧唧按钮
    private lazy var goToBadageBtn: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("电子吧唧", for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = SFColor.mainBlueColor
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.addTarget(self, action: #selector(onGoToBadageTouch(sender:)), for: .touchUpInside)
        return button
    }()
    
    // MARK: - Properties
    public var targetDevIdentifier: String?
    private var ip: String?
    private var port: Int = 0
    private var selectedMode: Int = 0 // 0: BLE, 1: Socket Client

    override func viewDidLoad() {
        super.viewDidLoad()
        // 默认选中 BLE
        updateUIBasedOnMode()
        self.deviceLabel.text = targetDevIdentifier;
    }
    
    override func setupView() {
        self.view.backgroundColor = .white
        
        // 返回按钮
        self.backBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.backBtn.setTitle("back", for: .normal)
        self.backBtn.titleLabel?.textColor = SFColor.mainBlueColor
        self.backBtn.backgroundColor = .clear
        self.backBtn.addTarget(self, action: #selector(onBackTouch(sender:)), for: .touchUpInside)
        self.view.addSubview(self.backBtn)
        
        // 通信方式选择
        self.view.addSubview(communicationSegmented)
        
        // 搜索蓝牙设备按钮
        self.view.addSubview(searchDeviceBtn)
        
        // 设备UUID显示
        self.view.addSubview(deviceLabel)
        
        // IP
        self.view.addSubview(ipLabel)
        self.view.addSubview(ipTextField)
        
        // Port
        self.view.addSubview(portLabel)
        self.view.addSubview(portTextField)
        
        self.view.addSubview(self.widthLabel)
        self.view.addSubview(self.widthTextField)
        
        self.view.addSubview(self.heightLabel)
        self.view.addSubview(self.heightTextField)
        
        self.view.addSubview(self.qualityLabel)
        self.view.addSubview(self.qualityTextField)
        
        self.view.addSubview(self.maxFpsLabel)
        self.view.addSubview(self.maxFpsTextField)
        
        // 跳转按钮
        self.view.addSubview(goToBadageBtn)
    }
    
    override func makeConstraint() {
        let statusTop = UIDevice.vg_statusBarHeight()
        let padding: CGFloat = 20
        let labelWidth: CGFloat = 100
        let textFieldHeight: CGFloat = 44
        
        // 返回按钮
        self.backBtn.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(statusTop)
            make.width.equalTo(60)
            make.height.equalTo(30)
        }
        
        // 通信方式选择
        self.communicationSegmented.snp.makeConstraints { make in
            make.left.equalTo(padding)
            make.right.equalTo(-padding)
            make.top.equalTo(self.backBtn.snp.bottom).offset(30)
            make.height.equalTo(40)
        }
        
        // 搜索蓝牙设备按钮
        self.searchDeviceBtn.snp.makeConstraints { make in
            make.left.equalTo(padding)
            make.right.equalTo(-padding)
            make.top.equalTo(self.communicationSegmented.snp.bottom).offset(20)
            make.height.equalTo(44)
        }
        
        // 设备UUID显示
        self.deviceLabel.snp.makeConstraints { make in
            make.left.equalTo(padding)
            make.right.equalTo(-padding)
            make.top.equalTo(self.searchDeviceBtn.snp.bottom).offset(12)
            make.height.equalTo(40)
        }
        
        // IP Label
        self.ipLabel.snp.makeConstraints { make in
            make.left.equalTo(padding)
            make.top.equalTo(self.deviceLabel.snp.bottom).offset(30)
            make.width.equalTo(labelWidth)
            make.height.equalTo(textFieldHeight)
        }
        
        // IP TextField
        self.ipTextField.snp.makeConstraints { make in
            make.left.equalTo(self.ipLabel.snp.right).offset(10)
            make.right.equalTo(-padding)
            make.top.equalTo(self.ipLabel)
            make.height.equalTo(textFieldHeight)
        }
        
        // Port Label
        self.portLabel.snp.makeConstraints { make in
            make.left.equalTo(padding)
            make.top.equalTo(self.ipLabel.snp.bottom).offset(16)
            make.width.equalTo(labelWidth)
            make.height.equalTo(textFieldHeight)
        }
        
        // Port TextField
        self.portTextField.snp.makeConstraints { make in
            make.left.equalTo(self.portLabel.snp.right).offset(10)
            make.right.equalTo(-padding)
            make.top.equalTo(self.portLabel)
            make.height.equalTo(textFieldHeight)
        }
        
        // Width Label
        self.widthLabel.snp.makeConstraints { make in
            make.left.equalTo(padding)
            make.top.equalTo(self.portLabel.snp.bottom).offset(16)
            make.width.equalTo(labelWidth)
            make.height.equalTo(textFieldHeight)
        }
        
        // Width TextField
        self.widthTextField.snp.makeConstraints { make in
            make.left.equalTo(self.widthLabel.snp.right).offset(10)
            make.right.equalTo(-padding)
            make.top.equalTo(self.widthLabel)
            make.height.equalTo(textFieldHeight)
        }
        
        // Height Label
        self.heightLabel.snp.makeConstraints { make in
            make.left.equalTo(padding)
            make.top.equalTo(self.widthLabel.snp.bottom).offset(16)
            make.width.equalTo(labelWidth)
            make.height.equalTo(textFieldHeight)
        }
        
        // Height TextField
        self.heightTextField.snp.makeConstraints { make in
            make.left.equalTo(self.heightLabel.snp.right).offset(10)
            make.right.equalTo(-padding)
            make.top.equalTo(self.heightLabel)
            make.height.equalTo(textFieldHeight)
        }
        
        // Quality Label
        self.qualityLabel.snp.makeConstraints { make in
            make.left.equalTo(padding)
            make.top.equalTo(self.heightLabel.snp.bottom).offset(16)
            make.width.equalTo(labelWidth)
            make.height.equalTo(textFieldHeight)
        }
        
        // Height TextField
        self.qualityTextField.snp.makeConstraints { make in
            make.left.equalTo(self.qualityLabel.snp.right).offset(10)
            make.right.equalTo(-padding)
            make.top.equalTo(self.qualityLabel)
            make.height.equalTo(textFieldHeight)
        }
        
        // max fps Label
        self.maxFpsLabel.snp.makeConstraints { make in
            make.left.equalTo(padding)
            make.top.equalTo(self.qualityLabel.snp.bottom).offset(16)
            make.width.equalTo(labelWidth)
            make.height.equalTo(textFieldHeight)
        }
        
        // Height TextField
        self.maxFpsTextField.snp.makeConstraints { make in
            make.left.equalTo(self.maxFpsLabel.snp.right).offset(10)
            make.right.equalTo(-padding)
            make.top.equalTo(self.maxFpsLabel)
            make.height.equalTo(textFieldHeight)
        }
        
        // 跳转按钮
        self.goToBadageBtn.snp.makeConstraints { make in
            make.left.equalTo(padding)
            make.right.equalTo(-padding)
            make.bottom.equalTo(self.view.safeAreaLayoutGuide.snp.bottom).offset(-30)
            make.height.equalTo(50)
        }
    }
    
    // MARK: - Actions
    @objc private func onBackTouch(sender: Any) {
        SFLog.i("")
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc private func onCommunicationModeChanged(sender: UISegmentedControl) {
        selectedMode = sender.selectedSegmentIndex
        updateUIBasedOnMode()
    }
    
    @objc private func onSearchDeviceTouch(sender: Any) {
        // TODO: 实现搜索蓝牙设备逻辑
        SFLog.i("搜索蓝牙设备")
        let searchVC = GeneralOTASearchVC.init()
        searchVC.completion = {[weak self]identifierString in
            self?.deviceLabel.text = identifierString
            self?.targetDevIdentifier = identifierString
        }
        self.navigationController?.pushViewController(searchVC, animated: true)
    }
    
    @objc private func onGoToBadageTouch(sender: Any) {
        // TODO: 实现跳转到电子吧唧拍照页面
        SFLog.i("跳转到电子吧唧")
        
        let width =  Int.init(self.widthTextField.text ?? "250", radix: 10);
        let height = Int.init(self.heightTextField.text ?? "250", radix: 10)
        let quality = Float.init(self.qualityTextField.text ?? "0.5")
        let maxFps =  Int.init(self.maxFpsTextField.text ?? "10", radix: 10);
       
        let vc = PreviewBadageViewController.init()
        var transMode:SFTransmissionMode = .ble
        var port:UInt16 = 2025
        if(selectedMode == 0){
            transMode = .ble
            if(self.targetDevIdentifier == nil){
                SVProgressHUD.showInfo(withStatus: "请选择蓝牙设备")
                return;
            }
        }else if(selectedMode == 1){
            transMode = .socketClient
            if SFStringUtil.isNullOrEmpty(self.ipTextField.text ?? "") {
                SVProgressHUD.showInfo(withStatus: "请填写ip")
                return
            }
            
            if SFStringUtil.isNullOrEmpty(self.portTextField.text ?? "") {
                SVProgressHUD.showInfo(withStatus: "请填写port")
                return
            }
            port = UInt16.init(self.portTextField.text ?? "2025", radix: 10) ?? 2025;
        }
        vc.transMode = transMode;
        vc.targetDevIdentifier = self.targetDevIdentifier;
        vc.ip = self.ipTextField.text!;
        vc.targetWidth = width!;
        vc.targetHeight = height!;
        vc.jpegQuality = quality!;
        vc.maxFps = maxFps!;
        
        vc.port = port;
//            vc.setBleTransMode()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    // MARK: - Private Methods
    private func updateUIBasedOnMode() {
        let isBLE = selectedMode == 0
        
        // BLE 模式下，搜索设备按钮可用，IP/Port 不可用
        searchDeviceBtn.isEnabled = isBLE
        searchDeviceBtn.alpha = isBLE ? 1.0 : 0.5
        
        ipTextField.isEnabled = !isBLE
        ipTextField.alpha = isBLE ? 0.5 : 1.0
        
        portTextField.isEnabled = !isBLE
        portTextField.alpha = isBLE ? 0.5 : 1.0
        
        // BLE 模式下显示设备UUID，Socket 模式下隐藏或置灰
        deviceLabel.isHidden = !isBLE
    }
}
