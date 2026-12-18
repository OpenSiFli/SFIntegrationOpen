//
//  SFProgressBar.swift
//  SFIntegration
//
//  Created by Sean on 2023/8/11.
//

import UIKit

class SFProgressBar: UIView {
    private lazy var progressBar:UIProgressView = UIProgressView.init()
    private lazy var descLabel:UILabel = UILabel.init()
    private lazy var percentLabel:UILabel = UILabel.init()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.setupView()
        self.makeConstraint()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupView(){
        self.descLabel.font = UIFont.systemFont(ofSize: 13);
        self.descLabel.textColor = SFColor.color333333
        self.descLabel.text = "进度"
        self .addSubview(self.descLabel)
        
        self.progressBar.backgroundColor = SFColor.color999999
        self.progressBar.progressTintColor = SFColor.mainBlueColor
        self.addSubview(self.progressBar)
        
        self.percentLabel.font = UIFont.systemFont(ofSize: 13);
        self.percentLabel.textColor = SFColor.color333333
        self.percentLabel.text = "0.00%"
        self .addSubview(self.percentLabel)
    }
    
    func makeConstraint(){
        self.descLabel.snp.makeConstraints { make in
            make.leading.equalTo(0)
            make.width.greaterThanOrEqualTo(50)
            make.top.equalTo(5)
        }
        
        self.percentLabel.snp.makeConstraints { make in
            make.centerY.equalTo(self.descLabel)
            make.trailing.equalTo(0)
            make.width.equalTo(60)
        }
        
        self.progressBar.snp.makeConstraints { make in
            make.centerY.equalTo(self.descLabel)
            make.leading.equalTo(self.descLabel.snp.trailing).offset(15)
            make.trailing.equalTo(self.percentLabel.snp.leading).offset(-10)
            make.height.equalTo(15)
        }
    }
    
    func getProgress()->Float{
        return progressBar.progress
    }
    
    func setProgress(_ progress:Float){
        var p = progress
        progressBar.progress = progress
        self.percentLabel.text = String.init(format: "%.2f%%", progress * 100)
    }
    
    func setDesc(_ desc:String){
        self.descLabel.text = desc
    }

}
