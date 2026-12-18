import Foundation
import SifliAPI

extension BLECmdVC{
    
    func resumeSetWeekWeather(){
        
        let ph = [
            "天气类型: 0~3",
            "最高温",
            "最低温",
            "当前气温",
            "湿度",
            "紫外线指数:",
            "设置天气个数: 0~7"
        ]
        
        self.showMultiTextInput(title: "设置一周天气", message: nil, lines: ph.count, placeHolders: ph) { textArray in
            
            
            
            var type:SAWeatherType = .cloudy
            var max:Int32 = 0
            var min:Int32 = 0
            var current:Int32 = 0
            var hum:UInt32 = 0
            var uv:UInt32 = 0
            var count = 0
            for i in 0..<textArray.count{
                let txt = textArray[i]
                
                switch i{
                case 0:
                    guard let v = UInt32.init(txt), v < 4 else{
                        SVProgressHUD.showError(withStatus: "'天气类型'输入有误")
                        return
                    }
                    type = SAWeatherType.init(rawValue: Int(v))!
                case 1:
                    guard let v = Int32.init(txt)else{
                        SVProgressHUD.showError(withStatus: "'最高温'输入有误")
                        return
                    }
                    max = v
                case 2:
                    guard let v = Int32.init(txt)else{
                        SVProgressHUD.showError(withStatus: "'最低温'输入有误")
                        return
                    }
                    min = v
                case 3:
                    guard let v = Int32.init(txt)else{
                        SVProgressHUD.showError(withStatus: "'当前'输入有误")
                        return
                    }
                    current = v
                case 4:
                    guard let v = UInt32.init(txt)else{
                        SVProgressHUD.showError(withStatus: "'湿度'输入有误")
                        return
                    }
                    hum = v
                case 5:
                    guard let v = UInt32.init(txt)else{
                        SVProgressHUD.showError(withStatus: "'紫外线指数'输入有误")
                        return
                    }
                    uv = v
                case 6:
                    guard let v = Int.init(txt), v < 8 else{
                        SVProgressHUD.showError(withStatus: "'天气个数'输入有误")
                        return
                    }
                    count = v
                default:
                    break
                }
            }
            let weather = SAWeather.init(type: type, tempMin: min, tempMax: max, tempCurrent: current, humidity: hum, uvIntensity: uv)
            let weatherArray = Array<SAWeather>.init(repeating: weather, count: count)
            let task = SABLETaskSetWeekWeather.init(weathers: weatherArray)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
        
    }
}
