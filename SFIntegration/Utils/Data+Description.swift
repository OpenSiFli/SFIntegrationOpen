//
//  Data+Description.swift
//  SifliCore
//
//  Created by Sean on 2023/8/9.
//

import UIKit

public extension Data {
    var hexString:String{
        return self.map{String(format: "%02hhX", $0)}.joined()
    }
}
