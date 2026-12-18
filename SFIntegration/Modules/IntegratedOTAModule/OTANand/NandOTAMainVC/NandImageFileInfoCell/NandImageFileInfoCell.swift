import UIKit
import SifliOTAManagerSDK
protocol NandImageFileInfoCellDelegate:NSObjectProtocol {
    func nandImageFileInfoCell(cell:NandImageFileInfoCell,selected imageID:NandImageID)
}

class NandImageFileInfoCell: UITableViewCell, LMJDropdownMenuDataSource,LMJDropdownMenuDelegate {

    
   
    weak var delegate:NandImageFileInfoCellDelegate?
    let mainLabel = UILabel.init()
    let menu = LMJDropdownMenu.init()
    
    private let options:[(NandImageID,String)] = [(.HCPU,"HCPU"),(.LCPU, "LCPU"),(.PATCH, "PATCH"),(.RES,"FS_ROOT"),(.LCPU_PATCH,"LCPU_PATCH"),(.DYN,"FS_DYN"),(.MUSIC,"FS_MUSIC"),
                                                  (.PIC,"PIC"),(.FONT,"FONT"),(.RING,"RING"),(.LANG,"LANG")]
    
    var infos:(URL,NandImageID?)?{
        didSet{
            self.mainLabel.text = infos?.0.lastPathComponent
            var menuContent = "选择文件类型"
            if let id = infos?.1 {
                for opt in options {
                    if opt.0 == id {
                        menuContent = opt.1
                        break
                    }
                }
            }
            menu.title = menuContent
        }
    }
    
    init(reuseIdentifier: String?) {
        super.init(style: .default, reuseIdentifier: reuseIdentifier)
        
        self.contentView.backgroundColor = UIColor.init(red: 220.0/255.0, green: 220.0/255.0, blue: 220.0/255.0, alpha: 1)
        
        mainLabel.textColor = .black
        mainLabel.font = UIFont.systemFont(ofSize: 12)
        self.contentView.addSubview(mainLabel)
        
        menu.optionsListLimitHeight = 250;
        menu.dataSource = self
        menu.delegate = self
        menu.layer.borderColor  = UIColor.white.cgColor;
        menu.layer.borderWidth  = 1;
        menu.layer.cornerRadius = 3;
        menu.title = "选择文件类型";
        menu.titleFont = UIFont.systemFont(ofSize: 10)
        menu.optionFont = UIFont.systemFont(ofSize: 10)
        menu.titleColor = .white
        menu.titleBgColor = .systemBlue
        menu.titleAlignment  = .left;
        
        menu.optionTextColor = .white
        menu.optionBgColor = .systemBlue
        menu.optionTextAlignment  = .center;
        self.contentView.addSubview(menu)
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    

    override func layoutSubviews() {
        super.layoutSubviews()
        relayout()
    }
    
    private func relayout(){
        mainLabel.sizeToFit()
        mainLabel.frame = CGRect.init(x: 10, y: 0, width: mainLabel.frame.size.width, height: mainLabel.frame.size.height)
        mainLabel.center = CGPoint.init(x: mainLabel.center.x, y: self.contentView.frame.size.height/2.0)
        
        let menuSize = CGSize.init(width: 120, height: 30)
        menu.frame = CGRect.init(x: self.contentView.frame.width-10-menuSize.width, y: 0, width: menuSize.width, height: menuSize.height)
        menu.center = CGPoint.init(x: menu.center.x, y: self.contentView.frame.height/2.0)

    }
    
    func numberOfOptions(in menu: LMJDropdownMenu) -> UInt {
        return UInt(options.count)
    }
    
    func dropdownMenu(_ menu: LMJDropdownMenu, heightForOptionAt index: UInt) -> CGFloat {
        return menu.frame.size.height
    }
    
    func dropdownMenu(_ menu: LMJDropdownMenu, titleForOptionAt index: UInt) -> String {
        return options[Int(index)].1
    }
    
    func dropdownMenu(_ menu: LMJDropdownMenu, didSelectOptionAt index: UInt, optionTitle title: String) {
        delegate?.nandImageFileInfoCell(cell: self, selected: options[Int(index)].0)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
