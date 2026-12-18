import Foundation
import SifliAPI

extension BLECmdVC{
    
    func resumeSetTime(){
        
        let ph = [
            "时间模式: 0-12小时制，1-24小时制",
            "日期: yyy-MM-dd",
            "时刻: HH:mm:ss",
            "星期：0~6对应周一～周日"
        ]
        
        self.showMultiTextInput(title: "设置时间", message: nil, lines: ph.count, placeHolders: ph) { textArray in
            
            var mode:SATimeMode = .hour12
            var year:UInt32 = 0
            var month:UInt32 = 0
            var day:UInt32 = 0
            var hour:UInt32 = 0
            var minute:UInt32 = 0
            var second:UInt32 = 0
            var week:UInt32 = 0
            
            for i in 0..<textArray.count{
                let txt = textArray[i]
                
                switch i{
                case 0:
                    guard let v = Int.init(txt) else{
                        SVProgressHUD.showError(withStatus: "'模式'输入有误")
                        return
                    }
                    mode = v == 0 ? .hour12:.hour24
                case 1:
                    let cmps = txt.split(separator: "-")
                    if cmps.count != 3 {
                        SVProgressHUD.showError(withStatus: "'日期'输入有误")
                        return
                    }
                    guard let y = UInt32.init(cmps[0]), let m = UInt32.init(cmps[1]), let d = UInt32.init(cmps[2]) else{
                        SVProgressHUD.showError(withStatus: "'日期'输入有误")
                        return
                    }
                    year = y
                    month = m
                    day = d
                case 2:
                    let cmps = txt.split(separator: ":")
                    if cmps.count != 3{
                        SVProgressHUD.showError(withStatus: "'时刻'输入有误")
                        return
                    }
                    guard let h = UInt32.init(cmps[0]), let m = UInt32.init(cmps[1]), let s = UInt32.init(cmps[2]) else{
                        SVProgressHUD.showError(withStatus: "'日期'输入有误")
                        return
                    }
                    hour = h
                    minute = m
                    second = s
                case 3:
                    guard let v = UInt32.init(txt), v < 7  else{
                        SVProgressHUD.showError(withStatus: "'星期'输入有误")
                        return
                    }
                    week = v
                default:
                    break
                }
            }
            let timeSetting = SATimeSetting.init(timeMode: mode, year: year, month: month, day: day, hour: hour, min: minute, sec: second, week: week)
            let task = SABLETaskSetTime.init(settings: timeSetting)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
        
    }
}
