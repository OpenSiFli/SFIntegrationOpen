import UIKit
import CoreBluetooth
import SifliAPI
import SifliOCore

class APISearchVC: BaseSearchVC ,UITableViewDataSource,UITableViewDelegate, SABLEShellSearchDelegate, SABLEShellDelegate {
    private let CellKey = "DeviceListCellKey"

    private let shell = SABLEShell.share
    private var deviceArray = Array<CBPeripheral>.init()

    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        tableView.register(UINib.init(nibName: "DeviceListCell", bundle: Bundle.main), forCellReuseIdentifier: CellKey)
        tableView.delegate = self
        tableView.dataSource = self
        
        shell.searchDelegate = self
        shell.delegate = self
    }
    
    override func clickSort() {
        self.deviceArray.sort { pre, last in
            let preValue = abs(pre.getRssi()?.int32Value ?? 0)
            let lastValue = abs(last.getRssi()?.int32Value ?? 0)
            return preValue < lastValue
        }
        self.tableView.reloadData()
    }
    
    override func clickRestart() {
        shell.stopScan()
        deviceArray.removeAll()
        let connectedPers = shell.retrievePairedPeripherals()
        deviceArray.append(contentsOf: connectedPers)
        tableView.reloadData()
        shell.startScan()
    }
    override func clickStop() {
        shell.stopScan()
    }
    override func clickBack() {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return deviceArray.count
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let peripheral = deviceArray[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: CellKey) as? DeviceListCell
        cell?.set(name: peripheral.name, identifierString: peripheral.identifier.uuidString, rssi: peripheral.getRssi(),mac: peripheral.getMac() as String?)
        return cell!
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        SVProgressHUD.show(withStatus: "正在连接...")
        shell.stopScan()
        let selectedPeripheral = deviceArray[indexPath.row]
        shell.connect(peripheral: selectedPeripheral)
    }

   //MARK: SABLEShellSearchDelegate
    func apiShell(shell: SABLEShell, didDiscover peripheral: CBPeripheral,RSSI rssi:NSNumber?,advertisementData: [String : Any]) {
        NSLog("didDiscover:name=\(String(describing: peripheral.name)),rssi=\(String(describing: rssi))");
        peripheral.setRssi(rssi: rssi)
        if deviceArray.contains(peripheral) == false {
            deviceArray.append(peripheral)
            
            // 打印所有广播数据
              print("=======================================")
              print("发现设备: \(peripheral.name ?? "未知设备")")
              print("UUID: \(peripheral.identifier.uuidString)")
              print("RSSI: \(rssi)")
              print("广告数据:")
              
              // 遍历打印所有广告数据
              for (key, value) in advertisementData {
                  print("  - \(key): \(value)")
                  
                  // 特别打印 manufacturer data（如果有的话）
                  if key == CBAdvertisementDataManufacturerDataKey, let data = value as? Data {
                      print("    十六进制: \(data.map { String(format: "%02hhx", $0) }.joined())")
//                      let testData = SFDataUtil.parseHexStr(toBytes: "0CFF4C0A1307003CAE018295D3");
                      let result = ManufacturerDataHelper.readMacWidthData(data);
                      if(result.success){
                          let macStr = ManufacturerDataHelper.macString(with: result.data as! Data);
                          print("    manual十六进制: \(result.data!.map { String(format: "%02hhx", $0) }.joined()),\(macStr)")
                         
                          if(macStr != nil){
                              peripheral.setMac(mac:NSString.init(string: macStr!));
                          }
                      }else{
                          SFLog.i("manual data not found:\(result.error)")
                      }
                      
                  }
              }
              print("=======================================")
        }
        tableView.reloadData()
    }
    
    //MARK: SABLEShellDelegate
    func apiShell(shell: SABLEShell, didUpdateState state: CBManagerState) {
        NSLog("Shell蓝牙状态改变:\(state.rawValue)")
    }
    
    func apiShell(shell: SABLEShell, failedToConnect peripheral: CBPeripheral, error: SAError) {
        SVProgressHUD.showError(withStatus: "连接失败")
        NSLog("Shell连接失败:\(error)")
    }
    
    func apiShell(shell: SABLEShell, didDisconnectPeripheral peripheral: CBPeripheral, error: SAError?) {
        SVProgressHUD.showError(withStatus: "断开连接")
        NSLog("Shell断开连接:\(error?.description ?? "空")")
        notifyDisconnect()
    }
    
    func apiShell(shell: SABLEShell, successToConnect peripheral: CBPeripheral, handShaked: Bool) {
        SVProgressHUD.showSuccess(withStatus: "连接成功")
        NSLog("Shell连接成功")
        let vc = BLECmdVC.init(nibName: "BLECmdVC", bundle: Bundle.main)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func apiShell(shell: SABLEShell, recievedActiveMsg msgModel: NSObject) {
        NSLog("Shell收到主动发来的消息:\(msgModel)")
        NotificationCenter.default.post(name: NSNotification.Name.init("DevMessage"), object: msgModel)
    }
    
    func notifyDisconnect(){
        NotificationCenter.default.post(name: NSNotification.Name.init(BLEEvent.BleDisconnect.rawValue), object: nil)
    }

}
