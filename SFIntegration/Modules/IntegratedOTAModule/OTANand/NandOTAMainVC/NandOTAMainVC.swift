import UIKit
import SifliOTAManagerSDK
import CoreBluetooth

fileprivate let ConsoleCellKey = "ConsoleCellKey"
fileprivate let NandImageFileInfoCellKey = "NandImageFileInfoCellKey"

fileprivate let maxLogCount = 100

enum OTAStatus{
    case none
    case starting
    case nandRes
    case nandHCPU
    case nor
}

class NandOTAMainVC: UIViewController,SFOTAManagerDelegate,UITableViewDelegate,UITableViewDataSource,NandImageFileInfoCellDelegate,SFOTALogManagerDelegate {
    
    @IBOutlet weak var targetDevLabel: UILabel!
    
    @IBOutlet weak var resZipTextView: UITextView!
    
    @IBOutlet weak var ctrlFileTextView: UITextView!
    
    let progressStageLabel = UILabel.init()
    let progressBar = QProgressBar.init()
    
    @IBOutlet weak var contentView: UIView!
    private let logTableView = UITableView.init()
    
    @IBOutlet weak var fileTableView: UITableView!
    
    @IBOutlet weak var speedLabel: UILabel!
    
    private var processContents = Array<String>.init()
    private var timeFormatter = DateFormatter.init()
    
    let manager = SFOTAManager.share
    
    public var targetDevIdentifier:String?
    private var resourceFileZipUrl:URL?
    private var ctrlFileUrl:URL?
    private var imageFileInfoArray = Array<(URL,NandImageID?)>.init()
    
    private var otaStatus:OTAStatus = .none
    private let speedView = SpeedView.init()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        SFLog.i("viewDidLoad")
        timeFormatter.dateFormat = "HH:mm:ss SSS"
        
        manager.delegate = self
        //关闭OTASDK的日志输出，让它委托给这里处理，并且转发到bugly.
        SFOTALogManager.share.logEnable = false
        SFOTALogManager.share.delegate = self
        
        logTableView.separatorStyle = .none
        logTableView.dataSource = self
        logTableView.delegate = self
        logTableView.backgroundColor = UIColor.init(red: 56.0/255.0, green: 56.0/255.0, blue: 56.0/255.0, alpha: 1)
        self.contentView.addSubview(logTableView)
        
        fileTableView.separatorStyle = .none
        fileTableView.dataSource = self
        fileTableView.delegate = self
        fileTableView.layer.borderColor = UIColor.init(red: 240.0/255.0, green: 240.0/255.0, blue: 240.0/255.0, alpha: 1.0).cgColor
        fileTableView.layer.borderWidth = 1.0
        
        self.progressStageLabel.text = "Stage"
        self.progressStageLabel.font = UIFont.systemFont(ofSize: 10.0)
        self.progressStageLabel.textAlignment = .right
        self.progressStageLabel.textColor = .black
        self.view.addSubview(progressStageLabel)
        
        self.view.addSubview(progressBar)
        self.targetDevLabel.text = self.targetDevIdentifier;
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        logTableView.frame = contentView.bounds
        
        progressBar.frame = CGRect.init(x: 0, y: 0, width: 260, height: 10)
        progressBar.center = CGPoint.init(x: self.view.frame.width/2.0+30, y: (fileTableView.frame.maxY+contentView.frame.origin.y)/2.0)
        
        let labelW:CGFloat = 100
        let labelH:CGFloat = 30
        progressStageLabel.frame = CGRect.init(x: progressBar.frame.minX-labelW, y: fileTableView.frame.maxY, width: labelW, height: labelH)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        SFLog.i("viewWillDisappear")
        self.view.endEditing(true)
    }

    @IBAction func clickBackButton(_ sender: Any) {
        SFLog.i("clickBackButton")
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
            SFLog.i("selected device:\(identifierString)")
        }
        self.navigationController?.pushViewController(searchVC, animated: true)
    }
    
    
    @IBAction func clickSelectResZipButton(_ sender: Any) {
        SFLog.i("")
        let vc = OTAFileListVC.init(nibName: "OTAFileListVC", bundle: Bundle.main)
        vc.completion = {(fileUrl) in
            guard let url = fileUrl else {
                return
            }
            self.resourceFileZipUrl = url
            self.resZipTextView.text = url.lastPathComponent
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func clickSelectCtrlFileButton(_ sender: Any) {
        SFLog.i("")
        let vc = OTAFileListVC.init(nibName: "OTAFileListVC", bundle: Bundle.main)
        vc.completion = {(fileUrl) in
            guard let url = fileUrl else {
                return
            }
            self.ctrlFileUrl = url
            self.ctrlFileTextView.text = url.lastPathComponent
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

    @IBAction func clickStartNormalButton(_ sender: Any) {
        SFLog.i("")
        startOTA(tryResume: false)
    }
    @IBAction func clickStartResumeButton(_ sender: Any) {
        SFLog.i("")
        startOTA(tryResume: true)
    }
    @IBAction func clickStopButton(_ sender: Any) {
        SFLog.i("")
        manager.stop()
    }
    
    private func startOTA(tryResume:Bool) {
        if manager.isBusy {
            SVProgressHUD.showInfo(withStatus: "Manager正忙")
            return
        }
        guard let identifier = self.targetDevIdentifier else {
            SVProgressHUD.showInfo(withStatus: "未选择目标外设!")
            return
        }
//        guard let resZipPath = self.resourceFileZipUrl else {
//            SVProgressHUD.showInfo(withStatus: "未选择资源文件!")
//            return
//        }
        
        speedView.clear()
        var infosAry = Array<SFNandImageFileInfo>.init()
        if let _ = self.ctrlFileUrl {
            
            // 选择了ctrl文件意味着一定需要Image文件
            if imageFileInfoArray.count == 0 {
                SVProgressHUD.showInfo(withStatus: "未选择Image文件!")
                return
            }
            
            for imgInfo in self.imageFileInfoArray {
                // 所选文件均是HCPU，可暂不做ImageID校验
                guard let imageID = imgInfo.1 else {
                    SVProgressHUD.showInfo(withStatus: "未指定Image文件类型!")
                    return
                }
                let info = SFNandImageFileInfo.init(path: imgInfo.0, imageID: imageID)
                infosAry.append(info)
            }
        }
        
        self.showTextInputOTA(title: "响应频率", message: "设备的回复频率, 数值越大理论上速度越快，但过大可能引起大量重发，导致整体速度下降",text: "4") {[weak self] text in
            guard let s = self else {
                return
            }
            guard let freq = UInt8.init(text) else {
                SVProgressHUD.showInfo(withStatus: "响应频率参数异常, 输入1~255范围内的正整数")
                return
            }
            if freq == 0 {
                SVProgressHUD.showInfo(withStatus: "响应频率参数异常: 不能为0")
                return
            }
            
            if let resZipPath = s.resourceFileZipUrl {
                
                s.otaStatus = .starting
                s.addNewLog(content: "准备开始Nand OTA...")
                s.manager.startOTANand(targetDeviceIdentifier: identifier, resourcePath: resZipPath, controlImageFilePath: s.ctrlFileUrl, imageFileInfos: infosAry, tryResume: tryResume, imageResponseFrequnecy: freq)
            }else{
                s.showAlert(title: "提示", message: "确定开启无资源文件的OTA升级？") {[weak self] in
                    guard let weakS = self else {
                        return
                    }
                    weakS.otaStatus = .starting
                    weakS.addNewLog(content: "准备开始Nand OTA...")
                    weakS.manager.startOTANand(targetDeviceIdentifier: identifier, resourcePath: self?.resourceFileZipUrl, controlImageFilePath: s.ctrlFileUrl, imageFileInfos: infosAry, tryResume: tryResume, imageResponseFrequnecy: freq)
                }
            }
            
        }
    }
    
    
    func otaManager(manager: SFOTAManager, updateBleState state: BleCoreManagerState) {
        SFLog.i("OTAManager蓝牙状态更新:\(state)")
        self.addNewLog(content: "蓝牙状态更新:\(state)")
    }
    func otaManager(manager: SFOTAManager, stage: SFOTAProgressStage, totalBytes: Int, completedBytes: Int) {
        var newStatus:OTAStatus = self.otaStatus
        var stageName = ""
        if stage == .nand_res {
            stageName = "NandResource"
            newStatus = .nandRes
        }else if stage == .nand_image {
            stageName = "NandImage"
            newStatus = .nandHCPU
        }else if stage == .nor {
            stageName = "Nor"
            newStatus = .nor
        }
        if self.otaStatus != newStatus {
            
            self.otaStatus = newStatus
            
            //状态有更新，UI中需要进行展示
            var log:String?
            switch newStatus {
            case .nandRes:
                log = "开始发送Nand Resource..."
            case .nandHCPU:
                log = "开始发送Nand HCPU..."
            case .nor:
                log = "开始发送Nor..."
            default: break
            }
            if let l = log {
                self.addNewLog(content: l)
                SFLog.i(l)
            }
        }
        self.progressStageLabel.text = stageName
        progressBar.progress = CGFloat(completedBytes) / CGFloat(totalBytes);
        self.speedView.viewSpeedByCompleteBytes(Int64(completedBytes))
        self.speedLabel.text = self.speedView.getSpeedText(currentBytes: Int64(completedBytes), totalBytes: Int64(totalBytes))
    }
    func otaManager(manager: SFOTAManager, complete error: SFOTAError?) {
        
        self.otaStatus = .none
        
        var log = ""
        if let err = error {
            log = "NandOTA失败:\(err.errorDes)"
            SFLog.e(log)
            SFBugly.reportError(errorCode: .OTANandSendFail, errorMsg: log)
        }else{
            log = "NandOTA成功!"
        }
        SFLog.i(log)
        self.addNewLog(content: log)
        
    }
    
    //SFOTALogManagerDelegate
    func otaLogManager(manager: SifliOTAManagerSDK.SFOTALogManager, onLog log:SFOTALogModel!, logLevel level:OTALogLevel) {
        SFLog.msg(log.message,level: .info)
    }
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView === self.logTableView {
            return Int(processContents.count)//Int(results?.count ?? 0)
        }else{
            return imageFileInfoArray.count
        }
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if tableView === self.logTableView {
            let text = processContents[indexPath.row]//results?[UInt(indexPath.row)].consoleDes()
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
            cell?.message = processContents[indexPath.row]//results?[UInt(indexPath.row)].consoleDes()
            return cell!
        }else{
            var cell = tableView.dequeueReusableCell(withIdentifier: NandImageFileInfoCellKey) as? NandImageFileInfoCell
            if cell == nil {
                cell = NandImageFileInfoCell.init(reuseIdentifier: NandImageFileInfoCellKey)
                cell?.delegate = self
            }
            cell?.infos = imageFileInfoArray[indexPath.row]
            return cell!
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
    
    func nandImageFileInfoCell(cell: NandImageFileInfoCell, selected imageID: NandImageID) {
        let indexPath = fileTableView.indexPath(for: cell)!
        imageFileInfoArray[indexPath.row].1 = imageID
    }
    

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        self.view.endEditing(true)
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
