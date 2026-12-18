import UIKit
import IQKeyboardManagerSwift
@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        configBugly()
        smartLogRedirect()
        IQKeyboardManager.shared.enable = true
        SVProgressHUD.setDefaultMaskType(SVProgressHUDMaskType.gradient)
        SVProgressHUD.setMaximumDismissTimeInterval(2.0)
        
        self.window = UIWindow.init(frame: UIScreen.main.bounds)
        let firstVC = FirstVC.init()
        let navVC = UINavigationController.init(rootViewController: firstVC)
        navVC.setNavigationBarHidden(true, animated: false)
        self.window?.rootViewController = navVC
        self.window?.makeKeyAndVisible()
        
        return true
    }
    
    
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        NSLog("原始文件地址: \(url)")

        // 1. 尝试获取安全访问权限（iOS 16 及以下可能返回 false，但文件仍可读）
        let hasSecurityScope = url.startAccessingSecurityScopedResource()
        if !hasSecurityScope {
            NSLog("提示: 未能获取安全作用域权限 (这在 iOS 16 及以下版本是正常的)，将尝试直接访问文件。")
        }

        // 2. 仅在成功获取权限时注册释放操作
        if hasSecurityScope {
            defer {
                url.stopAccessingSecurityScopedResource()
            }
        }

        // 3. 读取文件内容
        do {
//            let fileData = try Data(contentsOf: url)
            let fileData = try readExternalFile(from: url)
            let fileName = url.lastPathComponent

            // 4. UI 交互部分（确保在主线程执行）
            DispatchQueue.main.async {
                let dialplateAction = UIAlertAction(title: "表盘文件", style: .default) { _ in
                    let dialPlateFolderPath = FolderHelper.DialPlateFolderPath()
                    self.trySaveFile(targetFolderPath: dialPlateFolderPath, defaultFileName: fileName, file: fileData)
                }

                let otaAction = UIAlertAction(title: "OTA文件", style: .default) { _ in
                    let otaFolderPath = FolderHelper.DFUFolderPath()
                    self.trySaveFile(targetFolderPath: otaFolderPath, defaultFileName: fileName, file: fileData)
                }

                let cancelAction = UIAlertAction(title: "取消", style: .destructive)

                let sheet = UIAlertController(title: nil, message: "请根据文件类型选择保存路径", preferredStyle: .alert)
                sheet.addAction(dialplateAction)
                sheet.addAction(otaAction)
                sheet.addAction(cancelAction)

                self.window?.rootViewController?.present(sheet, animated: true)
            }

        } catch {
            NSLog("加载文件失败: \(error.localizedDescription)")
            NSLog("错误详情: \(error)")
            SVProgressHUD.showError(withStatus: "加载文件失败: \(error.localizedDescription)")
            return false // 文件读取失败时返回 false
        }

        return true
    }
    
    private func readExternalFile(from url: URL) throws -> Data {

        let hasAccess = url.startAccessingSecurityScopedResource()

        defer {
            if hasAccess {
                url.stopAccessingSecurityScopedResource()
            }
        }

        var coordinationError: NSError?
        var readError: Error?
        var fileData: Data?

        let coordinator = NSFileCoordinator()

        coordinator.coordinate(
            readingItemAt: url,
            options: [],
            error: &coordinationError
        ) { coordinatedURL in

            do {
                fileData = try Data(contentsOf: coordinatedURL)
            } catch {
                readError = error
            }
        }

        if let error = coordinationError {
            throw error
        }

        if let error = readError {
            throw error
        }

        guard let data = fileData else {
            throw NSError(
                domain: NSCocoaErrorDomain,
                code: NSFileReadUnknownError
            )
        }

        return data
    }
    
    private func configBugly(){
        let config = BuglyConfig.init()
        // 设置自定义日志上报的级别，默认不上报自定义日志
        config.reportLogLevel = .verbose;
        Bugly.start(withAppId: "3084c2fb4c",config: config)
    }
    
    private func trySaveFile(targetFolderPath:String, defaultFileName:String, file:Data) {
        showFileAlert(title: "保存文件", message: "保存之前可以在此将文件重命名", fileName: defaultFileName) { newFileName in
            if newFileName.count < 1{
                SVProgressHUD.showError(withStatus: "文件名不能为空")
                return
            }
            let newPath = targetFolderPath + "/" + newFileName
            do{
                let newURL = URL.init(fileURLWithPath: newPath)
                try file.write(to: newURL)
                SVProgressHUD.showSuccess(withStatus: nil)
            }catch{
                NSLog("保存文件失败:\(error.localizedDescription)")
                SVProgressHUD.showError(withStatus: "保存文件失败")
            }
        }
    }
    
    private func showFileAlert(title:String?,message:String?,fileName:String,confirm:((_ fileName:String) -> Void)? = nil){

        let controller = UIAlertController.init(title: title, message: message, preferredStyle: .alert)
        
        controller.addTextField { textField in
            textField.text = fileName
        }
        let okAction = UIAlertAction.init(title: "确定", style: .default) { action in
            let content = controller.textFields?[0].text
            confirm?(content ?? "")
        }
        let cancelAction = UIAlertAction.init(title: "取消", style: .cancel) { action in
            
        }
        controller.addAction(okAction)
        controller.addAction(cancelAction)
        self.window?.rootViewController?.present(controller, animated: false, completion: {
            
        })
    }
    
    
    private func smartLogRedirect(){
        if isatty(STDOUT_FILENO) != 0 {
            NSLog("已连接到XCode，日志输出到控制台")
            return
        }

        let device = UIDevice.current
        if device.name.hasSuffix("Simulator"){
            NSLog("当前设备为模拟器，日志输出到控制台")
            return
        }
                
        let logRoot = FolderHelper.LogRootPath()
        
        let now = Date.init()
        
        let dateFormatter = DateFormatter.init()
        
        dateFormatter.dateFormat = "yyyy-MM-dd"
                
        let folderName = dateFormatter.string(from: now)
        
        let folderPath = logRoot + "/\(folderName)"
        
        do{
            try FileManager.default.createDirectory(atPath: folderPath, withIntermediateDirectories: true, attributes: nil)
        }catch{
            NSLog("⚠️⚠️⚠️创建文件夹异常:\(error)")
        }

        
        dateFormatter.dateFormat = "yyyy-MM-dd_HH:mm:ss"
        let timeString = dateFormatter.string(from: now)
        
        
        let logFileName = "\(timeString).log"
        
        let logFilePath = folderPath + "/\(logFileName)"
        
        freopen(logFilePath.cString(using: .ascii), "a+", stderr)
    }


}

