import Foundation
import SifliAPI

extension BLECmdVC{
    
    
    func resumeSetAlarms(){
        
        let ph = [
            "时间: 格式 HH:mm",
            "重复: 从左至右分别表示周一至周日，0-不重复，1-重复。不填-只响铃1次",
            "状态: 0-关闭，1-打开",
            "模式: 0-闹钟, 1-会议",
            "闹钟数量: 0~10"
        ]
        self.showMultiTextInput(title: "设置闹钟", message: nil, lines: 5, placeHolders: ph) { textArray in
            
            var hour:UInt32 = 0
            var minute:UInt32 = 0
            var weekRepeat:UInt32 = 0
            var enable:Bool = false
            var mode = SAAlarmMode.unrecognized
            var count = 0
            for index in 0..<textArray.count{
                let txt = textArray[index]
                if index == 0{
                    // 时间
                    let cmps = txt.split(separator: ":")
                    if cmps.count != 2{
                        SVProgressHUD.showError(withStatus: "时间格式错误")
                        return
                    }
                    guard let h = UInt32.init(cmps[0]), let m = UInt32.init(cmps[1]) else{
                        SVProgressHUD.showError(withStatus: "时间格式错误")
                        return
                    }
                    
                    hour = h
                    minute = m
                    
                }else if index == 1{
                    // 重复
                    let content = txt.replacingOccurrences(of: " ", with: "")
                    if content.count == 0 {
                        weekRepeat = 0
                    }else{
                        if content.count != 7 {
                            SVProgressHUD.showError(withStatus: "'重复'输入有误: 长度不为7")
                            return
                        }
                        var rpt:UInt8 = 0
                        for index in 0..<content.count {
                            let idx = content.index(content.startIndex, offsetBy: index)
                            let chr = content[idx]
                            if chr == "0" {
                            }else if chr == "1"{
                                rpt = rpt | (1<<index)
                            }else {
                                SVProgressHUD.showError(withStatus: "'重复'输入有误: 未知的字符'\(chr)'")
                                return
                            }
                        }
                    }
                }else if index == 2{
                    // 状态
                    guard let value = Int.init(txt)else{
                        SVProgressHUD.showError(withStatus: "状态输入有误")
                        return
                    }
                    enable = value != 0
                }else if index == 3{
                    // 模式
                    guard let v = Int.init(txt) else{
                        SVProgressHUD.showError(withStatus: "模式输入有误")
                        return
                    }
                    if v == 0{
                        mode = .alarm
                    }else if v == 1{
                        mode = .meeting
                    }else{
                        SVProgressHUD.showError(withStatus: "模式输入有误")
                        return
                    }
                }else if index == 4{
                    // 个数
                    guard let v = Int.init(txt) else{
                        SVProgressHUD.showError(withStatus: "数量输入有误:格式错误")
                        return
                    }
                    if v < 0 || v > 10 {
                        SVProgressHUD.showError(withStatus: "数量输入有误:有效值为1～10")
                        return
                    }
                    count = v
                }
            }

            let alarm = SAAlarm.init(hour: hour, min: minute, weekRepeat: weekRepeat, enable: enable, mode: mode)
            let alarms = Array<SAAlarm>.init(repeating: alarm, count: count)

            let task = SABLETaskSetAlarms.init(alarms: alarms)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
    }
    
}
