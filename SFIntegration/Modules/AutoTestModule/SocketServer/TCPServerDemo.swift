////
////  DemoServer.swift
////  SFIntegration
////
////  Created by Sean on 2023/8/19.
////
//
//import Foundation
//import CFNetwork
//
//class TCPServerDemo: NSObject {
//    var serverSocket: CFSocket!
//
//    func startServer() {
//        let context = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
//
//        // 创建Socket上下文
//        var socketContext = CFSocketContext(version: 0, info: context, retain: nil, release: nil, copyDescription: nil)
//
//        // 创建Socket
//        serverSocket = CFSocketCreate(kCFAllocatorDefault, PF_INET, SOCK_STREAM, IPPROTO_TCP, CFSocketCallBackType.acceptCallBack.rawValue, { (socket, type, address, data, info) in
//            guard let info = info else {
//                return
//            }
//
//            let server = Unmanaged<TCPServerDemo>.fromOpaque(info).takeUnretainedValue()
//
//            if type == .acceptCallBack {
//                let socketHandle = UnsafePointer<CFSocketNativeHandle>(data)?.pointee
//
//                if let handle = socketHandle {
//                    var address = sockaddr_in(sin_len: UInt8(MemoryLayout<sockaddr_in>.size),
//                                              sin_family: sa_family_t(AF_INET),
//                                              sin_port: 0,
//                                              sin_addr: in_addr(s_addr: inet_addr("127.0.0.1")),
//                                              sin_zero: (0, 0, 0, 0, 0, 0, 0, 0))
//
//                    address.sin_port = CFSwapInt16HostToBig(12345) // 定义服务器端口号
//
//                    let socketAddressData = Data(bytes: &address, count: MemoryLayout<sockaddr_in>.size)
//
//                    // 输出接收到客户端连接信息
//                    print("Accept connection from: \(handle)")
//
//                    // 在这里你可以编写逻辑处理客户端请求
//
//                    // 发送回应给客户端
//                    send(handle, "Hello, client!", 14, 0)
//
//                    // 关闭Socket连接
//                    close(handle)
//                }
//            }
//        }, &socketContext)
//
//        if serverSocket != nil {
//            var value = 1
//
//            // 设置Socket的选项，使其可以被重新绑定
//            setsockopt(CFSocketGetNative(serverSocket), SOL_SOCKET, SO_REUSEADDR, &value, socklen_t(MemoryLayout<Int>.size))
//
//            // 创建Socket地址结构体
//            var address = sockaddr_in(sin_len: UInt8(MemoryLayout<sockaddr_in>.size),
//                                      sin_family: sa_family_t(AF_INET),
//                                      sin_port: 0,
//                                      sin_addr: in_addr(s_addr: inet_addr("127.0.0.1")),
//                                      sin_zero: (0, 0, 0, 0, 0, 0, 0, 0))
//
//            // 绑定Socket
//            let addressData = NSData(bytes: &address, length: MemoryLayout<sockaddr_in>.size)
//            guard let result = CFSocketSetAddress(serverSocket, addressData.mutableBytes) else {
//                print("Failed to bind socket to address")
//                return
//            }
//
//            // 监听Socket连接
//            let source = CFSocketCreateRunLoopSource(kCFAllocatorDefault, serverSocket, 0)
//            CFRunLoopAddSource(CFRunLoopGetCurrent(), source, .defaultMode)
//
//            print("Server started")
//        } else {
//            print("Failed to create socket")
//        }
//    }
//}
