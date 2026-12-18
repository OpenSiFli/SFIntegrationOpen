//
//  SFReadLogViewController.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/8.
//

import UIKit
import SifliReaderOCSDK
import CoreBluetooth
import Zip

class SFReadLogViewController: BaseViewController,SFReaderManagerDelegate,UITableViewDelegate,UITableViewDataSource,SFReaderItemTableViewCellDelegate,SFReaderMemItemTableViewCellDelegate,SFReaderAutioItemTableViewCellDelegate,SFReaderSetTxPowerTableViewCellDelegate,SFReaderWatchTableViewCellDelegate {
    private lazy var backBtn = UIButton.init(type:.system)
    private lazy var chooseDevBtn = UIButton.init(type: .system)
    private lazy var logView:SFLogView = SFLogView.init(frame: CGRect())
    private lazy var progressBar:SFProgressBar = SFProgressBar.init(frame: CGRect())
    private lazy var tableview:UITableView = UITableView.init()
    private lazy var deviceLabel = UILabel.init()
    private lazy var targetLabel = UILabel.init()
    private lazy var uploadBtn = UIButton.init(type: .system)
    public var targetDevIdentifier:String?
    private var dataSource = Array<SFReaderItemViewModel>.init()
    private var currentLogFiles = Array<String>.init()//当前读取到的日志文件
    private var currentAssetFiles = Array<String>.init()//当前读取到的asset文件
    private var currentAudioDumpFiles = Array<String>.init()//当前读取到audio dump文件
    private var currentHCIFiles = Array<String>.init()//当前读取到的HCI文件
    private var currentMetricsFiles = Array<String>.init()//当前读取到的Metrics文件
    private let onceUploader:SFWatchLogUploader = SFWatchLogUploader()
    private let reader = SFReaderManager.shared();
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.reader.delegate = self
//        SFReaderLogManager.share.logEnable = false;
//        SFReaderLogManager.share.delegate = self;
        self.makeDataSource()
        self.tableview.reloadData()
        self.deviceLabel.text = self.targetDevIdentifier;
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
        
        self.uploadBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.uploadBtn.setTitle("upload", for: .normal)
        self.uploadBtn.titleLabel?.textColor = SFColor.mainBlueColor
        self.uploadBtn.backgroundColor = .clear
        self.uploadBtn.isHidden = true;
        self.uploadBtn.addTarget(self, action: #selector(onUploadBtnTouch(sender:)), for: .touchUpInside)
        self.view.addSubview(self.uploadBtn)
        
        self.targetLabel.text = "";
        self.targetLabel.textColor = SFColor.color333333
        self.targetLabel.font = UIFont.systemFont(ofSize: 15)
        self.view.addSubview(self.targetLabel)
        self.view.addSubview(self.logView)
        
        self.view.addSubview(self.progressBar)
        
        tableview.delegate = self
        tableview.dataSource = self
        tableview.register(UINib.init(nibName: "SFReaderItemTableViewCell", bundle: Bundle.main), forCellReuseIdentifier:"SFReaderItemTableViewCell")
        tableview.register(UINib.init(nibName: "SFReaderMemItemTableViewCell", bundle: Bundle.main), forCellReuseIdentifier:"SFReaderMemItemTableViewCell")
        tableview.register(UINib.init(nibName: "SFReaderAutioItemTableViewCell", bundle: Bundle.main), forCellReuseIdentifier:"SFReaderAutioItemTableViewCell")
        tableview.register(UINib.init(nibName: "SFReaderSetTxPowerTableViewCell", bundle: Bundle.main), forCellReuseIdentifier:"SFReaderSetTxPowerTableViewCell")
        tableview.register(UINib.init(nibName: "SFReaderWatchTableViewCell", bundle: Bundle.main), forCellReuseIdentifier:"SFReaderWatchTableViewCell")
        
        self.view.addSubview(tableview)
       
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
        
        self.uploadBtn.snp.makeConstraints { make in
            make.right.equalTo(-20);
            make.centerY.equalTo(self.deviceLabel);
            make.width.equalTo(100);
            make.height.equalTo(30);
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
        
        tableview.snp.makeConstraints { make in
            make.left.bottom.right.equalTo(self.view)
            make.top.equalTo(self.progressBar.snp_bottomMargin).offset(10)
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
    
    @objc private func onUploadBtnTouch(sender:Any){
        SFLog.i("")
//        self.onceUploader.uploadLogOnce();
     }
        
   
    //MARK: UITableViewDelegate
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
    }
    
    //MARK: UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let model = self.dataSource[indexPath.row]
        if model.type == .Log || model.type == .Asset || model.type == .Metrics || model.type == .HCI || model.type == .FirmwareInfo {
            return 60
        }else if model.type == .Audio {
            return 170
        }else if model.type == .Mem {
            return 140
        }else if model.type == .TxPower {
            return 90
        }else if model.type == .Watch{
            return 60
        }else {
            return 0.01
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let model = self.dataSource[indexPath.row]
        if model.type == .Log || model.type == .Asset || model.type == .Metrics || model.type == .HCI || model.type == .FirmwareInfo {
            let cell = tableView.dequeueReusableCell(withIdentifier: "SFReaderItemTableViewCell") as! SFReaderItemTableViewCell
            cell.model = model
            cell.selectionStyle = .none
            cell.delegate = self;
            return cell
        }else if model.type == .Audio {
            let cell = tableView.dequeueReusableCell(withIdentifier: "SFReaderAutioItemTableViewCell") as! SFReaderAutioItemTableViewCell
            cell.model = model
            cell.selectionStyle = .none
            cell.delegate = self;
            return cell
        }else if model.type == .Mem {
            let cell = tableView.dequeueReusableCell(withIdentifier: "SFReaderMemItemTableViewCell") as! SFReaderMemItemTableViewCell
//            cell.model = model
            cell.selectionStyle = .none
            cell.delegate = self;
            return cell
        }else if model.type == .TxPower {
            let cell = tableView.dequeueReusableCell(withIdentifier: "SFReaderSetTxPowerTableViewCell") as! SFReaderSetTxPowerTableViewCell
//            cell.model = model
            cell.selectionStyle = .none
            cell.delegate = self;
            return cell
        }else if model.type == .Watch{
            let cell = tableView.dequeueReusableCell(withIdentifier: "SFReaderWatchTableViewCell") as! SFReaderWatchTableViewCell
//            cell.model = model
            cell.selectionStyle = .none
            cell.delegate = self;
            return cell
        }else {
            let cell = UITableViewCell.init()
            return cell
        }
       
    }
    
    //MARK:SFReaderItemTableViewCellDelegate Log & Asset
    func readerItemTableViewCell(_ cell: SFReaderItemTableViewCell, onOptionBtnTouch: Any, opton: Bool) {
        guard let m = cell.model  else{
            return
        }
        if cell.model?.type == .Log {
            openLogOption(option: opton)
        }else if cell.model?.type == .Asset{
            openAssetOption(option: opton)
        }else if cell.model?.type == .HCI{
            openHCIOption(option: opton)
        }
    }
    
    func readerItemTableViewCell(_ cell: SFReaderItemTableViewCell, onGetBtnTouch: Any) {
        guard let m = cell.model  else{
            return
        }
        if cell.model?.type == .Log {
            readLog()
        }else if cell.model?.type == .Asset{
            readAsset()
        }else if cell.model?.type == .HCI{
            readHCI()
        }else if cell.model?.type == .Metrics{
            readMetrics()
        }else if(cell.model?.type == .FirmwareInfo){
            readFirmwareInfo()
        }
    }
    
    func readerItemTableViewCell(_ cell: SFReaderItemTableViewCell, onClearBtnTouch: Any) {
        guard let m = cell.model  else{
            return
        }
        if cell.model?.type == .Log {
            clearLog()
        }else if cell.model?.type == .Asset{
            clearAsset()
        }else if cell.model?.type == .HCI{
            clearHCI()
        }
    }
    
    func readerItemTableViewCell(_ cell: SFReaderItemTableViewCell, onShareBtnTouch: Any) {
        guard let m = cell.model  else{
            return
        }
        if cell.model?.type == .Log {
            shareLogFiles()
        }else if cell.model?.type == .Asset{
            shareAssetFiles()
        }else if cell.model?.type == .HCI{
            shareHCIFiles()
        }else if cell.model?.type == .Metrics{
            shareMetricsFiles()
        }
    }
    //SFReaderWatchTableViewCellDelegate
    func watchTableViewCell(_ cell: SFReaderWatchTableViewCell, onSendCmdBtnTouch: Any, cmd: String) {
        self.sendFinishCommand(command: cmd)
    }
    
    func shareLogFiles(){
        if(self.currentLogFiles.count == 0){
            SVProgressHUD.showInfo(withStatus: "文件不存在")
            return
        }
        var fileURLS = Array<URL>.init()
        for path in self.currentLogFiles{
            let url = URL.init(fileURLWithPath: path)
            fileURLS.append(url)
        }
        
        do{
            let d = Date.init()
             let url = try Zip.quickZipFiles(fileURLS, fileName: "sifli_log_\(d.timeStamp)")
            self.share(path: url.path)
        }catch{
            SVProgressHUD.showInfo(withStatus: "压缩文件失败")
        }
    }
    
    func shareAssetFiles(){
        if(self.currentAssetFiles.count == 0){
            SVProgressHUD.showInfo(withStatus: "文件不存在")
            return
        }
        var fileURLS = Array<URL>.init()
        for path in self.currentAssetFiles{
            let url = URL.init(fileURLWithPath: path)
            fileURLS.append(url)
        }
        
        do{
            let d = Date.init()
             let url = try Zip.quickZipFiles(fileURLS, fileName: "sifli_asset_\(d.timeStamp)")
            self.share(path: url.path)
        }catch{
            SVProgressHUD.showInfo(withStatus: "压缩文件失败")
        }
    }
    
    func shareHCIFiles(){
        if(self.currentHCIFiles.count == 0){
            SVProgressHUD.showInfo(withStatus: "文件不存在")
            return
        }
        var fileURLS = Array<URL>.init()
        for path in self.currentHCIFiles{
            let url = URL.init(fileURLWithPath: path)
            fileURLS.append(url)
        }
        
        do{
            let d = Date.init()
             let url = try Zip.quickZipFiles(fileURLS, fileName: "sifli_hci_\(d.timeStamp)")
            self.share(path: url.path)
        }catch{
            SVProgressHUD.showInfo(withStatus: "压缩文件失败")
        }
    }
    
    func shareMetricsFiles(){
        if(self.currentMetricsFiles.count == 0){
            SVProgressHUD.showInfo(withStatus: "文件不存在")
            return
        }
        var fileURLS = Array<URL>.init()
        for path in self.currentMetricsFiles{
            let url = URL.init(fileURLWithPath: path)
            fileURLS.append(url)
        }
        
        do{
            let d = Date.init()
             let url = try Zip.quickZipFiles(fileURLS, fileName: "sifli_metrics_\(d.timeStamp)")
            self.share(path: url.path)
        }catch{
            SVProgressHUD.showInfo(withStatus: "压缩文件失败")
        }
    }

    
    //MARK:SFReaderMemItemTableViewCellDelegate
    func memItemTableViewCell(_ cell: SFReaderMemItemTableViewCell, onMemGetBtnTouch: Any, addr: String) {
        readMem(addr)
    }
    
    func memItemTableViewCell(_ cell: SFReaderMemItemTableViewCell, onSetBtnTouch: Any, addr: String, value: String) {
        setMem(addr, value: value)
    }
    
    //MARK:SFReaderAutioItemTableViewCellDelegate
    func autioItemTableViewCell(_ cell: SFReaderAutioItemTableViewCell, onOnBtnTouch: Any) {
        if let type = cell.model?.audioDumpType {
            let name = cell.model?.audioDumpTypeName! ?? ""
            self.openAudioDump(type: type, name: name)
        }else{
            SVProgressHUD.showInfo(withStatus: "请选择Audio Dump 类型")
        }
    }
    
    func autioItemTableViewCell(_ cell: SFReaderAutioItemTableViewCell, onTypeBtnTouch: Any) {
        
    }
    
    func autioItemTableViewCell(_ cell: SFReaderAutioItemTableViewCell, onSendCmdBtnTouch: Any, cmd: String) {
        self.sendAudioCommand(command: cmd)
    }
    
    func autioItemTableViewCell(_ cell: SFReaderAutioItemTableViewCell, onDelayBtnTouch: Any, delay: Int) {
        self.setAudioDelay(delay: delay)
    }
    
    func autioItemTableViewCell(_ cell: SFReaderAutioItemTableViewCell, onClearBtnTouch: Any) {
        self.clearAudioDump()
    }
    
    func autioItemTableViewCell(_ cell: SFReaderAutioItemTableViewCell, onGetBtnTouch: Any) {
        self.readAudioDump()
    }
    
    func autioItemTableViewCell(_ cell:SFReaderAutioItemTableViewCell, onShareBtnTouch:Any){
        if(self.currentAudioDumpFiles.count == 0){
            SVProgressHUD.showInfo(withStatus: "文件不存在")
            return
        }
        var fileURLS = Array<URL>.init()
        for path in self.currentAudioDumpFiles{
            let url = URL.init(fileURLWithPath: path)
            fileURLS.append(url)
        }
        
        do{
            let d = Date.init()
             let url = try Zip.quickZipFiles(fileURLS, fileName: "sifli_audio_dump_\(d.timeStamp)")
            self.share(path: url.path)
        }catch{
            SVProgressHUD.showInfo(withStatus: "压缩文件失败")
        }
    }
    
    func setTxPowerTableViewCell(_ cell: UITableViewCell, onSetBtnTouch: Any, type: UInt8, level: UInt8) {
        self.setTxPower(type: type, level: level)
    }
    
    //MARK:SFReadLogManagerDelegate
//    func readerManager(manager: SifliReaderOCSDK.SFReaderManager, updateBleState state:SFBleCoreManagerState) {
//        SFLog.i("updateBleState=\(state)")
//        self.logView.appendLog("蓝牙状态更新:\(state)")
//       
//    }
//    
//    func readerManager(manager: SifliReaderOCSDK.SFReaderManager, progressWithtotalBytes: Int, completedBytes: Int) {
//        let progress = Float(completedBytes) / Float(progressWithtotalBytes);
//        SFLog.i("progress:current=\(completedBytes),total=\(progressWithtotalBytes),percent=\(progress)")
//        progressBar.setProgress(progress)
//    }
//    
//    func readerManager(manager: SifliReaderOCSDK.SFReaderManager, complete result: SifliReaderOCSDK.SFReadLogResult, success: Bool, error: SFReaderSDK.SFReaderError?) {
//        let cmdDesc = commandDescription(command: result.requestCommand);
//        var log = "task complete.success=\(success),req=\(result.requestCommand.rawValue)，desc=\(cmdDesc),fileCount=\(result.rcvFiles.count)"
//        if(error != nil){
//            log = "❌\(log),error=\(error!.errorDes)"
//        }
//        SFLog.i(log)
//        self.logView.appendLog(log)
//        var msg = ""
//        if(success){
//            msg = "执行命令[\(cmdDesc)]成功"
//            self.readLogSuccess(result: result)
//        }else{
//            msg = "执行命令[\(cmdDesc)]失败"
//            SFBugly.reportError(errorCode: .SFReaderError, errorMsg: msg)
//        }
//        
////        SVProgressHUD.showInfo(withStatus: msg)
//    }
    
    // MARK: - 蓝牙状态更新
        func readerManager(_ manager: SFReaderManager,
                           updateBleState state: SFBleCoreManagerState) {
            SFLog.i("updateBleState=\(state)")
            self.logView.appendLog("蓝牙状态更新:\(state)")
        }

        // MARK: - 读取进度
        func readerManager(_ manager: SFReaderManager,
                           progress completedBytes: UInt,
                           total totalBytes: UInt) {
            let progress = Float(completedBytes) / Float(totalBytes);
            SFLog.i("progress:current=\(completedBytes),total=\(totalBytes),percent=\(progress)")
            progressBar.setProgress(progress)
        }

        // MARK: - 视频预览完成
        func readerManager(_ manager: SFReaderManager,
                           success: Bool,
                           errror error: SFCoreError?,
                           result: SFReadLogResult) {
            let cmdDesc = commandDescription(command: result.requestCommand);
            var log = "task complete.success=\(success),req=\(result.requestCommand.rawValue)，desc=\(cmdDesc),fileCount=\(result.rcvFiles.count)"
            if(error != nil){
                log = "❌\(log),error=\(error!.errInfo)"
            }
            SFLog.i(log)
            self.logView.appendLog(log)
            var msg = ""
            if(success){
                msg = "执行命令[\(cmdDesc)]成功"
                self.readLogSuccess(result: result)
            }else{
                msg = "执行命令[\(cmdDesc)]失败"
                SFBugly.reportError(errorCode: .SFReaderError, errorMsg: msg)
            }
        }

        // MARK: - 管理器状态更新
        func readerManager(_ manager: SFReaderManager,
                           updateManagerState state: SFBleShellStatus) {
            print("Manager 状态: \(state)")
        }
    
//    func readerLogManager(manager: SFReaderSDK.SFReaderLogManager, onLog log: SFReaderSDK.SFReaderLogModel!, logLevel level: SFReaderSDK.SFReaderLogLevel) {
//        SFLog.msg(log.message,level: .info)
//    }
    
    func readLogSuccess(result:SFReadLogResult){
        if(result.requestCommand == .reqGetLog){
            self.currentLogFiles.append(contentsOf: result.rcvFiles)
        }else if result.requestCommand == .reqGetAsset{
            self.currentAssetFiles.append(contentsOf: result.rcvFiles)
        }else if result.requestCommand == .reqGetAudioDump{
            self.currentAudioDumpFiles.append(contentsOf: result.rcvFiles)
        }else if result.requestCommand == .reqGetMem {
            if let rsp = result.responsePacket as? SFReaderMemGetResponsePacket{
                self.logView.appendLog("response:\(rsp.hexMem)")
            }
        }else if result.requestCommand == .reqGetHCI{
            self.currentHCIFiles.append(contentsOf: result.rcvFiles)
        }else if result.requestCommand == .reqGetMetrics{
            self.currentMetricsFiles.append(contentsOf: result.rcvFiles)
        }else if(result.requestCommand == .reqGetWatchInfo){
            if let rsp = result.responsePacket as? SFReaderWatchInfoGetResponsePacket{
                self.logView.appendLog("response:\(rsp.description)")
            }
        }
        
    }
    
    //MARK: Private Func
    func commandDescription(command:SFReaderCommandType) -> String{
        
        switch command{
        case .reqGetMem:
            return "读取内存"
        case .reqSetLogOption:
            return "日志开关"
        case .reqGetLog:
            return "读取日志"
        case .reqClearLog:
            return "清空日志"
        case .reqSetAssetOption:
            return "Asset 开关"
        case .reqGetAsset:
            return "读取Asset"
        case .reqClearAsset:
            return "清空Asset"
        case .reqSetAudioDumpType:
            return "开启AudioDump"
        case .reqClearAudioDump:
            return "清空AudioDump"
        case .reqSetAudioDelay:
            return "设置AudioDelay"
        case .reqSendAudioCommand:
            return "发送AudioCommand"
        case .reqGetAudioDump:
            return "读取AudioDump"
        case .reqSetMem:
            return "修改内存"
        case .reqSetHCIOption:
            return "开启HCI"
        case .reqClearHCI:
            return "清空HCI"
        case .reqGetHCI:
            return "读取HCI"
        case .reqGetMetrics:
            return "读取Metrics"
        case .reqSendFinish:
            return "发送finsh"
            
        default:
            return "未知命令"
        }
    }
    
    func makeDataSource(){
        let logItem = SFReaderItemViewModel.init(type:.Log,action:"LOG")
        self.dataSource.append(logItem)
        
        let assetItem = SFReaderItemViewModel.init(type:.Asset,action:"ASSET")
        self.dataSource.append(assetItem)
        
        let metricsItem = SFReaderItemViewModel.init(type:.Metrics,action:"METRICS")
        self.dataSource.append(metricsItem)
        
        let hciItem = SFReaderItemViewModel.init(type:.HCI,action:"HCI")
        self.dataSource.append(hciItem)
        
        let audioItem = SFReaderItemViewModel.init(type:.Audio,action:"AUDIO")
        self.dataSource.append(audioItem)
        
        let memItem = SFReaderItemViewModel.init(type:.Mem,action:"MEM")
        self.dataSource.append(memItem)
        
        let txPowerItem = SFReaderItemViewModel.init(type:.TxPower,action:"POWER")
        self.dataSource.append(txPowerItem)
        
        let firmwareItem = SFReaderItemViewModel.init(type:.FirmwareInfo,action:"FIRMWARE")
        self.dataSource.append(firmwareItem)
        
        let watchItem = SFReaderItemViewModel.init(type:.Watch,action:"WATCH")
        self.dataSource.append(watchItem)
    }
    
    func doAction(_ command:SFReaderCommandType){
        
    }
    
    func readMem(_ addr:String){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("READ_MEM:\(addr)")
            self.reader.memGetRequest(withAddress: addr, targetIdentifier: identifier);
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
        
    }
    
    func setMem(_ addr:String,value:String){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("SET_MEM:\(addr),value=\(value)")
            self.reader.memSetRequest(withAddress: addr, valueData: value, targetIdentifier: identifier)
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
        
    }
    
    func  openLogOption(option:Bool){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("REQ_SET_LOG:\(option)")
            self.reader.logOptionRequest(withOpen: option, targetIdentifier: identifier)
//            SFReaderManager.shared().logOptionRequest(open: option, targetIdentifier: identifier)
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
        
    }
    
   func readLog(){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.currentLogFiles.removeAll()
            let logDir = FolderHelper.deviceLogPath()
            self.progressBar.setDesc("Get Log")
            self.logView.appendLog("GET_LOG:\(logDir)")
            self.reader.readLogRequest(withLogDir: logDir, targetIdentifier: identifier)
//            SFReaderManager.shared().readLogRequest(logDir: logDir, targetIdentifier: identifier)
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
        
    }
    
    func clearLog(){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("REQ_CLEAR_LOG")
            self.reader.clearLogRequest(withTargetIdentifier: identifier)
//            SFReaderManager.shared().clearLogRequest(targetIdentifier: identifier)
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
    }
    
    //Asset
    func  openAssetOption(option:Bool){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("REQ_SET_ASSET:\(option)")
            self.reader.assetOptionRequest(withOpen: option, targetIdentifier: identifier)
//            SFReaderManager.shared().assetOptionRequest(open: option, targetIdentifier: identifier)
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
        
    }
    
    func readAsset(){
         SFLog.i("")
         
         if let identifier = self.targetDevIdentifier{
             self.currentAssetFiles.removeAll()
             let logDir = FolderHelper.deviceAssetPath()
             self.progressBar.setDesc("Get Asset")
             self.logView.appendLog("GET_ASSET:\(logDir)")
             self.reader.readAssetRequest(withDir: logDir, targetIdentifier: identifier)
//             SFReaderManager.shared().readAssetRequest(dir: logDir, targetIdentifier: identifier)
         }else{
             SFLog.i("请先选择设备")
             SVProgressHUD.showInfo(withStatus: "请先选择设备")
         }
         
     }
    
    func clearAsset(){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("REQ_CLEAR_ASSET")
            self.reader.clearAssetRequest(withTargetIdentifier: identifier);
//            SFReaderManager.shared().clearAssetRequest(targetIdentifier: identifier)
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
    }
    //MARK: HCI
    func  openHCIOption(option:Bool){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("REQ_SET_HCI:\(option)")
            self.reader.hciOptionRequest(withOpen: option, targetIdentifier: identifier)
//            SFReaderManager.shared().hciOptionRequest(open: option, targetIdentifier: identifier)
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
        
    }
    
    func readHCI(){
         SFLog.i("")
         
         if let identifier = self.targetDevIdentifier{
             self.currentHCIFiles.removeAll()
             let logDir = FolderHelper.deviceAssetPath()
             self.progressBar.setDesc("Get HCI")
             self.logView.appendLog("GET_HCI:\(logDir)")
             self.reader.readHCIRequest(withDir: logDir, targetIdentifier: identifier)
//             SFReaderManager.shared().readHCIRequest(dir: logDir, targetIdentifier: identifier)
         }else{
             SFLog.i("请先选择设备")
             SVProgressHUD.showInfo(withStatus: "请先选择设备")
         }
         
     }
    
    func clearHCI(){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("REQ_CLEAR_HCI")
            self.reader.clearHCIRequest(withTargetIdentifier: identifier)
//            SFReaderManager.shared().clearHCIRequest(targetIdentifier: identifier)
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
    }
    
    //MARK: Metrics
    func readMetrics(){
         SFLog.i("")
         
         if let identifier = self.targetDevIdentifier{
             self.currentMetricsFiles.removeAll()
             let logDir = FolderHelper.deviceAssetPath()
             self.progressBar.setDesc("Get METRICS")
             self.logView.appendLog("GET_METRICS:\(logDir)")
             self.reader.readMetricsRequest(withDir: logDir, targetIdentifier: identifier)
//             SFReaderManager.shared().readMetricsRequest(dir: logDir, targetIdentifier: identifier)
         }else{
             SFLog.i("请先选择设备")
             SVProgressHUD.showInfo(withStatus: "请先选择设备")
         }
         
     }
    
    //MARK: Audio Dump Private
    func openAudioDump(type:SFReaderAudioDumpType,name:String){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("REQ_SET_AUDIO_DUMP:\(name):\(type.rawValue)")
            self.reader.openAudioDumpRequest(with: type, targetIdentifier: identifier)
//            SFReaderManager.share.openAudioDumpRequest(type: type, targetIdentifier: identifier)
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
    }
    
    func clearAudioDump(){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("REQ_CLEAR_AUDIO_DUMP")
            self.reader.clearAudioDumpRequest(withTargetIdentifier: identifier)
//            SFReaderManager.share.clearAudioDumpRequest(targetIdentifier: identifier)
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
    }
    
    func setAudioDelay(delay:Int){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("REQ_SET_AUDIO_DELAY:\(delay)")
            let delayNum = UInt16(delay)
            self.reader.setAudioDelayRequestWithDelay(delayNum, targetIdentifier: identifier)
//            SFReaderManager.share.setAudioDelayRequest(delay: delayNum, targetIdentifier: identifier)
            
            
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
    }
    
    func sendAudioCommand(command:String){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("REQ_AUDIO_COMMAND:\(command)")
            self.reader.audioCommandRequest(withCommand: command, targetIdentifier: identifier)
//            SFReaderManager.share.audioCommandRequest(command: command, targetIdentifier: identifier)

        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
    }
    
    func readAudioDump(){
         SFLog.i("")
         if let identifier = self.targetDevIdentifier{
             self.currentAudioDumpFiles.removeAll()
             let logDir = FolderHelper.deviceAudioDumpPath()
             self.progressBar.setDesc("Get Audio Dump")
             self.logView.appendLog("GET_AUDIO_DUMP:\(logDir)")
             self.reader.readAudioDumpRequest(withDir: logDir, targetIdentifier: identifier)
//             SFReaderManager.share.readAudioDumpRequest(dir: logDir, targetIdentifier: identifier)
         }else{
             SFLog.i("请先选择设备")
             SVProgressHUD.showInfo(withStatus: "请先选择设备")
         }
         
     }
    
    func setTxPower(type:UInt8,level:UInt8){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("Set Tx Power:type=\(type),level=\(level)")
            if let txType = SFReaderTxType.init(rawValue: type){
                self.reader.setTxPowerRequestWith(txType, level: level, targetIdentifier: identifier)
//                SFReaderManager.share.setTxPowerRequest(txType: txType, level: level, targetIdentifier: identifier)
            }else{
                SVProgressHUD.showInfo(withStatus: "tx type 有误")
            }
           
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
    }
    
    func readFirmwareInfo(){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("READ_FIRMWARE_INFO")
            self.reader.getWatchInfo(withTargetIdentifier: identifier)
//            SFReaderManager.share.getWatchInfo(targetIdentifier: identifier)
        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
    }
    
    func sendFinishCommand(command:String){
        SFLog.i("")
        if let identifier = self.targetDevIdentifier{
            self.logView.appendLog("REQ_SEND_FINSH:\(command)")
            self.reader.sendFinishCommand(command, identifier: identifier)
            
//            SFReaderManager.share.audioCommandRequest(command: command, targetIdentifier: identifier)

        }else{
            SFLog.i("请先选择设备")
            SVProgressHUD.showInfo(withStatus: "请先选择设备")
        }
    }
    
    func testLog(){
        self.logView.appendLog("abc")
        self.logView.appendLog("abc")
        self.logView.appendLog("abc")
    }

}
