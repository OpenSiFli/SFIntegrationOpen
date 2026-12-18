//
//  BLECmdVC+ControlFindDev.swift
//  SFIntegration
//
//  Created by 秦晟哲 on 2023/1/4.
//

import Foundation
import SifliAPI


extension BLECmdVC {
    func resumeControlFindDev(){
        self.showTextInput(title: "查找设备", message: "0-停止查找，1-开始查找") { text in
            guard let value = Int.init(text) else {
                SVProgressHUD.showError(withStatus: "输入有误")
                return
            }
            let start = value > 0
            let task = SABLETaskControlFindDev.init(start: start)
            self.setReqText(task: task)
            self.bleShell.resume(task: task)
            self.setRspText(message: "without response")
        }
    }
}
