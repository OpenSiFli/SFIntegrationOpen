import Foundation
import SifliAPI

extension BLECmdVC {
    func resumeGetHistorySport(){
        
        self.showPeriodInput {[weak self] result in
            guard let r = result else{
                return
            }
            let task = SABLETaskGetHistorySport.init(startTime: r.0, endTime: r.1) {[weak self] task, model, error in
                self?.setRspText(rspModel: model, error: error)
            }
            self?.setReqText(task: task)
            self?.bleShell.resume(task: task)
        }
    }
}

