import UIKit
import SifliAPI

class BLECmdVC: UIViewController,UITableViewDataSource,UITableViewDelegate {

    @IBOutlet weak var contentView: UIView!
    @IBOutlet weak var reqTextView: UITextView!
    @IBOutlet weak var rspTextView: UITextView!
    @IBOutlet weak var devMsgTextView: UITextView!
    

    @IBOutlet weak var cmdTableView: UITableView!
    
    let bleShell = SABLEShell.share
    
    private let functionNames:[BLECmdName] = [
        .SetUnits,
        .SetUserInfo,
        .SetAlarms,
        .SetSedentary,
        .SetDrink,
        .SetGesture,
        .SetSystem,
        .SetDoNotDisturb,
        .SetHRWarning,
        .SetAutoHR,
        .SetGoal,
        .SetTime,
        .SetSleepPeriod,
        .SetTodyWeather,
        .SetWeekWeather,
        .SetTimeZone,
        
        .GetVersionProtocol,
        .GetBattery,
        .GetDevInfo,
        .GetProductInfo,
        .GetHistoryHR,
        .GetHistorySleep,
        .GetHistorySport,
        .GetHisotryStep,
        .GetCallRecord,
        .GetDailyHR,
        .GetDailySport,
        .GetDailyStep,
        .GetAlarms,
        
        .ControlFindDev
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        cmdTableView.backgroundColor = UIColor.white
        cmdTableView.delegate = self
        cmdTableView.dataSource = self

        NotificationCenter.default.addObserver(self, selector: #selector(receivedDevMessageNotification(notify:)), name: Notification.Name.init("DevMessage"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(recevieDisconnectNotification(notify:)), name: Notification.Name.init(BLEEvent.BleDisconnect.rawValue), object: nil)
        
    }

    @IBAction func clickBack(_ sender: Any) {
        
        let quitAction = UIAlertAction.init(title: "退出", style: .destructive) {[weak self] action in
            self?.bleShell.cancelConnection()
            self?.navigationController?.popViewController(animated: true)
        }
        let cancelAction = UIAlertAction.init(title: "取消", style: .cancel) { action in
            
        }
        let vc = UIAlertController.init(title: "⚠️警告⚠️", message: "退出该页面会导致当前连接断开，是否仍要退出？", preferredStyle: .alert)
        vc.addAction(quitAction)
        vc.addAction(cancelAction)
        self.present(vc, animated: true)
    }
    
    @IBAction func clickDisConn(_ sender: Any) {
        bleShell.cancelConnection()
    }
    

    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return functionNames.count
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        var cell = tableView.dequeueReusableCell(withIdentifier: "BLECmdCellID")
        if  cell == nil {
            cell = Bundle.main.loadNibNamed("BLECmdCell", owner: nil, options: nil)?.first as? BLECmdCell
        }
        
        var str = NSLocalizedString(functionNames[indexPath.row].rawValue, comment: "")
        let array : Array = functionNames[indexPath.row].rawValue.components(separatedBy: "\n")
        if array.count==2{
            str = NSLocalizedString(array[0], comment: "")+"\n"+array[1]
        }
        
        let cmdCell = cell as! BLECmdCell
        cmdCell.titleLabel.text = str //buttonTitles[indexPath.row]
        return cmdCell
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        tableView.deselectRow(at: indexPath, animated: false)
        
        reqTextView.text = nil
        rspTextView.text = nil
        
        let funcName = functionNames[indexPath.row]
        NSLog("点击功能:\(funcName.rawValue.replacingOccurrences(of: "\n", with: ""))")
        
        switch funcName {
        
        case .SetUnits:
            self.resumeSetUnit()
        case .SetUserInfo:
            self.resumeSetUserInfo()
        case .SetAlarms:
            self.resumeSetAlarms()
        case .SetSedentary:
            self.resumeSetSedentary()
        case .SetDrink:
            self.resumeSetDrink()
        case .SetGesture:
            self.resumeSetGesture()
        case .SetSystem:
            self.resumeSetSystem()
        case .SetDoNotDisturb:
            self.resumeSetDoNotDisturb()
        case .SetHRWarning:
            self.resumeSetHRWarning()
        case .SetAutoHR:
            self.resumeSetAutoHR()
        case .SetGoal:
            self.resumeSetGoal()
        case .SetTime:
            self.resumeSetTime()
        case .SetSleepPeriod:
            self.resumeSetSleepPeriod()
        case .SetTodyWeather:
            self.resumeSetTodayWeather()
        case .SetWeekWeather:
            self.resumeSetWeekWeather()
        case .SetTimeZone:
            self.resumeSetTimeZone()
            
        case .GetVersionProtocol:
            self.resumeGetProtocolVersion()
        case .GetBattery:
            self.resumeGetBattery()
        case .GetDevInfo:
            self.resumeGetDeviceInfo()
        case .GetProductInfo:
            self.resumeGetProductInfo()
        case .GetHistoryHR:
            self.resumeGetHistoryHR()
        case .GetHistorySleep:
            self.resumeGetHistorySleep()
        case .GetHistorySport:
            self.resumeGetHistorySport()
        case .GetHisotryStep:
            self.resumeGetHistoryStep()
        case .GetCallRecord:
            self.resumeGetCallRecords()
        case .GetDailyHR:
            self.resumeGetDailyHR()
        case .GetDailySport:
            self.resumeGetDailySport()
        case .GetDailyStep:
            self.resumeGetDailyStep()
        case .GetAlarms:
            self.resumeGetAlarms()
            
        case .ControlFindDev:
            self.resumeControlFindDev()
            
        default:break
        }
    }
    
    
    @objc private func receivedDevMessageNotification(notify:Notification?){
        guard let msg = notify?.object as? NSObject else{
            return
        }
        
        var txt = self.devMsgTextView.text ?? ""
        txt.append("\(msg.mj_JSONObject()!)")
        txt.append("\n\n\n")
        
        self.devMsgTextView.text = txt
        
        self.devMsgTextView.layoutManager.allowsNonContiguousLayout = false;
        self.devMsgTextView.scrollRangeToVisible(NSRange.init(location: txt.count , length: 1))
        
    }
    
    @objc private func recevieDisconnectNotification(notify:Notification?){
        self.navigationController?.popViewController(animated: true)
    }
    
    
    override var preferredStatusBarStyle: UIStatusBarStyle{
        
        if #available(iOS 13.0, *){
            // 为了在不含darkContent的xcode版本上运行
            if let style =  UIStatusBarStyle.init(rawValue: 3) {
                return style
            }else{
                return .default
            }
        }else{
            return .default
        }
    }
}
