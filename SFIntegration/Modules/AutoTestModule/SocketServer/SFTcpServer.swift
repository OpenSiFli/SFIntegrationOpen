//
//  SFTcpServer.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/19.
//

import Foundation

//服务器端口
let serverport:Int32 = 9000
protocol SFTcpServerDelegate:NSObjectProtocol{
    
    /// 收到来自上位机的测试命令
    /// - Parameters:
    ///   - server: server
    ///   - onReceiveCmd: 测试命令
    func tcpServer(server:SFTcpServer,onReceiveCmd:SFAutoTestCommand);
    func tcpServer(server:SFTcpServer,onUserConnected ip:String);
    
}

class SFTcpServer:NSObject
{
    var clients:[ChatUser]=[]
    var server:TCPServer=TCPServer(address: "127.0.0.1", port: serverport)
    var serverRuning:Bool=false
    weak var delegate:SFTcpServerDelegate?
    
    //启动服务
    func start() {
       let result = server.listen()
        self.serverRuning = true
        DispatchQueue.global(qos: .background).async(execute: {
            while self.serverRuning{
                var client = self.server.accept()
                if let c = client{
                    self.applyClient(c)
                }
            }
        })
        
        SFLog.i("server started...\(result)")
    }
    
    func applyClient(_ client:TCPClient){
        
        DispatchQueue.global(qos: .background).async(execute: {
            self.handleClient(c: client)
        })
    }
    
    //停止服务
    func stop() {
        self.serverRuning=false
        self.server.close()
        //forth close all client socket
        for c:ChatUser in self.clients{
            c.kill()
        }
        SFLog.i("server stoped...")
    }

    //处理连接的客户端
    private func handleClient(c:TCPClient){
        SFLog.i("new client from:"+c.address)
        let u = ChatUser()
        u.tcpClient = c
        u.username = c.address
        clients.append(u)
        u.socketServer = self
        u.messageloop()
        DispatchQueue.main.async {
            self.delegate?.tcpServer(server: self, onUserConnected: c.address)
        }
        
    }
    
    //处理各消息命令
    func processUserMsg(user u:ChatUser,msg m:NSDictionary){
        SFLog.i("\(u.username)[\(u.tcpClient!.address)]cmd:"+(m["cmd"] as! String))
        if let cmd = SFAutoTestCommandFactory.makeCommand(msg: m) {
            DispatchQueue.main.async {
                //命令移交给自动测试页面，切换到主进程
                self.delegate?.tcpServer(server: self, onReceiveCmd: cmd)
            }
           
        }
    }
    
    //移除用户
    func removeUser(u:ChatUser){
        SFLog.i("remove user\(u.tcpClient!.address)")
        if let possibleIndex = self.clients.firstIndex(of: u){
            self.clients.remove(at: possibleIndex)
            self.processUserMsg(user: u, msg: ["cmd":"leave"])
        }
    }
    
    //日志打印
    func log(msg:String){
        SFLog.i(msg)
    }
    
    func sendResponse(rsp:SFAutoTestResponse){
        let jsonStr = rsp.toJSONString()
        guard let jsonData = jsonStr?.data(using: .utf8) else {
            SFLog.e("待发送数据为空")
            return
        }
        
        if self.clients.count == 0{
            SFLog.e("没有上位机Socket连接")
            return
        }
        let user = self.clients.first;
        do {
            if let dict = try JSONSerialization.jsonObject(with: jsonData) as? NSDictionary {
                user?.sendMsg(msg: dict)
                SFLog.i("数据发送成功.json=\(jsonStr!)")
            }
        } catch {
            SFLog.e("❌发送数据出错,error=\(error)")
        }
    }
}


//客户端管理类（便于服务端管理所有连接的客户端）
class ChatUser:NSObject{
    var tcpClient:TCPClient?
    var username:String=""
    var socketServer:SFTcpServer?
    
    //解析收到的消息
    func readMsg()->NSDictionary?{
        //read 4 byte int as type
        let leno = self.tcpClient?.bytesAvailable();
        if let len = leno {
            if let buff=self.tcpClient!.read(Int(len)){
                var msgd:Data = Data.init(buff)
                do{
                    var msgi:NSDictionary? = try JSONSerialization.jsonObject(with: msgd) as? NSDictionary
                    return msgi
                }catch{
                    return nil
                }
               
            }
        }
        return nil
    }
    
    //循环接收消息
    func messageloop(){
        while true{
            if let msg=self.readMsg(){
                self.processMsg(msg: msg)
            }else{
                self.removeme()
                break
            }
        }
    }
    
    //处理收到的消息
    func processMsg(msg:NSDictionary){
//        if msg["cmd"] as! String=="nickname"{
//            self.username=msg["nickname"] as! String
//        }
        self.socketServer!.processUserMsg(user: self, msg: msg)
    }
    
    //发送消息
    func sendMsg(msg:NSDictionary){
//        var jsondata=NSJSONSerialization.dataWithJSONObject(msg, options:
//            NSJSONWritingOptions.PrettyPrinted)
//        var len:Int32=Int32(jsondata!.length)
//        var data:Data=NSMutableData(bytes: &len, length: 4) as Data
//        self.tcpClient!.send(data: data)
//        self.tcpClient!.send(data: jsondata!)
    }
    
    //移除该客户端
    func removeme(){
//        self.socketServer!.removeUser(self)
    }
    
    //关闭连接
    func kill(){
        self.tcpClient!.close()
    }
}
