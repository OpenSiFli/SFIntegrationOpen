import Foundation
import SifliAPI

extension BLECmdVC{
    
    func resumeSetSedentary(){
        
        let ph = [
            "开关：0-关闭，1-开启",
            "开始时间: HH:mm",
            "结束时间: HH:mm",
            "间隔: 分钟",
            "阈值: 步数"
        ]
        
        self.showMultiTextInput(title: "设置久坐提醒", message: nil, lines: 5, placeHolders: ph) { textArray in
            
            var enable:Bool = false
            var startH:UInt32 = 0
            var startM:UInt32 = 0
            var endH:UInt32 = 0
            var endM:UInt32 = 0
            var interval:UInt32 = 0
            var threshold:UInt32 = 0
            
            for i in 0..<textArray.count{
                let txt = textArray[i]
                
                switch i{
                case 0:
                    guard let v = Int.init(txt) else{
                        SVProgressHUD.showError(withStatus: "开关输入有误")
                        return
                    }
                    enable = v != 0
                case 1:
                    guard let time = self.spliteTime(content: txt) else{
                        SVProgressHUD.showError(withStatus: "起始时间输入有误")
                        return
                    }
                    startH = time.hour
                    startM = time.minute
                case 2:
                    guard let time = self.spliteTime(content: txt) else{
                        SVProgressHUD.showError(withStatus: "结束时间输入有误")
                        return
                    }
                    endH = time.hour
                    endM = time.minute
                case 3:
                    guard let v = UInt32.init(txt) else{
                        SVProgressHUD.showError(withStatus: "时间间隔输入有误")
                        return
                    }
                    interval = v
                case 4:
                    guard let v = UInt32.init(txt) else{
                        SVProgressHUD.showError(withStatus: "步数阈值输入有误")
                        return
                    }
                    threshold = v
                default:
                    break
                }
            }
            let sedentary = SASedentary.init(enable: enable, startHour: startH, startMin: startM, endHour: endH, endMin: endM, interval: interval, threshold: threshold)
            let task = SABLETaskSetSedentary.init(sedentary: sedentary)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
        
    }
}
