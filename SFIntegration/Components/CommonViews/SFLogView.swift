//
//  SFLogView.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/11.
//

import UIKit

class SFLogView: UIView,UITableViewDelegate,UITableViewDataSource {
    lazy var tableview:UITableView = UITableView.init()
    var dataSource:Array<String>
    override init(frame: CGRect) {
        self.dataSource = Array<String>.init()
        super.init(frame: frame)
       
        self.setupView()
        self.makeConstraint()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupView(){
        self.backgroundColor = .black
        self.tableview.delegate = self;
        self.tableview.dataSource = self;
        self.tableview.register(ConsoleCell.self, forCellReuseIdentifier: "ConsoleCell")
        self.tableview.backgroundColor = .black
        self.addSubview(self.tableview)
    }
    
    func makeConstraint(){
        self.tableview.snp.makeConstraints { make in
            make.left.top.trailing.bottom.equalTo(self)
        }
    }
    
    func clear(){
        self.dataSource.removeAll()
        self.tableview.reloadData()
    }
    
    func appendLog(_ message:String){
        self.dataSource.append(message)
        
        
        DispatchQueue.main.async {
            self.tableview.reloadData()
            self .scrollToLatestLog()
        }
       
    }
    
    private func scrollToLatestLog(){
        if self.dataSource.count > 0{
            let indexP = IndexPath.init(row: self.dataSource.count-1, section: 0)
            if indexP.row > 0{
                self.tableview.scrollToRow(at: indexP, at: .bottom, animated: false)
            }
            
        }
    }
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let text = dataSource[indexPath.row]
        let height = ConsoleCell.CellHeight(cellWidth: tableView.frame.size.width, message: text)
        return height
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let message = self.dataSource[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "ConsoleCell") as! ConsoleCell
        cell.message = message
        cell.selectionStyle = .none
        return cell
    }
}
