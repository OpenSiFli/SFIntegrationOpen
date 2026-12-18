import Foundation
import SifliAPI

extension BLECmdVC {
    func resumeGetDailySport(){
        
        let date = Date.init()
        let ts = UInt32(date.timeIntervalSince1970)
        let task = SABLETaskGetDailySport.init(timestamp: ts) {[weak self] task, model, error in
            self?.setRspText(rspModel: model, error: error)
        }
        self.setReqText(task: task)
        self.bleShell.resume(task: task)
    }
}
