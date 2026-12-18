//
//  SetUnit.swift
//  SifliAPPDemo
//
//  Created by 秦晟哲 on 2022/8/14.
//

import Foundation
import SifliAPI

extension BLECmdVC{
    
    
    
    func resumeSetUnit(){
        
        let ph = [
            "身高：0-厘米，1-英寸",
            "体重：0-千克, 1-磅",
            "距离：0-千米, 1-英里",
            "温度: 0-摄氏，1-华氏"
        ]
        self.showMultiTextInput(title: "设置单位", message: nil, lines: 4, placeHolders: ph) { textArray in
            
            let unit = SABLEUnit.init()
            
            for index in 0..<textArray.count{
                let txt = textArray[index]
                guard let value = Int.init(txt) else{
                    SVProgressHUD.showError(withStatus: "非法输入:\(txt)")
                    return
                }
                if index == 0{
                    unit.height = value == 0 ? .centimeters:.Inches
                }else if index == 1{
                    unit.weight = value == 0 ? .kilograms:.pounds
                }else if index == 2{
                    unit.distance = value == 0 ? .kilometers:.miles
                }else if index == 3{
                    unit.temperature = value == 0 ? .celsius:.fahrenheit
                }
            }

            let task = SABLETaskSetUnit.init(unit: unit)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
    }
}
