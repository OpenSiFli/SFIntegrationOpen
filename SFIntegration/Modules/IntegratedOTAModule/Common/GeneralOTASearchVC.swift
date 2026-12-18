import UIKit
import CoreBluetooth
import SifliOCore

//fileprivate extension CBPeripheral{
//    private struct AssociationKeys {
//        static var RSSIKey:String = "RSSIKey"
//    }
//    public func getRssi() -> NSNumber?{
//        return objc_getAssociatedObject(self, &AssociationKeys.RSSIKey) as? NSNumber
//    }
//    
//    func setRssi(rssi:NSNumber?){
//        objc_setAssociatedObject(self, &AssociationKeys.RSSIKey, rssi, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC)
//    }
//}

class GeneralOTASearchVC: BaseSearchVC,UITableViewDataSource,UITableViewDelegate,CBCentralManagerDelegate  {

    var completion:((_ identifier:String)->Void)?
    
    private let CellKey = "DeviceListCellKey"
    
    private let bleCentral = CBCentralManager.init()
    private var deviceArray = Array<CBPeripheral>.init()


    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UINib.init(nibName: "DeviceListCell", bundle: Bundle.main), forCellReuseIdentifier:CellKey)
        bleCentral.delegate = self

    
    }
    
    override func clickRestart() {
        self.bleCentral.stopScan()
        let connectedDevs = self.bleCentral.retrieveConnectedPeripherals(withServices: [CBUUID(string: "00000000-0000-0000-6473-5F696C666973")])
        self.deviceArray.removeAll()
        self.deviceArray.append(contentsOf: connectedDevs)
        self.tableView.reloadData()
        
        self.bleCentral.scanForPeripherals(withServices: nil)
    }
    
    override func clickBack() {
        self.navigationController?.popViewController(animated: true)
    }
    
    override func clickSort() {
        self.deviceArray.sort { pre, last in
            let preValue = abs(pre.getRssi()?.int32Value ?? 0)
            let lastValue = abs(last.getRssi()?.int32Value ?? 0)
            return preValue < lastValue
        }
        self.tableView.reloadData()
    }
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return deviceArray.count
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CellKey) as? DeviceListCell
        let device = deviceArray[indexPath.row]
        cell?.set(name: device.name, identifierString: device.identifier.uuidString, rssi: device.getRssi(),mac: device.getMac() as String?)
        return cell!
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedPeripheral = deviceArray[indexPath.row]
        let devId = selectedPeripheral.identifier.uuidString
        let pastboard = UIPasteboard.general
        pastboard.string = devId
//        SVProgressHUD.showInfo(withStatus: "已复制设备identifier")
        let ok = UIAlertAction.init(title: "确定", style: .default) { action in
            self.completion?(selectedPeripheral.identifier.uuidString)
            self.navigationController?.popViewController(animated: true)
        }
        let cancel = UIAlertAction.init(title: "取消", style: .cancel, handler: nil)
        let name = selectedPeripheral.name ?? ""
        let message = "选择名为'\(name)'的设备进行升级?"
        let controller = UIAlertController.init(title: "提示", message: message, preferredStyle: .alert)
        controller.addAction(ok)
        controller.addAction(cancel)
        self.present(controller, animated: true, completion: nil)
    }
    
    
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        NSLog("蓝牙状态改变:\(central.state)")
    }
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        if deviceArray.contains(peripheral) == false {
            peripheral.setRssi(rssi: RSSI)
            deviceArray.append(peripheral)
            
            // 打印所有广播数据
              print("=======================================")
              print("发现设备: \(peripheral.name ?? "未知设备")")
              print("UUID: \(peripheral.identifier.uuidString)")
              print("RSSI: \(RSSI)")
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

}
