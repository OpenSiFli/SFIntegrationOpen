//
//  SFAutoTestDevice.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/22.
//

import UIKit

class SFAutoTestDevice: NSObject {
    static let keyName:String = "sifli_auto_test_device_id"
    static func saveDeviceId(_ deviceId:String){
        UserDefaults.standard.set(deviceId, forKey: keyName)
    }
    
    static func deviceId() ->String?{
        return UserDefaults.standard.string(forKey: keyName)
    }
}
