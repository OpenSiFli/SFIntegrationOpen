import Foundation
import SifliAPI

extension BLECmdVC{
    
    func resumeSetTimeZone(){
        
        self.showTextInput(title: "设置时区", message: "参数为-12~12的整数") { text in
            guard let value = Int32.init(text) else {
                SVProgressHUD.showError(withStatus: "格式错误")
                return
            }
            if value < -12 || value > 12 {
                SVProgressHUD.showError(withStatus: "超出范围")
                return
            }
            let task = SABLETaskSetTimeZone.init(zone: value)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
        
    }
}
