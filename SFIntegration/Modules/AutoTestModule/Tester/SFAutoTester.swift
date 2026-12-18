//
//  SFAutoTester.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/21.
//

import UIKit

protocol SFAutoTesterDelegate :NSObjectProtocol{
    func autoTester(_ tester:SFAutoTester,willBeginOnDevice dev:String)
    func autoTester(_ tester:SFAutoTester,onLog log:String)
    func autoTester(_ tester:SFAutoTester,onResult success:Bool,error:String?,task:SFAutoTestCommand,rsp:SFAutoTestResponse)
    func autoTester(_ tester:SFAutoTester,progress percent:Float,name:String)
}

class SFAutoTester: NSObject {
    weak var delegate:SFAutoTesterDelegate?
    
    open func startCommand(_ cmd:SFAutoTestCommand){
        
    }
    
    open func stop() -> SFAutoTestResponse{
        fatalError("run stop from subclass")
    }
    
    open func currentTaskId() -> String?{
        fatalError("run currentTaskId from subclass")
    }
}
