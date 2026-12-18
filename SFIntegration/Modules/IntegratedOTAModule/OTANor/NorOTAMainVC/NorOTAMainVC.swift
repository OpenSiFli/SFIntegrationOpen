import UIKit
import SifliOTAManagerSDK
import CoreBluetooth

fileprivate let ConsoleCellKey = "ConsoleCellKey"
fileprivate let NorImageFileInfoCellKey = "NorImageFileInfoCellKey"

enum NorVersion:String{
    case v1 = "V1"
    case v2 = "V2"
}

enum OTANorTriggerMode{
    case normal
    case force
    case resume
}

class NorOTAMainVC: UIViewController,SFOTAManagerDelegate,UITableViewDelegate,UITableViewDataSource,NorImageFileInfoCellDelegate,SFOTALogManagerDelegate  {

    @IBOutlet weak var topTitleLabel: UILabel!
    @IBOutlet weak var targetDevLabel: UILabel!
    
    @IBOutlet weak var ctrlFileLabel: UILabel!
    
    @IBOutlet weak var fileTableView: UITableView!
    
    @IBOutlet weak var logTableView: UITableView!
    
    @IBOutlet weak var speedLabel: UILabel!
    @IBOutlet weak var startForceButton: UIButton!
    private let version:NorVersion
    
    let progressStageLabel = UILabel.init()
    let progressBar = QProgressBar.init()
    
    private var processContents = Array<String>.init()
    private var timeFormatter = DateFormatter.init()
    
    let manager = SFOTAManager.share
    
    public var targetDevIdentifier:String?
    private var ctrlFileUrl:URL?
    private var imageFileInfoArray = Array<(URL,NorImageID?)>.init()
    private let speedView = SpeedView.init()
    
    init(version:NorVersion) {
        self.version = version
        super.init(nibName: "NorOTAMainVC", bundle: Bundle.main)
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        SFLog.i("")
        self.topTitleLabel.text = "OTA Nor \(self.version.rawValue)"
        
        self.startForceButton.isHidden = self.version == .v2
        
        timeFormatter.dateFormat = "HH:mm:ss SSS"
        
        manager.delegate = self
        //关闭OTASDK的日志输出，让它委托给这里处理，并且转发到bugly.
        SFOTALogManager.share.logEnable = false
        SFOTALogManager.share.delegate = self;
        
        logTableView.separatorStyle = .none
        logTableView.dataSource = self
        logTableView.delegate = self
        logTableView.backgroundColor = UIColor.init(red: 56.0/255.0, green: 56.0/255.0, blue: 56.0/255.0, alpha: 1)
        
        fileTableView.separatorStyle = .none
        fileTableView.dataSource = self
        fileTableView.delegate = self
        fileTableView.layer.borderColor = UIColor.init(red: 240.0/255.0, green: 240.0/255.0, blue: 240.0/255.0, alpha: 1.0).cgColor
        fileTableView.layer.borderWidth = 1.0
        
        self.progressStageLabel.text = "Nor"
        self.progressStageLabel.font = UIFont.systemFont(ofSize: 10.0)
        self.progressStageLabel.textAlignment = .right
        self.progressStageLabel.textColor = .black
        self.view.addSubview(progressStageLabel)
        
        self.view.addSubview(progressBar)
        self.targetDevLabel.text = self.targetDevIdentifier;
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        progressBar.frame = CGRect.init(x: 0, y: 0, width: 260, height: 10)
        progressBar.center = CGPoint.init(x: self.view.frame.width/2.0+30, y: (fileTableView.frame.maxY+logTableView.frame.origin.y)/2.0)
        
        let labelW:CGFloat = 100
        let labelH:CGFloat = 30
        progressStageLabel.frame = CGRect.init(x: progressBar.frame.minX-labelW, y: fileTableView.frame.maxY, width: labelW, height: labelH)
    }

    @IBAction func clickBackButton(_ sender: Any) {
        SFLog.i("")
        showAlert(title: "⚠️警告⚠️", message: "退出该页面会导致蓝牙断开，确定退出?") {[weak self] in
            self?.manager.stop()
            self?.navigationController?.popViewController(animated: true)
        }
    }
    @IBAction func clickSelectTargetDeviceButton(_ sender: Any) {
        SFLog.i("")
        let searchVC = GeneralOTASearchVC.init()
        searchVC.completion = {[weak self]identifierString in
            self?.targetDevLabel.text = identifierString
            self?.targetDevIdentifier = identifierString
        }
        self.navigationController?.pushViewController(searchVC, animated: true)
    }
    @IBAction func clickSelectCtrlFileButton(_ sender: Any) {
        SFLog.i("")
        let vc = OTAFileListVC.init(nibName: "OTAFileListVC", bundle: Bundle.main)
        vc.completion = {(fileUrl) in
            guard let url = fileUrl else {
                return
            }
            self.ctrlFileUrl = url
            self.ctrlFileLabel.text = url.lastPathComponent
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func clickAddImageFileButton(_ sender: Any) {
        SFLog.i("")
        let vc = OTAFileListVC.init(nibName: "OTAFileListVC", bundle: Bundle.main)
        vc.completion = {[weak self](fileUrl) in
            guard let url = fileUrl else {
                return
            }
            self?.imageFileInfoArray.append((url,nil))
            self?.fileTableView.reloadData()
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func clickStartButton(_ sender: Any) {
        SFLog.i("")
        self.startOTA(mode: .normal)
    }
    @IBAction func clickStartForceButton(_ sender: Any) {
        SFLog.i("")
        self.startOTA(mode: .force)
    }
    
    @IBAction func clickResumeButton(_ sender: Any) {
        SFLog.i("")
        self.startOTA(mode: .resume)
    }
    
    @IBAction func clickStopButton(_ sender: Any) {
        manager.stop()
    }
    
    private func startOTA(mode:OTANorTriggerMode) {
        SFLog.i("")
        if manager.isBusy {
            SVProgressHUD.showInfo(withStatus: "Manager正忙")
            return
        }
        guard let identifier = self.targetDevIdentifier else {
            SVProgressHUD.showInfo(withStatus: "未选择目标外设!")
            return
        }
        guard let ctrlUrl = self.ctrlFileUrl else {
            SVProgressHUD.showInfo(withStatus: "未选择ctrl文件!")
            return
        }
        if imageFileInfoArray.count == 0 {
            SVProgressHUD.showInfo(withStatus: "未选择Image文件!")
            return
        }
        speedView.clear()
        var infosAry = Array<SFNorImageFileInfo>.init()
        for imgInfo in self.imageFileInfoArray {
            // 所选文件均是HCPU，可暂不做ImageID校验
            guard let imageID = imgInfo.1 else {
                SVProgressHUD.showInfo(withStatus: "未指定Image文件类型!")
                return
            }
            let info = SFNorImageFileInfo.init(path: imgInfo.0, imageID: imageID)
            infosAry.append(info)
        }
        if self.version == .v2 {
            let resume = mode == .resume
            self.showTextInputOTA(title: "响应频率", message: "设备的回复频率, 数值越大理论上速度越快，但过大可能引起大量重发，导致整体速度下降",text: "20") { text in
                guard let freq = UInt8.init(text) else {
                    SVProgressHUD.showInfo(withStatus: "响应频率参数异常, 输入1~255范围内的正整数")
                    return
                }
                if freq == 0 {
                    SVProgressHUD.showInfo(withStatus: "响应频率参数异常: 不能为0")
                    return
                }
                self.addNewLog(content: "准备开始NorV2 OTA...")
                self.manager.startOTANorV2(targetDeviceIdentifier: identifier, controlImageFilePath: ctrlUrl, imageFileInfos: infosAry, tryResume: resume, responseFrequency: freq)
            }
        }else if self.version == .v1 {
            var m:NorV1TriggerMode = .normal
            switch mode {
            case .normal:
                m = .normal
            case .force:
                m = .force
            case .resume:
                m = .resume
            }
            self.addNewLog(content: "准备开始NorV1 OTA...")
            self.manager.startOTANorV1(targetDeviceIdentifier: identifier, ctrlFilePath: ctrlUrl, imageFileInfos: infosAry, triggerMode: m)
        }
    }
    
    func otaManager(manager: SFOTAManager, updateBleState state: BleCoreManagerState) {
        SFLog.i("OTAManager蓝牙状态更新:\(state)")
        self.addNewLog(content: "蓝牙状态更新:\(state)")
    }
    func otaManager(manager: SFOTAManager, stage: SFOTAProgressStage, totalBytes: Int, completedBytes: Int) {
        let progress = CGFloat(completedBytes) / CGFloat(totalBytes)
        if progressBar.progress == 0 && progress > 0 {
            self.addNewLog(content: "开始OTA升级...")
        }
        progressBar.progress = progress
        self.speedView.viewSpeedByCompleteBytes(Int64(completedBytes))
        self.speedLabel.text = self.speedView.getSpeedText(currentBytes: Int64(completedBytes), totalBytes: Int64(totalBytes))
    }
    func otaManager(manager: SFOTAManager, complete error: SFOTAError?) {
        var log = ""
        if let err = error {
            log = "Nor\(self.version.rawValue)失败:\(err.errorDes)"
            SFLog.e(log)
            SFBugly.reportError(errorCode: .OTANorSendFail, errorMsg: log)
        }else{
            log = "Nor\(self.version.rawValue)成功!"
        }
        SFLog.i(log)
        self.addNewLog(content: log)
    }
    
    //SFOTALogManagerDelegate
    func otaLogManager(manager: SifliOTAManagerSDK.SFOTALogManager, onLog log: SFOTALogModel!, logLevel level: SifliOTAManagerSDK.OTALogLevel) {
        SFLog.msg(log.message,level: .info)
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView === self.logTableView {
            return Int(processContents.count)//Int(results?.count ?? 0)
        }else if tableView === self.fileTableView {
            return imageFileInfoArray.count
        }else{
            return 0
        }
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if tableView === self.logTableView {
            let text = processContents[indexPath.row]
            let height = ConsoleCell.CellHeight(cellWidth: tableView.frame.size.width, message: text)
            return height
        }else{
            return 40
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView === self.logTableView {
            var cell = tableView.dequeueReusableCell(withIdentifier: ConsoleCellKey) as? ConsoleCell
            if cell == nil {
                cell = ConsoleCell.init(reuseIdentifier: ConsoleCellKey)
            }
            cell?.message = processContents[indexPath.row]
            return cell!
        }else if tableView === self.fileTableView{
            var cell = tableView.dequeueReusableCell(withIdentifier: NorImageFileInfoCellKey) as? NorImageFileInfoCell
            if cell == nil {
                cell = NorImageFileInfoCell.init(reuseIdentifier: NorImageFileInfoCellKey)
                cell?.delegate = self
            }
            cell?.infos = imageFileInfoArray[indexPath.row]
            return cell!
        }else{
            fatalError("未知的TableView")
        }
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        if tableView === fileTableView {
            return true
        }
        return false
    }
    func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath) -> [UITableViewRowAction]? {
        if tableView === fileTableView {
            let action = UITableViewRowAction.init(style: .destructive, title: "删除") {[weak self] action, indexPath in
                self?.imageFileInfoArray.remove(at: indexPath.row)
                self?.fileTableView.reloadData()
            }
            return [action]
        }
        return nil
    }
    
    func norImageFileInfoCell(cell: NorImageFileInfoCell, selected imageID: NorImageID) {
        let indexPath = fileTableView.indexPath(for: cell)!
        imageFileInfoArray[indexPath.row].1 = imageID
    }
    
    private func addNewLog(content:String) {
        let log = createLogContent(content: content)
        self.processContents.append(log)
        self.logTableView.reloadData()
        self.scrollToLatestLog()
    }
    
    private func scrollToLatestLog(){
        if self.processContents.count > 0{
            let indexP = IndexPath.init(row: self.processContents.count-1, section: 0)
            self.logTableView.scrollToRow(at: indexP, at: .bottom, animated: false)
        }
    }
    
    private func createLogContent(content:String) -> String{
        let timeContent = timeFormatter.string(from: Date.init()) + "ms"
        return "[\(timeContent)] \(content)"
    }
}
