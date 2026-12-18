//
//  EZipTestViewController.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/3.
//

import UIKit
import SnapKit
import TZImagePickerController
import eZIPSDK
import eZIPMiSDK
import Zip
import Regift

class EZipTestViewController: BaseViewController,TZImagePickerControllerDelegate,SFEzipMutilConverterDelegate {
  
    private lazy var eZipBtn = UIButton.init(type:.custom)
    private lazy var eZipSequnceBtn = UIButton.init(type:.custom)
    private lazy var gzipBtn = UIButton.init(type:.custom)
    private lazy var ezipSelectFileBtn = UIButton.init(type:.custom)
    private lazy var ezipMutilBtn = UIButton.init(type:.custom)
    private lazy var clearMutilDirBtn = UIButton.init(type:.custom)
    
    private var optionView:SFEzipOptionView!
    private lazy var shareBtn = UIButton.init(type:.custom)
    private lazy var shareGifBtn = UIButton.init(type:.custom)
    private lazy var shareMutilBtn = UIButton.init(type:.custom)
    private lazy var miBtn = UIButton.init(type:.custom)
    private lazy var GifBtn = UIButton.init(type:.custom)
   

    private lazy var backBtn = UIButton.init(type:.system)
    private lazy var msgLabel = UILabel.init();
    private lazy var fileLabel = UILabel.init();
    private var resultUrl:URL?
    private var gifUrl:URL?
    
    private var inputZipUrl:URL?
    private var mutilResultDir:URL?
    private var mutilConverter:SFEzipMutilConverter?
    private var sequnceTester:SFEzipSequncePngTest?
    private var gzipTester:SFEzipGzipTest?
  
    override func viewDidLoad() {
        super.viewDidLoad()
        SFLog.i("")
        ImageConvertor.setLvglVersion(9);
    }
    
    override func setupView() {
        self.view.backgroundColor = .white
        self.backBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.backBtn.setTitle("back", for: .normal)
        self.backBtn.titleLabel?.textColor = SFColor.mainBlueColor
        self.backBtn.backgroundColor = .clear
        self.backBtn.addTarget(self, action: #selector(onBackTouch(sender:)), for: .touchUpInside)
        self.view.addSubview(self.backBtn)
        
        self.eZipBtn.backgroundColor = SFColor.mainBlueColor
        self.eZipBtn.setTitle("选择图片", for: .normal)
        self.eZipBtn.layer.masksToBounds = true;
        self.eZipBtn.layer.cornerRadius = 20;
        self.eZipBtn.addTarget(self, action: #selector(onEZipBtnTouch(sender:)), for: .touchUpInside)
        self.view .addSubview(self.eZipBtn);
        
        self.eZipSequnceBtn.backgroundColor = SFColor.mainBlueColor
        self.eZipSequnceBtn.setTitle("图片序列", for: .normal)
        self.eZipSequnceBtn.layer.masksToBounds = true;
        self.eZipSequnceBtn.layer.cornerRadius = 20;
        self.eZipSequnceBtn.addTarget(self, action: #selector(onEZipSequnceBtnTouch(sender:)), for: .touchUpInside)
        self.view .addSubview(self.eZipSequnceBtn);
        
        self.gzipBtn.backgroundColor = SFColor.mainBlueColor
        self.gzipBtn.setTitle("gzip", for: .normal)
        self.gzipBtn.layer.masksToBounds = true;
        self.gzipBtn.layer.cornerRadius = 20;
        self.gzipBtn.addTarget(self, action: #selector(onGZIPBtnTouch(sender:)), for: .touchUpInside)
        self.view .addSubview(self.gzipBtn);
        
        self.ezipSelectFileBtn.backgroundColor = SFColor.mainBlueColor
        self.ezipSelectFileBtn.setTitle("选择文件", for: .normal)
        self.ezipSelectFileBtn.layer.masksToBounds = true;
        self.ezipSelectFileBtn.layer.cornerRadius = 20;
        self.ezipSelectFileBtn.addTarget(self, action: #selector(clickSelectCtrlFileButton(sender:)), for: .touchUpInside)
        self.view .addSubview(self.ezipSelectFileBtn);
        
        self.ezipMutilBtn.backgroundColor = SFColor.mainBlueColor
        self.ezipMutilBtn.setTitle("开始转换", for: .normal)
        self.ezipMutilBtn.layer.masksToBounds = true;
        self.ezipMutilBtn.layer.cornerRadius = 20;
        self.ezipMutilBtn.addTarget(self, action: #selector(onMutilEzipBtnTouch(sender:)), for: .touchUpInside)
        self.view .addSubview(self.ezipMutilBtn);
        
        self.clearMutilDirBtn.backgroundColor = SFColor.mainBlueColor
        self.clearMutilDirBtn.setTitle("清空目录", for: .normal)
        self.clearMutilDirBtn.layer.masksToBounds = true;
        self.clearMutilDirBtn.layer.cornerRadius = 20;
        self.clearMutilDirBtn.addTarget(self, action: #selector(onClearTargetDirBtnTouch(sender:)), for: .touchUpInside)
        self.view .addSubview(self.clearMutilDirBtn);
        
        self.fileLabel.font = UIFont.systemFont(ofSize: 15)
        self.fileLabel.textColor = UIColor.darkGray
        self.fileLabel.numberOfLines = 2;
        self.view .addSubview(self.fileLabel)
        
        self.optionView = SFEzipOptionView.createView()!
        self.view.addSubview(self.optionView)
        
        self.shareBtn.backgroundColor = SFColor.mainBlueColor
        self.shareBtn.setTitle("分享图片/序列结果", for: .normal)
        self.shareBtn.layer.masksToBounds = true;
        self.shareBtn.layer.cornerRadius = 20;
        self.shareBtn.addTarget(self, action: #selector(onShareBtn(sender:)), for: .touchUpInside)
        self.view .addSubview(self.shareBtn);
        
        self.shareGifBtn.backgroundColor = SFColor.mainBlueColor
        self.shareGifBtn.setTitle("分享Gif", for: .normal)
        self.shareGifBtn.layer.masksToBounds = true;
        self.shareGifBtn.layer.cornerRadius = 20;
        self.shareGifBtn.addTarget(self, action: #selector(onShareGifBtn(sender:)), for: .touchUpInside)
        self.view .addSubview(self.shareGifBtn);
        
        self.shareMutilBtn.backgroundColor = SFColor.mainBlueColor
        self.shareMutilBtn.setTitle("分享选择文件测试结果", for: .normal)
        self.shareMutilBtn.layer.masksToBounds = true;
        self.shareMutilBtn.layer.cornerRadius = 20;
        self.shareMutilBtn.addTarget(self, action: #selector(onShareMutioBtnTouch(sender:)), for: .touchUpInside)
        self.view .addSubview(self.shareMutilBtn);
        
        self.miBtn.backgroundColor = SFColor.mainBlueColor
        self.miBtn.setTitle("小米版本测试", for: .normal)
        self.miBtn.layer.masksToBounds = true;
        self.miBtn.layer.cornerRadius = 20;
        self.miBtn.addTarget(self, action: #selector(onMiBinConvert(sender:)), for: .touchUpInside)
        self.view .addSubview(self.miBtn);
        
        self.GifBtn.backgroundColor = SFColor.mainBlueColor
        self.GifBtn.setTitle("gif单文件测试", for: .normal)
        self.GifBtn.layer.masksToBounds = true;
        self.GifBtn.layer.cornerRadius = 20;
        self.GifBtn.addTarget(self, action: #selector(onEzipGifBtnTouch(sender:)), for: .touchUpInside)
        self.view .addSubview(self.GifBtn);
        
        self.msgLabel.font = UIFont.systemFont(ofSize: 15)
        self.msgLabel.textColor = UIColor.darkGray
        self.msgLabel.numberOfLines = 5;
        self.view .addSubview(self.msgLabel)
    }
    
    override func makeConstraint() {
        let statusTop = UIDevice.vg_statusBarHeight();
        self.backBtn.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(statusTop)
            make.width.equalTo(60)
            make.height.equalTo(30)
        }
        
        self.eZipBtn.snp.makeConstraints { make in
            make.left.equalTo(40)
            make.width.equalTo(100)
            make.top.equalTo(backBtn.snp.bottom).offset(40);
            make.height.equalTo(40);
        }
        
        self.eZipSequnceBtn.snp.makeConstraints { make in
            make.left.equalTo(self.ezipSelectFileBtn.snp.right).offset(10)
            make.width.equalTo(100)
            make.top.equalTo(backBtn.snp.bottom).offset(40);
            make.height.equalTo(40);
        }
        
        self.gzipBtn.snp.makeConstraints { make in
            make.left.equalTo(self.eZipSequnceBtn.snp.right).offset(10)
            make.width.equalTo(60)
            make.top.equalTo(eZipSequnceBtn.snp.top);
            make.height.equalTo(40);
        }
        
        self.ezipSelectFileBtn.snp.makeConstraints { make in
            make.left.equalTo(40)
            make.width.equalTo(100)
            make.top.equalTo(self.eZipBtn.snp.bottom).offset(20);
            make.height.equalTo(40);
        }
        
        self.ezipMutilBtn.snp.makeConstraints { make in
            make.left.equalTo(self.ezipSelectFileBtn.snp.right).offset(10)
            make.width.equalTo(100)
            make.top.equalTo(self.eZipBtn.snp.bottom).offset(20);
            make.height.equalTo(40);
        }
        
        self.clearMutilDirBtn.snp.makeConstraints { make in
            make.left.equalTo(self.ezipMutilBtn.snp.right).offset(10)
            make.width.equalTo(100)
            make.top.equalTo(self.eZipBtn.snp.bottom).offset(20);
            make.height.equalTo(40);
        }
        
        self.fileLabel.snp.makeConstraints { make in
            make.left.equalTo(self.eZipBtn);
            make.top.equalTo(self.ezipSelectFileBtn.snp.bottom).offset(10)
        }
        
        self.optionView.snp.makeConstraints { make in
            make.left.right.equalTo(self.view)
            make.top.equalTo(self.fileLabel.snp.bottom).offset(10)
            make.height.equalTo(210)
        }
        
        self.msgLabel.snp.makeConstraints { make in
            make.left.equalTo(self.eZipBtn);
            make.top.equalTo(self.optionView.snp.bottom).offset(20)
        }
        self.shareBtn.snp.makeConstraints { make in
            make.left.equalTo(40)
            make.width.equalTo(180)
            make.top.equalTo(self.msgLabel.snp.bottom).offset(20);
            make.height.equalTo(40);
        }
        
        self.shareGifBtn.snp.makeConstraints { make in
            make.left.equalTo(self.shareBtn.snp.right).offset(10)
            make.width.equalTo(100)
            make.top.equalTo(self.msgLabel.snp.bottom).offset(20);
            make.height.equalTo(40);
        }
        self.shareMutilBtn.snp.makeConstraints { make in
            make.left.equalTo(40)
            make.right.equalTo(-40)
            make.top.equalTo(self.shareBtn.snp.bottom).offset(20);
            make.height.equalTo(40);
        }
        self.miBtn.snp.makeConstraints { make in
            make.left.equalTo(40)
            make.right.equalTo(-40)
            make.top.equalTo(self.shareMutilBtn.snp.bottom).offset(20);
            make.height.equalTo(40);
        }
        self.GifBtn.snp.makeConstraints { make in
            make.left.equalTo(40)
            make.right.equalTo(-40)
            make.top.equalTo(self.miBtn.snp.bottom).offset(20);
            make.height.equalTo(40);
        }
    }
    
  
    
   @objc private func onEZipBtnTouch(sender:Any){
       SFLog.i("")
       let picker:TZImagePickerController = TZImagePickerController.init(maxImagesCount: 1, delegate: self);
       picker.maxImagesCount = 5;
       picker.modalPresentationStyle = .fullScreen;
       self.present(picker, animated: true);
    }
    
    @objc private func onEZipSequnceBtnTouch(sender:Any){
        SFLog.i("")
        let vc = OTAFileListVC.init(nibName: "OTAFileListVC", bundle: Bundle.main)
        vc.completion = {(fileUrl) in
            guard let url = fileUrl else {
                return
            }
            self.fileLabel.text = url.lastPathComponent
            self.msgLabel.text = "转换中..."
            DispatchQueue.main.async {
                self.startSequnceTest(sequnceUrl: url)
            }
           
        }
        self.navigationController?.pushViewController(vc, animated: true)
     }
    
    @objc private func onGZIPBtnTouch(sender:Any){
        SFLog.i("")
        let vc = OTAFileListVC.init(nibName: "OTAFileListVC", bundle: Bundle.main)
        vc.completion = {(fileUrl) in
            guard let url = fileUrl else {
                return
            }
            self.fileLabel.text = url.lastPathComponent
            self.msgLabel.text = "转换中..."
            DispatchQueue.main.async {
                self.startGzipTest(sequnceUrl: url)
            }
           
        }
        self.navigationController?.pushViewController(vc, animated: true)
     }
    
    private func startSequnceTest(sequnceUrl:URL){
        self.resultUrl = nil;
      
        let rgbType = self.optionView.rgbType()
        let etype = self.optionView.colorType()
        let binType = self.optionView.binType()
        let boardType = self.optionView.boardType()
 
        self.sequnceTester = SFEzipSequncePngTest.init(inputZipPath: sequnceUrl, rgbType: rgbType, eType: etype, binType: binType, boardType: boardType)
        self.sequnceTester?.start()
        self.resultUrl = self.sequnceTester?.resultUrl;
        if(self.resultUrl != nil){
            self.msgLabel.text = "转换成功,点击[分享图片/序列结果]"
        }else{
            self.msgLabel.text = "转换失败"
        }
        
    }
    
    private func startGzipTest(sequnceUrl:URL){
        self.resultUrl = nil;
        self.gzipTester = SFEzipGzipTest.init(inputZipPath: sequnceUrl)
        self.gzipTester?.start()
        self.resultUrl = self.gzipTester?.resultUrl;
        if(self.resultUrl != nil){
            self.msgLabel.text = "转换成功,点击[分享图片/序列结果]"
        }else{
            self.msgLabel.text = "转换失败"
        }
        
    }
  
    
    @objc private func onShareBtn(sender:Any){
        SFLog.i("")
        if let shareUrl = self.resultUrl {
            self.share(path: shareUrl.path)
        }else{
            SVProgressHUD.showInfo(withStatus: "文件不存在")
        }
     }
    
    @objc private func onShareGifBtn(sender:Any){
        SFLog.i("")
        if let shareUrl = self.gifUrl {
            self.share(path: shareUrl.path)
        }else{
            SVProgressHUD.showInfo(withStatus: "文件不存在")
        }
     }
    
    @objc private func onShareMutioBtnTouch(sender:Any){
        SFLog.i("")
        self.mutilResultDir = URL.init(string: FolderHelper.getMutilDirTarget())
        if let dir = self.mutilResultDir {
            var fileUrls = Array<URL>.init()
            if let files = FolderHelper.allFileInDir(rootPath: dir){
                for  path in files {
                    let fileUrl = URL.init(fileURLWithPath: path)
                    fileUrls.append(fileUrl)
                }
            }
            if(fileUrls.count == 0){
                SVProgressHUD.showInfo(withStatus: "文件数量为0")
                return
            }
            do{
                let result = try Zip.quickZipFiles(fileUrls, fileName: "ezip_mutil_result")
                self.share(path: result.path)
            }catch{
                SFLog.e("分享失败:\(error)")
                SVProgressHUD.showInfo(withStatus: "分享失败")
            }
            
        }else{
            SVProgressHUD.showInfo(withStatus: "文件不存在")
        }
     }
    
 
    
    @objc private func onEzipGifBtnTouch(sender:Any){
        guard let ctrlPath = Bundle.main.url(forResource: "zhouhai", withExtension: "gif") else {
            NSLog("没有Gif文件")
            return
        }
        
//        let videoURL   = ctrlPath
//        let frameCount = 10
//        let delayTime  = Float(0.2)
//        let loopCount  = 0    // 0 means loop forever
//        let size = CGSize(width: 500, height: 500);
//        let regift = Regift(sourceFileURL: videoURL, frameCount: frameCount, delayTime: delayTime, loopCount: loopCount,size: size)
//        print("Gif saved to \(regift.createGif())")
//        let gifUrl = regift.createGif()
        self.gifUrl = ctrlPath;
//        let gifUrl = ctrlPath;
        self.msgLabel.text = "正在转换...";
        do{
            
            var srcData = try Data.init(contentsOf: gifUrl!);
            SFLog.i("原始 length: \(srcData.count)")
            let rgbType = self.optionView.rgbType()
            let etype = self.optionView.colorType()
            let binType = self.optionView.binType()
            let boardType = self.optionView.boardType()
            SFLog.i("rgbType=\(rgbType),etype=\(etype),binType=\(binType),boardType=\(boardType)")
            resultUrl = nil;
            let convertedResult = ImageConvertor.eBin(fromPNGData: srcData, eColor: rgbType, eType: UInt8(etype), binType: UInt8(binType), boardType: boardType) //ImageConvertor.eBin(fromPNGData: srcData, eColor: "rgb888", eType: 0, binType: 1)
            //ImageConvertor.eBin(fromPNGData: srcData, eColor: "rgb888", eType: 0, binType: 1)
            if let resultData = convertedResult{
                SFLog.i("length: \(resultData.count)")
                //PrintToHex(prefixContent: "转换后Image", data: resultData)
                self.msgLabel.text = String.init(format: "转换成功,原始length=%d,转换后长度=%d", srcData.count,resultData.count)
                let path = FolderHelper.DocumentPath().appending("/ezipGif.data");
                let fileURL = URL.init(fileURLWithPath: path);
                
                do {
                    try resultData.write(to: fileURL);
                    resultUrl = fileURL;
                }catch{
                    SFLog.e("share file error.\(error)")
                }
                
                
                
                
            }else{
                SFLog.e("EZip 转换失败")
                self.msgLabel.text = String.init(format: "转换失败,原始length=%d", srcData.count)
                SFBugly.reportError(errorCode: .EZIPFail, errorMsg: "EZip 转换失败")
            }
        }
        catch {
            SFLog.e("gif ezip test error.\(error)")
        }
        
    }
    
    
    @IBAction func clickSelectCtrlFileButton(sender: Any) {
        SFLog.i("")
        let vc = OTAFileListVC.init(nibName: "OTAFileListVC", bundle: Bundle.main)
        vc.completion = {(fileUrl) in
            guard let url = fileUrl else {
                return
            }
            self.inputZipUrl = url
            self.fileLabel.text = url.lastPathComponent
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func onClearTargetDirBtnTouch(sender: Any) {
        SFLog.i("")
        FolderHelper.makeEzipMutilDirTargetPath();
        SVProgressHUD.showInfo(withStatus: "目标目录已清空")
    }
    
    @objc private func onMutilEzipBtnTouch(sender:Any){
        SFLog.i("")
        guard let url = self.inputZipUrl else {
            SVProgressHUD.showInfo(withStatus: "请先选择文件")
            return
        }
        let rgbType = self.optionView.rgbType()
        let etype = self.optionView.colorType()
        let binType = self.optionView.binType()
        let boardType = self.optionView.boardType()
        SFLog.i("rgbType=\(rgbType),colortype=\(etype),binType=\(binType),boardType=\(boardType)")
        self.mutilConverter = SFEzipMutilConverter(inputZipPath: url,rgbType: rgbType,eType: etype,binType: binType,boardType: boardType);
        self.mutilConverter?.delegate = self;
        SVProgressHUD.show(withStatus: "eziping...")
        self.mutilConverter?.start()
     }
    
    @objc private func onMiBinConvert(sender:Any){
           guard let ctrlPath = Bundle.main.url(forResource: "rgb565swap", withExtension: "bin") else {
               NSLog("没有Gif文件")
               return
           }
           do{
               var srcData = try Data.init(contentsOf: ctrlPath);
               self.makeMiBin(srcData: srcData)
           }catch{
               
           }
          
       }
    
    @objc private func onBackTouch(sender:Any){
        SFLog.i("")
        self.navigationController?.popViewController(animated: true)
     }
    
    
    /// <#Description#>
    /// - Parameter img: <#img description#>
    private func makeSingleImageToZip(img:UIImage){
        var srcData = Data.init()
        guard let pngData = img.pngData() else{
            NSLog("png data is nil")
            return;
        }
        self.msgLabel.text = "正在转换...";
        srcData.append(pngData)
        // 文件不能太大，否则xcode会打印不全。
        //let fileURL = Bundle.main.url(forResource: "pic_1", withExtension: "png")
        //PrintToHex(prefixContent: "原始png", data: pngData1)
        SFLog.i("原始 length: \(srcData.count)")
        var convertedResult:Data?
        let rgbType = self.optionView.rgbType()
        let etype = self.optionView.colorType()
        let binType = self.optionView.binType()
        let boardType = self.optionView.boardType()
        
        SFLog.i("rgbType=\(rgbType),etype=\(etype),binType=\(binType),boardType=\(boardType)")
        resultUrl = nil;
        convertedResult = ImageConvertor.eBin(fromPNGData: srcData, eColor: rgbType, eType: UInt8(etype), binType: UInt8(binType),boardType:boardType)
       
        //ImageConvertor.eBin(fromPNGData: srcData, eColor: "rgb888", eType: 0, binType: 1)
        //ImageConvertor.eBin(fromPNGData: srcData, eColor: "rgb888", eType: 0, binType: 1)
        if let resultData = convertedResult{
            SFLog.i("length: \(resultData.count)")
            //PrintToHex(prefixContent: "转换后Image", data: resultData)
            self.msgLabel.text = String.init(format: "转换成功,原始length=%d,转换后长度=%d", srcData.count,resultData.count)
            let path = FolderHelper.DocumentPath().appending("/ezip_result.data");
            let fileURL = URL.init(fileURLWithPath: path);
            
            do {
                try resultData.write(to: fileURL);
                resultUrl = fileURL;
            }catch{
                SFLog.e("share file error.\(error)")
            }
        }else{
            SFLog.e("EZip 转换失败")
            self.msgLabel.text = String.init(format: "转换失败,原始length=%d", srcData.count)
            SFBugly.reportError(errorCode: .EZIPFail, errorMsg: "EZip 转换失败")
        }
    }
    
    
    private func makeSequnceImageToZip(imgs:Array<Data>){
        var srcDatas:Array<Data>  = Array.init()
        for img:Data in imgs {
//            srcDatas.append(img.pngData()!)
            srcDatas.append(img)
            SFLog.i("file size =\(img.count)")
        }
        self.msgLabel.text = "正在转换...";
        // 文件不能太大，否则xcode会打印不全。
        //let fileURL = Bundle.main.url(forResource: "pic_1", withExtension: "png")
        //PrintToHex(prefixContent: "原始png", data: pngData1)
        SFLog.i("png 数量: \(srcDatas.count)")
        var convertedResult:Data?
        let rgbType = self.optionView.rgbType()
        let etype = self.optionView.colorType()
        let binType = self.optionView.binType()
        let boardType = self.optionView.boardType()
        
        SFLog.i("rgbType=\(rgbType),etype=\(etype),binType=\(binType),boardType=\(boardType)")
        resultUrl = nil;
       
        convertedResult = ImageConvertor.eBin(fromPngSequence: srcDatas, eColor: rgbType, eType: UInt8(etype), binType: UInt8(binType), boardType: boardType,interval: 100);
       
        //ImageConvertor.eBin(fromPNGData: srcData, eColor: "rgb888", eType: 0, binType: 1)
        //ImageConvertor.eBin(fromPNGData: srcData, eColor: "rgb888", eType: 0, binType: 1)
        if let resultData = convertedResult{
            SFLog.i("length: \(resultData.count)")
            //PrintToHex(prefixContent: "转换后Image", data: resultData)
            self.msgLabel.text = String.init(format: "sequence 转换成功,数量=%d,转换后长度=%d", srcDatas.count,resultData.count)
            let path = FolderHelper.DocumentPath().appending("/ezip_result.data");
            let fileURL = URL.init(fileURLWithPath: path);
            
            do {
                try resultData.write(to: fileURL);
                resultUrl = fileURL;
            }catch{
                SFLog.e("share file error.\(error)")
            }
        }else{
            SFLog.e("EZip 转换失败")
            self.msgLabel.text = String.init(format: "转换失败,原始length=%d", srcDatas.count)
            SFBugly.reportError(errorCode: .EZIPFail, errorMsg: "EZip 转换失败")
        }
    }
    
    private func makeMiBin(srcData:Data){
   //        var srcData = Data.init()
   //        guard let pngData = self.rgb888PixelData(img: img) else{
   //            NSLog("png data is nil")
   //            return;
   //        }
   //        self.msgLabel.text = "正在转换...";
   //        srcData.append(pngData)
           // 文件不能太大，否则xcode会打印不全。
           //let fileURL = Bundle.main.url(forResource: "pic_1", withExtension: "png")
           //PrintToHex(prefixContent: "原始png", data: pngData1)
           SFLog.i("原始 length: \(srcData.count)")
           var convertedResult:Data?
           let rgbType = self.optionView.rgbType()
           let etype = self.optionView.colorType()
           let binType = self.optionView.binType()
           let boardType = self.optionView.boardType()
           
           SFLog.i("rgbType=\(rgbType),etype=\(etype),binType=\(binType),boardType=\(boardType)")
           resultUrl = nil;
   //        convertedResult = ImageConvertor.eBin(fromPNGData: srcData, eColor: rgbType, eType: UInt8(etype), binType: UInt8(binType),boardType:boardType)
           
   //        convertedResult = ImageConvertor.png(toEzipPixel: srcData, width: Int(img.size.width), height: Int(img.size.height),
   //                                             eColor: rgbType, eType: UInt8(etype), binType:  UInt8(binType), boardType: boardType)
           convertedResult = ImageMiConvertor.png(toEzipMi: srcData, width: Int(50), height: Int(50))
          
           //ImageConvertor.eBin(fromPNGData: srcData, eColor: "rgb888", eType: 0, binType: 1)
           //ImageConvertor.eBin(fromPNGData: srcData, eColor: "rgb888", eType: 0, binType: 1)
           if let resultData = convertedResult{
               SFLog.i("length: \(resultData.count)")
               //PrintToHex(prefixContent: "转换后Image", data: resultData)
               self.msgLabel.text = String.init(format: "转换成功,原始length=%d,转换后长度=%d", srcData.count,resultData.count)
               let path = FolderHelper.DocumentPath().appending("/ezip_result.data");
               let fileURL = URL.init(fileURLWithPath: path);
               
               do {
                   try resultData.write(to: fileURL);
                   resultUrl = fileURL;
               }catch{
                   SFLog.e("share file error.\(error)")
               }
           }else{
               SFLog.e("EZip 转换失败")
               self.msgLabel.text = String.init(format: "转换失败,原始length=%d", srcData.count)
               SFBugly.reportError(errorCode: .EZIPFail, errorMsg: "EZip 转换失败")
           }
       }
    
    //TZImagePickerControllerDelegate
    func imagePickerController(_ picker: TZImagePickerController!, didFinishPickingPhotos photos: [UIImage]!, sourceAssets assets: [Any]!, isSelectOriginalPhoto: Bool) {
        SFLog.i("picked photo=\(photos.count)")
        if(photos.count > 0){
            self.msgLabel.text = "转换中..."
            DispatchQueue.main.async {
                if(photos.count == 1){
                    self .makeSingleImageToZip(img: photos.first!)
                    
                }else{
//                    self .makeSequnceImageToZip(imgs: photos)
                }
               
            }
           
        }
    }
    
    func imagePickerController(_ picker: TZImagePickerController!, didFinishPickingPhotos photos: [UIImage]!, sourceAssets assets: [Any]!, isSelectOriginalPhoto: Bool, infos: [[AnyHashable : Any]]!) {
        SFLog.i("picked photo=\(photos.count)")
    }
    
    //SFEzipMutilConverterDelegate
    func converter(onMsg: String) {
        self.msgLabel.text = onMsg;
        
    }
    
    func converter(onCompleteToDir: URL) {
        self.mutilResultDir = onCompleteToDir
        
        SVProgressHUD.dismiss()
        self.msgLabel.text = "转换完成,文件存放到:" + onCompleteToDir.path;
        
    }
    
    func converter(onFail: String) {
        
        SVProgressHUD.dismiss()
        self.msgLabel.text = onFail;
        
    }

}
