import Foundation
import SifliAPI

extension BLECmdVC{
    
    func resumeSetHRWarning(){
        
        let ph = [
            "开关：0-关闭，1-开启",
            "心率上限",
            "心率下限"
        ]
        
        self.showMultiTextInput(title: "设置心率预警", message: nil, lines: ph.count, placeHolders: ph) { textArray in
            
            var enable = false
            var high:UInt32 = 0
            var low:UInt32 = 0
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
                    guard let v = UInt32.init(txt) else{
                        SVProgressHUD.showError(withStatus: "'上限'输入有误")
                        return
                    }
                    high = v
                case 2:
                    guard let v = UInt32.init(txt) else{
                        SVProgressHUD.showError(withStatus: "'下限'输入有误")
                        return
                    }
                    low = v
                default:
                    break
                }
            }
            let hrWarning = SAHeartRateWarning.init(enable: enable, hrHigh: high, hrLow: low)
            let task = SABLETaskSetHRWarning.init(warning: hrWarning)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
        
    }
}

