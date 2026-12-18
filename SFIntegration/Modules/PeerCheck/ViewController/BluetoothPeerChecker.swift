//
//  BluetoothPeerChecker.swift
//  SFIntegration
//
//  Created by Sean on 2024/11/21.
//

import UIKit
import CoreBluetooth

class BluetoothPeerChecker: NSObject,CBCentralManagerDelegate,CBPeripheralDelegate {

    let DeviceServiceUUID = "00000000-0000-0070-7061-5F696C666973"
    let PeerCharacteristicUUID = "00000000-0000-0170-7061-5F696C666973";
    private let centralManager = CBCentralManager()
    private var deviceUUID:String?
    private(set) var tempPeripheral :CBPeripheral?
    public override init() {
        super.init()
        centralManager.delegate = self
    }
    func startScan(withServicesFilter:Bool,deviceUUID:String) {
        self.deviceUUID = deviceUUID
        centralManager.stopScan()
        //开启搜索
        let uuids = [CBUUID(string: DeviceServiceUUID)]
        
        if withServicesFilter {
            centralManager.scanForPeripherals(withServices: uuids, options: [CBCentralManagerScanOptionAllowDuplicatesKey:false])
        }else{
            centralManager.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey:false])
        }
        
    }
    
    func stopScan() {
        centralManager.stopScan()
    }
    
    func connectTo(peripheral:CBPeripheral){
        self.tempPeripheral = peripheral;
        centralManager.connect(peripheral, options: nil)
    }
    
    
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        QPrint("蓝牙状态改变:\(central.state.rawValue)")
       
    }
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        QPrint("搜索到蓝牙设备, identifier=\(peripheral.identifier.uuidString)")
        if(peripheral.identifier.uuidString.uppercased() == self.deviceUUID?.uppercased()){
            self.stopScan()
           
            self.connectTo(peripheral: peripheral)
        }
    }
    
    
    //MARK:-CBCentralManagerDelegate:连接失败
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        QPrint("didFailToConnect\(peripheral.identifier)")
    }
    
    //MARK:-CBCentralManagerDelegate:成功连接
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        
        if let `tempPer` = tempPeripheral, tempPer === peripheral {
            //开始搜索service
            tempPer.delegate = self
           
                QPrint("✅握手过程(1):成功建立BLE连接，开始搜索services")
                tempPer.discoverServices(nil)
         
            
        }else{
            //不是当前的设备,直接断开
            QPrint("尝试断开链接: 已连接设备(\(peripheral.identifier.uuidString)不是当前设备")
            central.cancelPeripheralConnection(peripheral)
        }
    }
    
    //MARK:-CBCentralManagerDelegate:断开连接
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        
        let name = peripheral.name ?? ""
        let identifier = peripheral.identifier.uuidString
        
     
            QPrint("⚠️非当前设备断开了连接:name=\(name),identifier=\(identifier)")
        
    }
    
    //MARK:-CBPeripheralDelegate:找到service
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        if let `tempPer` = tempPeripheral, tempPer === peripheral{
            QPrint("✅握手过程(2):发现services,开始搜索Characteristics")
            for service in peripheral.services ?? []{
                tempPer.discoverCharacteristics(nil, for: service)
            }
        }else{
            //其它设备的回调，直接断开
            QPrint("⚠️尝试断开链接: 其它外设(\(peripheral.identifier.uuidString))didDiscoverServices")
            centralManager.cancelPeripheralConnection(peripheral)
        }
    }
    
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        
        for ch in service.characteristics ?? []{
            QPrint("All Discovered: service:\(service.uuid.uuidString),characteristic:\(ch.uuid.uuidString)")
        }

        
        if let `tempPer` = tempPeripheral, tempPer === peripheral{

            for ch in service.characteristics ?? []{
                QPrint("service:\(service.uuid.uuidString),characteristic:\(ch.uuid.uuidString)")
                if ch.uuid.uuidString == PeerCharacteristicUUID {
                    if ch.isNotifying {
                        // 已经处于Notifying状态直接回调连接成功
                        QPrint("✅✅Core握手成功(isNotifying=\(ch.isNotifying))")
                        
                    }else{
                        QPrint("Core握手成功,打开通知...(isNotifying=\(ch.isNotifying))")
                        tempPer.setNotifyValue(true, for: ch)
                    }
                }else{
                   
                }
            }
            
        }else{
            QPrint("⚠️尝试断开链接:其它外设(\(peripheral.identifier.uuidString))的特征回调")
            centralManager.cancelPeripheralConnection(peripheral)
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?) {
       
    }
    
    
    func peripheral(_ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?) {
        if let `tempPer` = tempPeripheral,tempPer === peripheral{

            QPrint("didUpdateNotificationStateFor uuid:\(characteristic.uuid),notified=\(characteristic.isNotifying),error:\(error?.localizedDescription ?? "nil")")

        }else{
            //其它外设，直接断开
            QPrint("⚠️尝试断开链接:其它外设(\(peripheral.identifier.uuidString))didUpdateNotificationState")
            centralManager.cancelPeripheralConnection(peripheral)
        }
    }
    
    
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        
        if let per = tempPeripheral,per === peripheral {
            QPrint("didUpdateValueFor uuid:\(characteristic.uuid),error:\(error?.localizedDescription ?? "nil")")
        
        }else{
            QPrint("⚠️尝试断开链接:其它外设(\(peripheral.identifier.uuidString))didUpdateValue")
            centralManager.cancelPeripheralConnection(peripheral)
        }
        
    }
    
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor descriptor: CBDescriptor, error: Error?) {
        QPrint("更新数据:\(descriptor.value.debugDescription)")
    }
    
    func peripheral(_ peripheral: CBPeripheral, didModifyServices invalidatedServices: [CBService]) {
        QPrint("改变service:\(invalidatedServices)")
        let isCurrentPer = (peripheral === tempPeripheral)
        if (isCurrentPer && peripheral.state == .connected) {
            QPrint("尝试重新搜索Service")
            peripheral.discoverServices(nil)
        }else{
            QPrint("⚠️忽略Service Modify事件。(isCurrentPer=\(isCurrentPer)")
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didDiscoverDescriptorsFor characteristic: CBCharacteristic, error: Error?) {
        QPrint("didDiscoverDescriptorsFor:\(characteristic)")
        if let e = error{
            QPrint("didDiscoverDescriptorsFor Error:\(e)")
        }
    }
    
    func QPrint(_ msg:String){
        SFLog.i(msg);
    }
}
