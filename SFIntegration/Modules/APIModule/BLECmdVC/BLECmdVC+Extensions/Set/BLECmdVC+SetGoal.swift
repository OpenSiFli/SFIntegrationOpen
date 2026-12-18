import Foundation
import SifliAPI

extension BLECmdVC{
    
    func resumeSetGoal(){
        
        let ph = [
            "步数: ",
            "卡路里: kcal*100",
            "距离: km*100",
            "时间：分钟"
        ]
        
        self.showMultiTextInput(title: "设置运动目标", message: nil, lines: ph.count, placeHolders: ph) { textArray in
            
            var step:UInt32 = 0
            var kcal:UInt32 = 0
            var distance:UInt32 = 0
            var duration:UInt32 = 0
            
            for i in 0..<textArray.count{
                let txt = textArray[i]
                
                switch i{
                case 0:
                    guard let v = UInt32.init(txt) else{
                        SVProgressHUD.showError(withStatus: "'步数'输入有误")
                        return
                    }
                    step = v
                case 1:
                    guard let v = UInt32.init(txt) else{
                        SVProgressHUD.showError(withStatus: "'卡路里'输入有误")
                        return
                    }
                    kcal = v
                case 2:
                    guard let v = UInt32.init(txt) else{
                        SVProgressHUD.showError(withStatus: "'距离'输入有误")
                        return
                    }
                    distance = v
                case 3:
                    guard let v = UInt32.init(txt) else{
                        SVProgressHUD.showError(withStatus: "'时间'输入有误")
                        return
                    }
                    duration = v
                default:
                    break
                }
            }
            let goal = SAGoalSettings.init(steps: step, calories: kcal, distance: distance, duration: duration)
            let task = SABLETaskSetGoalSettings.init(settings: goal)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
        
    }
}

