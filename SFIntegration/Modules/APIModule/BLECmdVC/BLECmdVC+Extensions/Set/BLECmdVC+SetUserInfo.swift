import Foundation
import SifliAPI

extension BLECmdVC{
    
    
    func resumeSetUserInfo(){
        
        let ph = [
            "性别：0-女，1-男",
            "身高：整数，单位厘米",
            "距体重：整数，单位千克",
            "生日: yyyy-MM-dd"
        ]
        self.showMultiTextInput(title: "设置用户信息", message: nil, lines: 4, placeHolders: ph) { textArray in
            
            var gender = SAGender.female
            var height:UInt32 = 0
            var weight:UInt32 = 0
            var birthDay = SACalendar.init(year: 0, month: 0, day: 0)
            for index in 0..<textArray.count{
                let txt = textArray[index]
                if index == 0{
                    // 性别
                    guard let value = Int.init(txt) else{
                        SVProgressHUD.showError(withStatus: "性别输入有误")
                        return
                    }
                    gender = value == 0 ? .female:.male
                }else if index == 1{
                    // 身高
                    guard let value = Int.init(txt) else{
                        SVProgressHUD.showError(withStatus: "身高输入有误")
                        return
                    }
                    if value < 0 {
                        SVProgressHUD.showError(withStatus: "身高输入有误")
                        return
                    }
                    height = UInt32(value)
                }else if index == 2{
                    // 体重
                    guard let value = Int.init(txt) else{
                        SVProgressHUD.showError(withStatus: "体重输入有误")
                        return
                    }
                    if value < 0 {
                        SVProgressHUD.showError(withStatus: "体重输入有误")
                        return
                    }
                    weight = UInt32(value)
                }else if index == 3{
                    let cmps = txt.split(separator: "-")
                    if cmps.count != 3{
                        SVProgressHUD.showError(withStatus: "生日输入有误")
                    }
                    var year:UInt32 = 0
                    var month:UInt32 = 0
                    var day:UInt32 = 0
                    for i in 0..<cmps.count {
                        let cmp = cmps[i]
                        guard let v = UInt32.init(cmp) else{
                            SVProgressHUD.showError(withStatus: "生日输入有误")
                            return
                        }
                        if i == 0{
                            year = v
                        }else if i == 1{
                            month = v
                        }else{
                            day = v
                        }
                        birthDay = SACalendar.init(year: year, month: month, day: day)
                    }
                }
            }
            
            let userInfo = SAUserInfo.init(gender: gender, height: height, weight: weight, birthDay: birthDay)
            let task = SABLETaskSetUserInfo.init(userInfo:  userInfo)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
    }
    
}
