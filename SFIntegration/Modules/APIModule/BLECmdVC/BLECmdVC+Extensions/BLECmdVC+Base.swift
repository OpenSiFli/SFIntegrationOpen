import Foundation
import SifliAPI

extension BLECmdVC{
    
    func setReqText(task:SABLETaskBase){
        let jsonObj = task.mj_JSONObject() ?? "json failed !"
        let cClassName = object_getClassName(task)
        let className = String.init(cString: cClassName, encoding: .utf8) ?? "SABLETaskBase"
        
        var jsonContent:Any = jsonObj
        
        if task.hasResponse == false {
            if let dic = jsonObj as? NSDictionary {
                let d = NSMutableDictionary.init(dictionary: dic)
                d.removeObject(forKey: "timeout")
                jsonContent = d
            }
        }
        self.reqTextView.text = "<\(className)>\n\(jsonContent)"
    }
    
    func setRspText(message:Any){
        if let msg = message as? NSString {
            self.rspTextView.text = String.init(msg)
            return
        }
        if let msg = message as? String{
            self.rspTextView.text = msg
            return
        }
        
        let cClassName = object_getClassName(message)
        let className = String.init(cString: cClassName, encoding: .utf8) ?? "SABLETaskBase"
        
        if let msg = message as? NSObject{
            let jsonObj = msg.mj_JSONObject() ?? "json failed !"
            self.rspTextView.text = "<\(className)>\n\(jsonObj)"
        }else{
            self.rspTextView.text = "<\(className)>\n\(message)"
        }
        
        
    }
    
    func setRspText(rspModel:NSObject?, error:SAError?){
        var content = ""
        
        content.append("error:\n")
        if let err = error {
            let jsDes = "\(err.mj_JSONObject()!)"
            content.append(jsDes)
        }else{
            content.append("nil")
        }
        
        content.append("\n\n")
        
        content.append("response model:\n")
        if let m = rspModel {
            let jsDes = "\(m.mj_JSONObject()!)"
            content.append(jsDes)
        }else{
            content.append("nil")
        }
        self.rspTextView.text = content
    }
    
    func spliteTime(content:String) -> (hour:UInt32, minute:UInt32)?{
        let c = content.replacingOccurrences(of: " ", with: "")
        let cmps = c.split(separator: ":")
        if cmps.count != 2{
            return nil
        }
        guard let hour = UInt32.init(cmps[0]), let minute = UInt32.init(cmps[1]) else{
            return nil
        }
        return (hour, minute)
    }
}
