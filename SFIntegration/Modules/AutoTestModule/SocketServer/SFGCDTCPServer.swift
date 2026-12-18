//
//  SFGCDTCPServer.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/21.
//

import UIKit
import CocoaAsyncSocket
protocol SFGCDTCPServerDelegate:NSObjectProtocol{
    
    /// 收到来自上位机的测试命令
    /// - Parameters:
    ///   - server: server
    ///   - onReceiveCmd: 测试命令
    func tcpServer(server:SFGCDTCPServer,onReceiveCmd:SFAutoTestCommand);
    func tcpServer(server:SFGCDTCPServer,onUserConnected ip:String);
    func tcpServer(server:SFGCDTCPServer,onUserDisConnected ip:String);
    
}

class SFGCDTCPServer: NSObject,GCDAsyncSocketDelegate,SFClientDelegate {
    let port:UInt16 = 9000
    var server: GCDAsyncSocket?
    var client: SFClient?
    weak var delegate:SFGCDTCPServerDelegate?
    
    override init() {
        super.init()
        
    }
    
    func start(){
        do {
            server = GCDAsyncSocket.init(delegate: self, delegateQueue:.main)
            try server?.accept(onPort: self.port)
            SFLog.i("SFGCDTCPServer bind success")
        }catch{
            
        }
    }
    
    func sendResponse(_ rsp:SFAutoTestResponse){
        if let host = self.client {
            let jsonStr = rsp.toJSONString()
            if let data = jsonStr?.data(using: .utf8) {
                host.sendData(data)
                SFLog.i("向主机发送响应数据:\(String(describing: jsonStr))")
            }else{
                SFLog.e("准备发送的响应数据为空")
            }
        }else{
            SFLog.e("已经失去主机连接")
        }
    }
    

    //MARK: GCDAsyncSocketDelegate
    func socket(_ sock: GCDAsyncSocket, didAcceptNewSocket newSocket: GCDAsyncSocket) {
        SFLog.i("did accept")
        self.client = SFClient.init(client: newSocket)
        self.client?.delegate = self;
        self.client?.readMessage()
        self.delegate?.tcpServer(server: self, onUserConnected: newSocket.connectedHost ?? "")
    }
    
    func socket(_ sock: GCDAsyncSocket, didRead data: Data, withTag tag: Int) {
        SFLog.i("did didRead count=\(data.count)")
    }
    
    //MARK:SFClientDelegate
    func sfClient(_ client:SFClient,didReadData:Data){
        guard let dict = SFAutoTestCommandFactory.makeDictionaryFromData(didReadData) else{
            SFLog.e("received data len =\(didReadData.count),but it is not a NSDictionary!")
            return
        }
        if let cmd = SFAutoTestCommandFactory.makeCommand(msg: dict) {
            DispatchQueue.main.async {
                //命令移交给自动测试页面，切换到主进程
                self.delegate?.tcpServer(server: self, onReceiveCmd: cmd)
            }
           
        }else{
            SFLog.e("received data len = \(didReadData.count),but it is not a Auto Test Command")
        }
    }
    func sfClient(_ client:SFClient,didDisconnected err: Error?){
        self.delegate?.tcpServer(server: self, onUserDisConnected: client.client.connectedHost ?? "")
        self.client = nil;
    }
}


protocol SFClientDelegate:NSObjectProtocol{
   func sfClient(_ client:SFClient,didReadData:Data)
   func sfClient(_ client:SFClient,didDisconnected err: Error?)
}
class SFClient:NSObject,GCDAsyncSocketDelegate{
    var client: GCDAsyncSocket
    weak var delegate:SFClientDelegate?
    init(client: GCDAsyncSocket) {
        self.client = client
        super.init()
        self.client.delegate = self;
    }
    
    func readMessage(){
        self.client.readData(withTimeout: -1, tag: 1)
    }
    
    func sendData(_ data:Data){
        self.client.write(data, withTimeout: -1, tag: 2)
    }
    
    //MARK: GCDAsyncSocketDelegate

    func socket(_ sock: GCDAsyncSocket, didRead data: Data, withTag tag: Int) {
        SFLog.i("did didRead count=\(data.count)")
        self.delegate?.sfClient(self, didReadData: data)
        self .readMessage()
    }
    
    func socket(_ sock: GCDAsyncSocket, shouldTimeoutReadWithTag tag: Int, elapsed: TimeInterval, bytesDone length: UInt) -> TimeInterval {
        SFLog.i("shouldTimeoutReadWithTag")
        self.readMessage()
        return 0
    }
    
    func socketDidDisconnect(_ sock: GCDAsyncSocket, withError err: Error?) {
        SFLog.i("socketDidDisconnect")
        self.delegate?.sfClient(self, didDisconnected: err)
    }
    
   
   
}
