import UIKit
import CoreBluetooth

//fileprivate extension CBPeripheral {
//    private struct AssociationKeys {
//        static var RSSIKey:String = "RSSIKey"
//    }
//    func getRssi() -> NSNumber?{
//        return objc_getAssociatedObject(self, &AssociationKeys.RSSIKey) as? NSNumber
//    }
//
//    func setRssi(rssi:NSNumber?){
//        objc_setAssociatedObject(self, &AssociationKeys.RSSIKey, rssi, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN_NONATOMIC)
//    }
//}


class OTASearchVC: BaseSearchVC,UITableViewDataSource,UITableViewDelegate,CBCentralManagerDelegate {
    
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
    
    override func clickRestart() {
        bleCentral.stopScan()
        deviceArray.removeAll()
        let uuid_0 = CBUUID.init(string: "00000000-0000-0000-6473-5F696C666973")
        let connectedPers = bleCentral.retrieveConnectedPeripherals(withServices: [uuid_0])
        deviceArray.append(contentsOf: connectedPers)
        tableView.reloadData()
        bleCentral.scanForPeripherals(withServices: nil, options: nil)
    }
    override func clickStop() {
        bleCentral.stopScan()
    }
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return deviceArray.count
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CellKey) as? DeviceListCell
        cell?.set(name: deviceArray[indexPath.row].name, identifierString: deviceArray[indexPath.row].identifier.uuidString)
        return cell!
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedPeripheral = deviceArray[indexPath.row]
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
        peripheral.setRssi(rssi: RSSI)
        if deviceArray.contains(peripheral) == false {
            deviceArray.append(peripheral)
        }
        tableView.reloadData()
    }
    
    


    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
