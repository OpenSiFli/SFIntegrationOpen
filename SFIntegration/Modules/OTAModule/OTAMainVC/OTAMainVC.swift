import UIKit
import QBleOTASDK

fileprivate let ConsoleCellKey = "ConsoleCellKey"
fileprivate let FileInfoCellKey = "FileInfoCellKey"

fileprivate let maxLogCount = 100

class OTAMainVC: UIViewController,QBleOTAManagerDFUInitDelegate,QBleOTAManagerDFUImageDelegate,QBleOTAManagerDFUResumeDelegate,UITableViewDelegate,UITableViewDataSource,FileInfoCellDelegate {
    

    @IBOutlet weak var topView: UIView!
    
    @IBOutlet weak var initFileLabel: UILabel!
    @IBOutlet weak var imageFileLabel: UILabel!
    @IBOutlet weak var menuView: UIView!
    
    @IBOutlet weak var selectImageButton: UIButton!
    
    let progressBar = QProgressBar.init()
    
    @IBOutlet weak var contentView: UIView!
    private let logTableView = UITableView.init()
    private let fileTableView = UITableView.init()
    
    let menuDataSource = [("HCPU",DFUImageID.HCPU),("LCPU",DFUImageID.LCPU)]
    
    var imageFileInfoArray = Array<(URL,DFUImageID?)>.init()
    

    var startImageInfos:(startImageID:DFUImageID?,completedCount:Int,numOfRsp:UInt8)?
    
    private var processContents = Array<String>.init()
    private var timeFormatter = DateFormatter.init()
    
    let manager = QBleOTAManager.share
    
    private var initFileUrl:URL?
    private var imageFileUrl:URL?

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        timeFormatter.dateFormat = "HH:mm:ss SSS"

        manager.dfuInitDelegate = self
        manager.dfuImageDelegate = self
        manager.dfuResumeDelegate = self
        
        topView.layer.borderWidth = 1.0
        topView.layer.borderColor = topView.backgroundColor?.cgColor
        
        logTableView.separatorStyle = .none
        logTableView.dataSource = self
        logTableView.delegate = self
        logTableView.backgroundColor = UIColor.black
        self.contentView.addSubview(logTableView)
        
        fileTableView.separatorStyle = .none
        fileTableView.dataSource = self
        fileTableView.delegate = self
        fileTableView.backgroundColor = .white
        self.topView.addSubview(fileTableView)
        
        self.view.addSubview(progressBar)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        fileTableView.frame = CGRect.init(x: selectImageButton.frame.maxX,
                                          y: selectImageButton.frame.origin.y,
                                          width: self.topView.frame.width-selectImageButton.frame.maxX,
                                          height: self.topView.frame.height - selectImageButton.frame.origin.y)
        logTableView.frame = contentView.bounds
        
        progressBar.frame = CGRect.init(x: 0, y: 0, width: 260, height: 10)
        progressBar.center = CGPoint.init(x: self.view.frame.width/2.0+30, y: (topView.frame.maxY+contentView.frame.origin.y)/2.0)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.view.endEditing(true)
    }
    
    @IBAction func clickBackButton(_ sender: Any) {
        showAlert(title: "⚠️警告⚠️", message: "退出该页面会导致蓝牙断开，确定退出?") {[weak self] in
            self?.manager.stop()
            self?.navigationController?.popViewController(animated: true)
        }
    }
    @IBAction func clickSelectInitButton(_ sender: Any) {
        let vc = DFUFileListVC.init(nibName: "DFUFileListVC", bundle: Bundle.main)
        vc.completion = {(fileUrl) in
            guard let url = fileUrl else {
                print("fileUrl为空")
                return
            }
            self.initFileUrl = url
            self.initFileLabel.text = url.lastPathComponent
        }
        
        self.navigationController?.pushViewController(vc, animated: true)
    }
    @IBAction func clickSelectImageButton(_ sender: Any) {
        let vc = DFUFileListVC.init(nibName: "DFUFileListVC", bundle: Bundle.main)
        vc.completion = {[weak self](fileUrl) in
            guard let url = fileUrl else {
                print("fileUrl为空")
                return
            }
            self?.imageFileUrl = url
            self?.imageFileLabel.text = url.lastPathComponent
            
            self?.imageFileInfoArray.append((url,nil))
            self?.fileTableView.reloadData()
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }

    @IBAction func clickStartNormalButton(_ sender: Any) {
        startInit(force: false)
        
    }
    
    @IBAction func clickStartForceButton(_ sender: Any) {
        startInit(force: true)
    }
    
    
    @IBAction func clickResumeButton(_ sender: Any) {
        
        if manager.isBusy {
            SVProgressHUD.showInfo(withStatus: "Manager正忙")
            return
        }
        
        progressBar.progress = 0.0
        
        guard let initUrl = self.initFileUrl else {
            SVProgressHUD.showError(withStatus: "没有选择init文件")
            return
        }
        guard let initFile = try? Data.init(contentsOf: initUrl) else {
            SVProgressHUD.showError(withStatus: "加载init文件失败")
            return
        }
        
        if processContents.count > maxLogCount {
            processContents.removeFirst(processContents.count - maxLogCount)
            logTableView.reloadData()
        }
        
        // 跳转蓝牙搜索页面，获取到设备的identifier后，返回
        let searchVC = OTASearchVC.init()
        searchVC.completion = {[weak self] (identifier) in
            let log = "开始发送Image文件..."
            self?.processContents.append(self!.createLogContent(content: log))
            self?.logTableView.reloadData()
            self?.scrollToLatestLog()
            self?.manager.startOTAOnlyDFUResume(targetDevIdentifierString: identifier, initFile: initFile)
        }
        self.navigationController?.pushViewController(searchVC, animated: true)
    }
    
    @IBAction func clickStartImageButton(_ sender: Any) {

        progressBar.progress = 0.0
        
        var logContent = "Image文件列表:"
        for info in imageFileInfoArray {
            let paire = "\(info.0):\(info.1.debugDescription)"
            logContent.append(paire)
        }
        print(logContent)
        if manager.isBusy {
            SVProgressHUD.showInfo(withStatus: "Manager正忙")
            return
        }
        
        var fileArray = Array<QDFUImageFile>.init()
        for info in imageFileInfoArray {
            guard let file = try? Data.init(contentsOf: info.0) else {
                SVProgressHUD.showError(withStatus: "加载image文件失败")
                return
            }
            guard let imageID = info.1 else {
                SVProgressHUD.showError(withStatus: "缺少imageID")
                return
            }
            if imageID == .OTA_MANAGER && imageFileInfoArray.count > 1{
                SVProgressHUD.showError(withStatus: "OTA MANAGER只能单独发送")
                return
            }
            
            let f = QDFUImageFile.init(imageID: imageID, file: file)
            fileArray.append(f)
        }
        
        if fileArray.count == 0 {
            SVProgressHUD.showError(withStatus: "请选择Image文件")
            return
        }
        
        if processContents.count > maxLogCount {
            processContents.removeFirst(processContents.count - maxLogCount)
            logTableView.reloadData()
        }
        

        let controller = UIAlertController.init(title: "Tips", message: "如果采用的DFUInit方式，ImageID填写255（即DFUImageID.NONE），sliceIndex填0即可；如果是DFUResume方式，则根据其返回的续传信息填写", preferredStyle: .alert)
        
        let cancelAction = UIAlertAction.init(title: "取消", style: .cancel) { action in
            
        }
        let okAction = UIAlertAction.init(title: "确定", style: .default) {[weak controller] action in
            guard let c = controller else{
                return
            }
            let idTextField = c.textFields![0]
            let completedField = c.textFields![1]
            let freField = c.textFields![2]
            let intervalField = c.textFields![3]
            
            // imageID信息
            guard let idText = idTextField.text else{
                SVProgressHUD.showError(withStatus: "ImageID输入不能为空")
                return
            }
            guard let imageIDValue = UInt8.init(idText)else{
                SVProgressHUD.showError(withStatus: "ImageID存在非法字符")
                return
            }
            guard let imageID = DFUImageID.init(rawValue: imageIDValue)else{
                SVProgressHUD.showError(withStatus: "未知的ImageID值:\(imageIDValue)")
                return
            }
            
            // completeCount信息
            guard let completedText = completedField.text else{
                SVProgressHUD.showError(withStatus: "completeCount输入不能为空")
                return
            }
            guard let completedCount = Int.init(completedText)else{
                SVProgressHUD.showError(withStatus: "completeCount输入存在非法字符")
                return
            }
            
            // frequency信息
            guard let freText = freField.text else{
                SVProgressHUD.showError(withStatus: "响应频率不能为空")
                return
            }
            guard let frequency = UInt8.init(freText) else{
                SVProgressHUD.showError(withStatus: "响应频率输入存在非法字符")
                return
            }
            if frequency > 100{
                SVProgressHUD.showError(withStatus: "响应频率输入过大")
                return
            }
            
            // 发送间隔
            guard let intervalText = intervalField.text else{
                SVProgressHUD.showError(withStatus: "发送间隔不能为空")
                return
            }
            guard let interval = Double.init(intervalText) else{
                SVProgressHUD.showError(withStatus: "发送间隔格式有误")
                return
            }
            
            
            
            // 跳转蓝牙搜索页面，获取到设备的identifier后返回
            let searchVC = OTASearchVC.init()
            searchVC.completion = {[weak self] (identifier) in
                let log = "开始发送Image文件..."
                self?.processContents.append(self!.createLogContent(content: log))
                self?.logTableView.reloadData()
                self?.scrollToLatestLog()
                self?.manager.startOTAOnlyDFUImage(targetDevIdentifierString: identifier, imgFiles: fileArray, frequency: frequency,timeInterval: interval, continueImageID: imageID, completedCount: completedCount)
            }
            self.navigationController?.pushViewController(searchVC, animated: true)
            
        }
        
        guard let infos = startImageInfos else {
            SVProgressHUD.showInfo(withStatus: "请先执行Init或者Resume")
            return
        }
        var imgIdValue:UInt8?
        if let id = infos.startImageID {
            imgIdValue = id.rawValue
        }else{
            // 执行的是init指令，不进行续传相关操作
            imgIdValue = DFUImageID.NONE.rawValue
        }
        
        controller.addTextField { field in
            field.text = "\(imgIdValue!)"
            field.keyboardType = .numberPad
            field.placeholder = "填写续传的ImageID"
        }
        controller.addTextField { field in
            field.text = "\(infos.completedCount)"
            field.keyboardType = .numberPad
            field.placeholder = "填写续传的sliceIndex"
        }
        controller.addTextField { field in
            field.text = "\(infos.numOfRsp)"
            field.keyboardType = .numberPad
            field.placeholder = "填写'响应频率'，范围0~20"
        }
        controller.addTextField { field in
            field.text = "0.02"
            field.keyboardType = .numberPad
            field.placeholder = "响应频率为0时的发送间隔，单位‘秒’。"
        }
        
        controller.addAction(cancelAction)
        controller.addAction(okAction)
        
        self.present(controller, animated: true, completion: nil)
        
    }
    
    private func startInit(force:Bool){
        if manager.isBusy {
            SVProgressHUD.showInfo(withStatus: "Manager正忙")
            return
        }
        
        startImageInfos = nil
        
        progressBar.progress = 0.0
        
        guard let initUrl = self.initFileUrl else {
            SVProgressHUD.showError(withStatus: "没有选择init文件")
            return
        }
        guard let initFile = try? Data.init(contentsOf: initUrl) else {
            SVProgressHUD.showError(withStatus: "加载init文件失败")
            return
        }
        
        if processContents.count > maxLogCount {
            processContents.removeFirst(processContents.count - maxLogCount)
            logTableView.reloadData()
        }
        
        // 跳转蓝牙搜索页面，获取到设备的identifier后返回
        let searchVC = OTASearchVC.init()
        searchVC.completion = { (identifier) in
            print("选择了设备:\(identifier)")
            self.manager.startOTAOnlyDFUInit(targetDevIdentifierString: identifier, initFile: initFile, force: force)
        }
        self.navigationController?.pushViewController(searchVC, animated: true)
    }
    
    
    func bleOTAManager(manager: QBleOTAManager, DFUInit step: DFUInitStep, des: String) {
        let log = "DFUInit进度:\(des)"
        processContents.append(createLogContent(content: log))
        logTableView.reloadData()
        scrollToLatestLog()
    }
    func bleOTAManager(manager: QBleOTAManager, DFUInitComplete error: OTAError?) {
        var log = ""
        if let err = error {
            log = "DFUInit失败:\(err)"
            startImageInfos = nil
        }else{
            log = "DFUInit成功"
            startImageInfos = (nil,0,20)
        }
        processContents.append(createLogContent(content: log))
        logTableView.reloadData()
        scrollToLatestLog()
    }
    
    func bleOTAManager(manager: QBleOTAManager, DFUResume step: DFUResumeStep, des: String) {
        let log = "DFUResume进度:\(des)"
        processContents.append(createLogContent(content: log))
        logTableView.reloadData()
        scrollToLatestLog()
    }
    func bleOTAManager(manager: QBleOTAManager, DFUResumeComplete result: QResumeResult?, error: OTAError?) {
        var log = ""
        if let err = error {
            log = "DFUResume失败:\(err)"
            startImageInfos = nil
        }else{
            log = "DFUResume成功:\(result!)"
            startImageInfos = (result!.continueInfos?.imageID,result!.continueInfos?.completedCount ?? 0, (UInt8)(result!.continueInfos?.numOfRsp ?? 20))
        }
        processContents.append(createLogContent(content: log))
        logTableView.reloadData()
        scrollToLatestLog()
    }

    
    func bleOTAManager(manager: QBleOTAManager, DFUImageWillStart withImageID: DFUImageID) {
        let logContent = "即将开始发送Image文件，imageID = \(withImageID.rawValue)"
        NSLog(logContent)
        processContents.append(logContent)
        logTableView.reloadData()
        scrollToLatestLog()
    }
    func bleOTAManager(manager: QBleOTAManager, DFUImage progress: Int) {
        if progress == 100 {
            processContents.append(createLogContent(content: "image文件发送结束，等待设备重启"))
            logTableView.reloadData()
            scrollToLatestLog()
        }
        progressBar.progress = CGFloat(progress) / 100;
    }
    func bleOTAManager(manager: QBleOTAManager, DFUImageExtraStatus statusDes: String) {
        processContents.append(createLogContent(content: statusDes))
        logTableView.reloadData()
        scrollToLatestLog()
    }
    func bleOTAManager(manager: QBleOTAManager, DFUImageComplete error: OTAError?) {
        startImageInfos = nil
        var log = ""
        if let err = error {
            log = "DFUImage失败:\(err)"
            if let obj = err.object as? QOTAErrObjectImageSend{
                log.append(",at imageID=\(obj.failureImageID.rawValue),sliceIndex = \(obj.failureAtSliceIndex)")
            }
        }else{
            log = "DFUImage成功!"
        }
        NSLog(log)
        processContents.append(createLogContent(content: log))
        logTableView.reloadData()
        scrollToLatestLog()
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
            var cell = tableView.dequeueReusableCell(withIdentifier: FileInfoCellKey) as? FileInfoCell
            if cell == nil {
                cell = FileInfoCell.init(reuseIdentifier: FileInfoCellKey)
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
    
    func fileInfoCell(cell: FileInfoCell, selected imageID: DFUImageID) {
        let indexPath = fileTableView.indexPath(for: cell)!
        imageFileInfoArray[indexPath.row].1 = imageID
    }
    

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        self.view.endEditing(true)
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
