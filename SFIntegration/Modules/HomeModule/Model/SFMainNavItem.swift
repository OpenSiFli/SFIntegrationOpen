//
//  SFMainNavItem.swift
//  SFIntegration
//
//  Created by congqiang on 2026/12/8.
//

import Foundation

class SFMainNavItem: NSObject {
    public var navId: SFMainNavId
    public var name: String
    public var desc: String

    init(navId: SFMainNavId, name: String, desc: String = "") {
        self.navId = navId
        self.name = name
        self.desc = desc
    }
}
