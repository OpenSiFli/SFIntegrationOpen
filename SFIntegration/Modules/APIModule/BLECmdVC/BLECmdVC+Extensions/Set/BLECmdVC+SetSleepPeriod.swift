import Foundation
import SifliAPI

extension BLECmdVC{
    
    func resumeSetSleepPeriod(){
        
        let ph = [
            "开始时间: HH:mm",
            "结束时间: HH:mm"
        ]
        
        self.showMultiTextInput(title: "设置睡眠时间", message: nil, lines: ph.count, placeHolders: ph) { textArray in
            
            var startH:UInt32 = 0
            var startM:UInt32 = 0
            var endH:UInt32 = 0
            var endM:UInt32 = 0
            
            for i in 0..<textArray.count{
                let txt = textArray[i]
                
                switch i{
                case 0:
                    guard let time = self.spliteTime(content: txt) else{
                        SVProgressHUD.showError(withStatus: "'开始时间'输入有误")
                        return
                    }
                    startH = time.hour
                    startM = time.minute
                case 1:
                    guard let time = self.spliteTime(content: txt) else{
                        SVProgressHUD.showError(withStatus: "'结束时间'输入有误")
                        return
                    }
                    endH = time.hour
                    endM = time.minute
                default:
                    break
                }
            }
            let period = SASleepPeriod.init(startHour: startH, startMin: startM, endHour: endH, endMin: endM)
            let task = SABLETaskSetSleepPeriod.init(period: period)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
        
    }
}
