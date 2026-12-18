import Foundation
import SifliAPI


extension BLECmdVC {
    func resumeGetProtocolVersion(){
        let task = SABLETaskGetProtocolVersion.init {[weak self] task, protocolVersion, error in
            self?.setRspText(rspModel: protocolVersion, error: error)
        }
        self.setReqText(task: task)
        self.bleShell.resume(task: task)
    }
}
