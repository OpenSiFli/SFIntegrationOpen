import Foundation
import SifliAPI

extension BLECmdVC{
    
    func resumeSetDoNotDisturb(){
        
        let ph = [
            "开关：0-关闭，1-开启",
            "起始时间: HH:mm",
            "结束时间: HH:mm"
        ]
        
        self.showMultiTextInput(title: "设置勿扰", message: nil, lines: ph.count, placeHolders: ph) { textArray in
            
            var enable = false
            var startH:UInt32 = 0
            var startM:UInt32 = 0
            var endH:UInt32 = 0
            var endM:UInt32 = 0
            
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
                default:
                    break
                }
            }
            let disturb = SANotDisturb.init(enable: enable, startHour: startH, startMin: startM, endHour: endH, endMin: endM)
            let task = SABLETaskSetNotDisturb.init(notDisturb: disturb)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
        
    }
}

