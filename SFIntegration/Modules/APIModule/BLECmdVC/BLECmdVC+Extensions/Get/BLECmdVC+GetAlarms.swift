import Foundation
import SifliAPI


extension BLECmdVC {
    func resumeGetAlarms(){

        let task = SABLETaskGetAlarmClock.init {[weak self] task, model, error in
            if let err = error {
                self?.setRspText(rspModel: nil, error: err)
                return
            }
            guard let ary = model else {
                NSLog("GetAlarms异常: model类型错误(\(model.debugDescription)")
                self?.setRspText(rspModel: nil, error: nil)
                return
            }
            var content = ""
            for index in 0..<ary.count {
                let item = ary[index]
                guard let alarm = item as? SAAlarm else {
                    let e = SAError.init(errType: .InvalidDataStruct, errInfo: "Not SAAlarm")
                    self?.setRspText(rspModel: nil, error: e)
                    return
                }
                let des = "(hour=\(alarm.hour), minute=\(alarm.min), repeat=\(alarm.weekRepeat), enable=\(alarm.enable), mode=\(alarm.mode))"
                if !content.isEmpty {
                    content.append("\n")
                }
                content.append(des)
            }
            var message = "error:\nnil\n\nresponse model:\n\(content))"
            self?.setRspText(message: message)
        }
        self.setReqText(task: task)
        self.bleShell.resume(task: task)
    }
}
