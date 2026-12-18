import UIKit
import SFWatchfaceSDK
import CoreBluetooth
import SFSSZipArchivePlugin

class DialPlateMainVCV2: UIViewController,SFWatchfacePushFileManagerDelegate,UITableViewDataSource,UITableViewDelegate,LMJDropdownMenuDataSource,LMJDropdownMenuDelegate,SFOLogManagerDelegate {
 
    
  
    private let ConsoleCellKey = "ConsoleCellKey"

    
    @IBOutlet weak var contentView: UIView!
    
    @IBOutlet weak var compressedFileLabel: UILabel!
    
    @IBOutlet weak var typeMenuView: UIView!
    let typeMenu = LMJDropdownMenu.init()
    @IBOutlet weak var contentFilesTextView: UITextView!
    @IBOutlet weak var devTextView: UITextView!
    
    
    
    private let progressBar = QProgressBar.init()
    
    @IBOutlet weak var logContentView: UIView!
    private let logTableView = UITableView.init()
    
    
    private let options:[(Int,String)] = [(0,"0-表盘"),
                                          (1,"1-多语言"),
                                          (2,"2-背景图"),
                                          (3,"3-自定义"),
                                          (4,"4-音乐"),
                                          (5,"5-JS"),
                                          (8,"8-4G模块"),
                                          (9,"9-SFWF")]
    public var devIdentifier:String?
    private var zipUrl:URL?
    private var dialType:(Int, String)?
    
    private var processContents = Array<String>.init()
    private var timeFormatter = DateFormatter.init()
    
    @IBOutlet weak var speedLabel: UILabel!
    
    private let manager = SFWatchfacePushFileManager.shared()
    private let speedView = SpeedView.init()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        SFLog.i("")
        timeFormatter.dateFormat = "HH:mm:ss SSS"
        
        manager.delegate = self
        SFZipHelper.shared().zipDelegate = SFSSZipArchiver.shared()
        //关闭SFDialPlateSDK的日志输出，让它委托给这里处理，并且转发到bugly.
        SFOLogManager.shared().logEnable = false
        SFOLogManager.shared().delegate = self;
        
        typeMenu.dataSource = self
        typeMenu.delegate = self
        typeMenu.layer.borderColor  = UIColor.white.cgColor;
        typeMenu.layer.borderWidth  = 1;
        typeMenu.layer.cornerRadius = 3;
        typeMenu.title = "选择文件类型";
        typeMenu.titleFont = UIFont.systemFont(ofSize: 10)
        typeMenu.optionFont = UIFont.systemFont(ofSize: 10)
        typeMenu.titleColor = .white
        typeMenu.titleBgColor = .systemBlue
        typeMenu.titleAlignment  = .left;
        
        typeMenu.optionTextColor = .white
        typeMenu.optionBgColor = .systemBlue
        typeMenu.optionTextAlignment  = .center;
        typeMenuView.addSubview(typeMenu)
        
        logTableView.separatorStyle = .none
        logTableView.dataSource = self
        logTableView.delegate = self
        logTableView.backgroundColor = UIColor.black
        self.logContentView.addSubview(logTableView)
        
        self.contentView.addSubview(progressBar)
        self.devTextView.text = self.devIdentifier;
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        SFLog.i("")
        progressBar.frame = CGRect.init(x: 0, y: 0, width: 260, height: 10)
        progressBar.center = CGPoint.init(
            x: self.contentView.frame.width/2,
            y: (self.devTextView.frame.maxY+self.logContentView.frame.minY)/2.0
        )
        
        logTableView.frame = logContentView.bounds
        typeMenu.frame = typeMenuView.bounds
    }
    @IBAction func clickBackButton(_ sender: Any) {
        SFLog.i("")
        showAlert(title: "⚠️警告⚠️", message: "退出该页面会导致蓝牙断开，确定退出?") {[weak self] in
            self?.manager.stop()
            self?.navigationController?.popViewController(animated: true)
        }
        
    }
    @IBAction func clickChooseDevButton(_ sender: Any) {
        SFLog.i("")
        let searchVC = DialPlateSearchVC.init()
        searchVC.completion = {[weak self] name,identifier in
            guard let s = self else{
                return
            }
            s.devIdentifier = identifier
            s.devTextView.text = "devName:\(name ?? "")\ndevIdentifier:\(identifier)"
        }
        self.navigationController?.pushViewController(searchVC, animated: true)
        
    }
    @IBAction func clickChooseFileButton(_ sender: Any) {
        SFLog.i("")
        let fileVC = DialPlateFilesVC.init(nibName: "DialPlateFilesVC", bundle: Bundle.main)
        fileVC.completion = {[weak self] fileURL in
            guard let s = self else{
                return
            }
            s.compressedFileLabel.text = nil
            s.contentFilesTextView.text = nil
            
            guard let url = fileURL else{
                return
            }
            s.zipUrl = url
            s.compressedFileLabel.text = url.lastPathComponent
        }
        self.navigationController?.pushViewController(fileVC, animated: true)
    }
    
    @IBAction func clickStartButton(_ sender: Any) {
        SFLog.i("")
        guard let url = zipUrl else{
            SVProgressHUD.showError(withStatus: "请选择表盘文件")
            return
        }
        guard let type = dialType else{
            SVProgressHUD.showError(withStatus: "请选择表盘类型")
            return
        }
        guard let identifier = self.devIdentifier else{
            SVProgressHUD.showError(withStatus: "请选择目标设备")
            return
        }
        
        if manager.isBusy() {
            SVProgressHUD.showInfo(withStatus: "Manager正忙")
            return
        }
        self.speedView.clear()
        self.processContents.append(self.createLogContent(content: "准备推送表盘"))
        self.logTableView.reloadData()
//        manager.pushDialPlate(devIdentifier: identifier, type: UInt16(type.0), zipPath: url.path,withByteAlign: true)
        manager.pushWatchfaceFile(withIdentifier: identifier, type: type.0, zipPath: url.path, maxFileSliceLength: 1024, withByteAlign: true)
                
    }
    
    @IBAction func clickStartButtonHigh(_ sender: Any) {
        SFLog.i("")
        guard let url = zipUrl else{
            SVProgressHUD.showError(withStatus: "请选择表盘文件")
            return
        }
        guard let type = dialType else{
            SVProgressHUD.showError(withStatus: "请选择表盘类型")
            return
        }
        guard let identifier = self.devIdentifier else{
            SVProgressHUD.showError(withStatus: "请选择目标设备")
            return
        }
        
        if manager.isBusy() {
            SVProgressHUD.showInfo(withStatus: "Manager正忙")
            return
        }
        self.speedView.clear()
        self.processContents.append(self.createLogContent(content: "准备推送表盘"))
        self.logTableView.reloadData()
//        manager.pushDialPlate(devIdentifier: identifier, type: UInt16(type.0), zipPath: url, maxFileSliceLength: 10240,withByteAlign: true)
        manager.pushWatchfaceFile(withIdentifier: identifier, type: type.0, zipPath: url.path, maxFileSliceLength: 10240, withByteAlign: true)
    }
    
    @IBAction func clickStopButton(_ sender: Any) {
        SFLog.i("")
        manager.stop()
    }
    
//    @IBAction func clickPauseForTest(_ sender: Any) {
//        SFLog.i("")
//        let pauseSelector = Selector("pauseForTest")
//        manager.perform(pauseSelector)
//    }
   
    
    func pushFileManager(_ manager: SFWatchfacePushFileManager, updateBleState state: SFBleCoreManagerState) {
        let log = "SFDialPlateManager蓝牙状态改变: \(state.rawValue)"
        SFLog.i(log)
        self.processContents.append(self.createLogContent(content: log))
        self.logTableView.reloadData()
    }
    
    func pushFileManager(_ manager: SFWatchfacePushFileManager, progress completedBytes: UInt, total totalBytes: UInt) {
        let progress:Float = Float(completedBytes) / Float(totalBytes);
        NSLog("表盘推送进度: \(progress)%")
        progressBar.progress = CGFloat(progress)
        self.speedView.viewSpeedByCompleteBytes(Int64(completedBytes))
        self.speedLabel.text = self.speedView.getSpeedText(currentBytes: Int64(completedBytes), totalBytes: Int64(totalBytes))
    }
    
    func pushFileManager(_ manager: SFWatchfacePushFileManager, success: Bool, errror error: SFWatchfaceError?) {
        if let err = error {
            let log = "❌推送失败:\(err)"
            SFLog.e(log)
            self.processContents.append(self.createLogContent(content: log))
            self.logTableView.reloadData()
            SFBugly.reportError(errorCode: .DiallateSendFail, errorMsg: log)
            return
        }
        SFLog.i("✅表盘推送成功")
        self.processContents.append(self.createLogContent(content: "✅表盘推送成功"))
        self.logTableView.reloadData()
    }
    
    func pushFileManager(_ manager: SFWatchfacePushFileManager, updateManagerState state: SFBleShellStatus) {
        let log = "updateManagerState:\(state)"
        self.processContents.append(self.createLogContent(content: log))
        self.logTableView.reloadData()
    }
    
    func logManager(_ manager: SFOLogManager, level: SFOLogLevel, log: String) {
        SFLog.msg(log, level: .info)
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return Int(processContents.count)
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let text = processContents[indexPath.row]
        let height = ConsoleCell.CellHeight(cellWidth: tableView.frame.size.width, message: text)
        return height
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        var cell = tableView.dequeueReusableCell(withIdentifier: ConsoleCellKey) as? ConsoleCell
        if cell == nil {
            cell = ConsoleCell.init(reuseIdentifier: ConsoleCellKey)
        }
        cell?.message = processContents[indexPath.row]
        return cell!
    }
    
    
    func numberOfOptions(in menu: LMJDropdownMenu) -> UInt {
        return UInt(options.count)
    }
    
    func dropdownMenu(_ menu: LMJDropdownMenu, heightForOptionAt index: UInt) -> CGFloat {
        return menu.frame.size.height
    }
    
    func dropdownMenu(_ menu: LMJDropdownMenu, titleForOptionAt index: UInt) -> String {
        return options[Int(index)].1
    }
    
    func dropdownMenu(_ menu: LMJDropdownMenu, didSelectOptionAt index: UInt, optionTitle title: String) {
        self.dialType = options[Int(index)]
    }
    
    @IBAction func onVideoBtnTouch(_ sender: Any) {
        let vc = PrivewVideoViewController.init()
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    private func createLogContent(content:String) -> String{
        let timeContent = timeFormatter.string(from: Date.init()) + "ms"
        return "[\(timeContent)] \(content)"
    }
}
