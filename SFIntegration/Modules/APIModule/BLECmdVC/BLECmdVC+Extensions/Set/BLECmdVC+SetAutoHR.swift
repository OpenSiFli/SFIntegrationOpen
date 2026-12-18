import Foundation
import SifliAPI

extension BLECmdVC{
    
    func resumeSetAutoHR(){
        
        let ph = [
            "开关: 0-关闭，1-开启",
            "开始时间: HH:mm",
            "结束时间: HH:mm",
            "时间间隔：分钟"
        ]
        
        self.showMultiTextInput(title: "设置自动心率", message: nil, lines: ph.count, placeHolders: ph) { textArray in
            
            var enable = false
            var startH:UInt32 = 0
            var startM:UInt32 = 0
            var endH:UInt32 = 0
            var endM:UInt32 = 0
            var interval:UInt32 = 0
            
            for i in 0..<textArray.count{
                let txt = textArray[i]
                
                switch i{
                case 0:
                    guard let v = Int.init(txt) else{
                        SVProgressHUD.showError(withStatus: "'开关'输入有误")
                        return
                    }
                    enable = v != 0
                case 1:
                    guard let time = self.spliteTime(content: txt) else{
                        SVProgressHUD.showError(withStatus: "'起始时间'输入有误")
                        return
                    }
                    startH = time.hour
                    startM = time.minute
                case 2:
                    guard let time = self.spliteTime(content: txt) else{
                        SVProgressHUD.showError(withStatus: "'结束时间'输入有误")
                        return
                    }
                    endH = time.hour
                    endM = time.minute
                case 3:
                    guard let v = UInt32.init(txt) else{
                        SVProgressHUD.showError(withStatus: "'时间间隔'输入有误")
                        return
                    }
                    interval = v
                default:
                    break
                }
            }
            let autoHR = SAAutoHeartRate.init(enable: enable, startHour: startH, startMin: startM, endHour: endH, endMin: endM, interval: interval)
            let task = SABLETaskSetAutoHeartRate.init(autoHR: autoHR)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
        
    }
}
