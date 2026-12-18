import Foundation
import SifliAPI

extension BLECmdVC{
    
    func resumeSetSystem(){
        
        let ph = [
            "语言：ISO639-1标准",
            "时间模式: 0-12小时制，1-24小时制",
            "配对模式: 0-苹果APP，1-安卓APP"
        ]
        
        self.showMultiTextInput(title: "设置系统", message: nil, lines: ph.count, placeHolders: ph) { textArray in
            
            var language = ""
            var timeMode = SATimeMode.hour12
            var pairingMode = SAPairingMode.appleAPP
            for i in 0..<textArray.count{
                let txt = textArray[i]
                
                switch i{
                case 0:
                    language = txt
                case 1:
                    guard let v = Int.init(txt) else{
                        SVProgressHUD.showError(withStatus: "时间模式输入有误")
                        return
                    }
                    timeMode = v == 0 ? .hour12:.hour24
                case 2:
                    guard let v = Int.init(txt) else{
                        SVProgressHUD.showError(withStatus: "配对模式输入有误")
                        return
                    }
                    pairingMode = v == 0 ? .appleAPP:.androidAPP
                default:
                    break
                }
            }
            let sysSettings = SASystemSettings.init(language: language, timeMode: timeMode, pairingMode: pairingMode)
            let task = SABLETaskSetSystem.init(settings: sysSettings)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
        
    }
}

