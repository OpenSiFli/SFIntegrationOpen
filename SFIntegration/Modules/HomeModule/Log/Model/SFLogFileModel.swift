//
//  SFLogFileModel.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/23.
//

import UIKit

class SFLogFileModel: NSObject {
    var filePath:String
    var fileName:String
    init(filePath: String) {
        self.filePath = filePath
        let nstr = NSString.init(string: filePath)
        fileName = nstr.lastPathComponent
    }
}
