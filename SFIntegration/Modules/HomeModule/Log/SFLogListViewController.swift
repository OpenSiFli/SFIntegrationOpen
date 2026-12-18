//
//  SFLogListViewController.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/23.
//

import UIKit
import Zip

class SFLogListViewController: BaseViewController,UITableViewDelegate,UITableViewDataSource,SFLogTableViewCellDelegate {

    
    var dataSource = Array<SFLogFileModel>.init()
    private lazy var backBtn = UIButton.init(type:.system)
    private lazy var shareAllBtn = UIButton.init(type: .system)
    private lazy var tableview = UITableView.init()
    override func viewDidLoad() {
        super.viewDidLoad()
        self.makeData()
        self.tableview.reloadData()
       
    }
    
    override func setupView() {
        self.view.backgroundColor = .white
        self.backBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.backBtn.setTitle("back", for: .normal)
        self.backBtn.titleLabel?.textColor = SFColor.mainBlueColor
        self.backBtn.backgroundColor = .clear
        self.backBtn.addTarget(self, action: #selector(onBackTouch(sender:)), for: .touchUpInside)
        self.backBtn.titleLabel?.textAlignment = .left
        self.view.addSubview(self.backBtn)
        
        self.shareAllBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.shareAllBtn.setTitle("分享全部", for: .normal)
        self.shareAllBtn.titleLabel?.textColor = SFColor.mainBlueColor
        self.shareAllBtn.backgroundColor = .clear
        self.shareAllBtn.addTarget(self, action: #selector(onShareAll(sender:)), for: .touchUpInside)
        self.shareAllBtn.titleLabel?.textAlignment = .left
        self.view.addSubview(self.shareAllBtn)
        
        tableview.delegate = self
        tableview.dataSource = self
        tableview.register(UINib.init(nibName: "SFLogTableViewCell", bundle: Bundle.main), forCellReuseIdentifier:"SFLogTableViewCell")
        self.view.addSubview(tableview)
    }

    override func makeConstraint() {
        let statusBarHeight = UIDevice.vg_statusBarHeight()
        self.backBtn.snp.makeConstraints { make in
            make.left.equalTo(10)
            make.top.equalTo(statusBarHeight)
            make.width.equalTo(60)
            make.height.equalTo(30)
        }
        
        self.shareAllBtn.snp.makeConstraints { make in
            make.right.equalTo(-20)
            make.top.equalTo(self.backBtn)
            make.width.equalTo(100)
            make.height.equalTo(30)
        }
        
        self.tableview.snp.makeConstraints { make in
            make.leading.bottom.trailing.equalTo(self.view)
            make.top.equalTo(self.backBtn.snp.bottom).offset(10)
        }
        
        
    }
    
    func makeData(){
        self.dataSource.removeAll()
        let files = SFLocalLogManager.share.allLogFile()
        for file in files {
            let model = SFLogFileModel.init(filePath: file)
            self.dataSource.append(model)
        }
        
        self.dataSource.sort { last, next in
            return last.fileName > next.fileName
        }
    }
    
    @objc private func onBackTouch(sender:Any){
        SFLog.i("")
        self.navigationController?.popViewController(animated: true)
     }
    
    @objc private func onShareAll(sender:Any){
        SFLog.i("")
        self.shareAll()
     }

    //MARK: UITableViewDelegate
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
    }
    
    //MARK: UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let model = self.dataSource[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "SFLogTableViewCell") as! SFLogTableViewCell
        cell.model = model
        cell.selectionStyle = .none
        cell.delegate = self;
        return cell
        
        
    }
    
    func logTableViewCell(_ cell: SFLogTableViewCell, onSharBtnTouch: Any) {
        if let model = cell.model {
            self.shareOne(model.filePath, name: model.fileName)
        }
    }
    
    func shareAll(){
        var fileURLS = Array<URL>.init()
        for model in self.dataSource{
            let path = model.filePath
            let url = URL.init(fileURLWithPath: path)
            fileURLS.append(url)
        }
        
        if fileURLS.count == 0{
            return
        }
        
        do{
            let d = Date.init()
             let url = try Zip.quickZipFiles(fileURLS, fileName: "ios_log_\(d.timeStamp)")
            self.share(path: url.path)
        }catch{
            SVProgressHUD.showInfo(withStatus: "压缩文件失败")
        }
    }
    
    func shareOne(_ filePath:String,name:String){
        var fileURLS = Array<URL>.init()
        
        let path = filePath
        let url = URL.init(fileURLWithPath: path)
        fileURLS.append(url)
        
        
        if fileURLS.count == 0{
            return
        }
        
        do{
            let d = Date.init()
            let url = try Zip.quickZipFiles(fileURLS, fileName: name)
            self.share(path: url.path)
        }catch{
            SVProgressHUD.showInfo(withStatus: "压缩文件失败")
        }
    }

}
