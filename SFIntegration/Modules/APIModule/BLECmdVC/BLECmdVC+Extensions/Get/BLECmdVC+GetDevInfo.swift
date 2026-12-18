import Foundation
import SifliAPI

extension BLECmdVC {
    func resumeGetDeviceInfo(){
        let task = SABLETaskGetDeviceInfo.init {[weak self] task, model, error in
            self?.setRspText(rspModel: model, error: error)
        }
        self.setReqText(task: task)
        self.bleShell.resume(task: task)
    }
    
    
    func resumeGetProductInfo(){
        let task = SABLETaskGetProductInfo.init {[weak self] task, model, error in
            self?.setRspText(rspModel: model, error: error)
        }
        self.setReqText(task: task)
        self.bleShell.resume(task: task)
    }
}
