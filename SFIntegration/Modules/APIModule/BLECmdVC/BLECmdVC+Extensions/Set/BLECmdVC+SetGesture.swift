import Foundation
import SifliAPI

extension BLECmdVC{
    
    func resumeSetGesture(){
        
        let ph = [
            "佩戴手腕：0-左手，1-右手",
            "开启抬手亮屏：0-关闭，1-开启",
            "开启翻腕亮屏：0-关闭，1-开启"
        ]
        
        self.showMultiTextInput(title: "设置抬手亮屏", message: nil, lines: ph.count, placeHolders: ph) { textArray in
            
            var mode = SAWearMode.leftHand
            var raiseHand = false
            var turnWrist = false
            
            for i in 0..<textArray.count{
                let txt = textArray[i]
                
                switch i{
                case 0:
                    guard let v = Int.init(txt) else{
                        SVProgressHUD.showError(withStatus: "佩戴手腕输入有误")
                        return
                    }
                    mode = v == 0 ? .leftHand:.rightHand
                case 1:
                    guard let v = Int.init(txt) else{
                        SVProgressHUD.showError(withStatus: "抬手输入有误")
                        return
                    }
                    raiseHand = v != 0
                case 2:
                    guard let v = Int.init(txt) else{
                        SVProgressHUD.showError(withStatus: "翻腕输入有误")
                        return
                    }
                    turnWrist = v != 0
                default:
                    break
                }
            }
            let gesture = SAGesture.init(wearMode: mode, raiseHand: raiseHand, turnWrist: turnWrist)
            let task = SABLETaskSetGesture.init(gesture: gesture)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
        
    }
}

