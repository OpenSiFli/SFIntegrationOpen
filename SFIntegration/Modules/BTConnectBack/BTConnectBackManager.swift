//
//  BTConnectBackManager.swift
//  SFIntegration
//
//  Created by Sean on 2024/3/8.
//

import UIKit
import CoreBluetooth
 protocol BTConnectBackManagerDelegate:NSObjectProtocol {
    /// 蓝牙状态改变
    func connectBackManager(manager:BTConnectBackManager,didUpdateState state:CBManagerState)
    func connectBackManager(manager:BTConnectBackManager,didFoundDevice:String, successCount:Int,totalCount:Int)

}

class BTConnectBackManager: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    let DeviceServiceUUID = "00000000-0000-0000-6473-5F696C666973"
    private let centralManager = CBCentralManager()
    private var targetUUID:String?
    public var delegate:BTConnectBackManagerDelegate?
    private var timer:Timer?
    var countDown = 5.0
    var successCount:Int = 0
    var totalCount:Int = 0;
   
    
    public override init() {
        super.init()
        centralManager.delegate = self
    }
    
    public func startTestUUID(UUID:String){
        self.targetUUID = UUID;
        self.totalCount = 0;
        self.successCount = 0;
    }
    
    
    
    private func onSuccess(){
        self.totalCount += 1
        self.successCount += 1
        self.delegate?.connectBackManager(manager: self, didFoundDevice:self.targetUUID ?? "", successCount: self.successCount, totalCount: self.totalCount)
    }
    
    private func onFail(){
        self.totalCount += 1
        self.delegate?.connectBackManager(manager: self, didFoundDevice:self.targetUUID ?? "", successCount: self.successCount, totalCount: self.totalCount)
    }
    
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        self.delegate?.connectBackManager(manager: self, didUpdateState: central.state)
        if(central.state == CBManagerState.poweredOn){
            if(self.targetUUID != nil){
                startTimer()
            }
           
        }else if(central.state == CBManagerState.poweredOff){
            stopTimer()
        }
    }

    
    func startTimer() {
        countDown = 5.0
        timer?.invalidate()
        timer = Timer.init(timeInterval: 1, target: self, selector: #selector(onTimer(timer:)), userInfo: nil, repeats: true)
        RunLoop.main.add(timer!, forMode: .default)
    }
    @objc private func onTimer(timer:Timer) {
        countDown -= 1
        SFLog.i("timer=\(countDown)")
        let connected = self.isTargetConnected()
        if(connected){
            stopTimer()
            onSuccess()
        }
        if(countDown <= 0){
            stopTimer()
            onFail()
        }
    }
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func retrievePairedPeripherals() ->  [CBPeripheral]{
        if(self.targetUUID == nil){
            return Array.init();
        }
//        // 使用 CBUUID 的 init(string:) 构造器，将字符串转换为 CBUUID 对象
//        let targetCBUUID = UUID.init(uuidString: self.targetUUID!)
//        // 将 CBUUID 对象放入一个数组中，作为 pairedUUIDs 的值
//        let pairedUUIDs = [targetCBUUID!]
//        // 使用 retrievePeripherals(withIdentifiers:) 方法获取已经配对的设备
//        let pairedDevs = self.centralManager.retrievePeripherals(withIdentifiers: pairedUUIDs)
        let pairedDevs = self.centralManager.retrieveConnectedPeripherals(withServices: [CBUUID(string: "00000000-0000-0000-6473-5F696C666973")])
        SFLog.i("获取到如下已连接设备:\(pairedDevs.count)")
      
       
        return pairedDevs
    }
    
    private func isTargetConnected() -> Bool{
        let pers = self.retrievePairedPeripherals()
        for dev in pers {
            if(dev.identifier.uuidString.uppercased() == self.targetUUID?.uppercased()){
                return true;
            }
        }
       
        return false;
    }
}
