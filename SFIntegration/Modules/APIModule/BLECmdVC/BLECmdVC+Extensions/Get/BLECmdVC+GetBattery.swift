import Foundation
import SifliAPI


extension BLECmdVC {
    func resumeGetBattery(){
        let task = SABLETaskGetBatteryInfo.init {[weak self] task, model, error in
            self?.setRspText(rspModel: model, error: error)
        }
        self.setReqText(task: task)
        self.bleShell.resume(task: task)
    }
}
