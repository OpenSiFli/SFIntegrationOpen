//
//  FirstVC.swift
//  SFIntegration
//
//  Created by 秦晟哲 on 2022/11/8.
//

import UIKit
import SifliPreviewSDK

class FirstVC: BaseViewController {

    private let versionLabel = UILabel()
    private let logButton = UIButton(type: .system)
    private let deviceButton = UIButton(type: .system)
    private let deviceUUIDLabel = UILabel()
    private let transModeLabel = UILabel()
    private let transModeButton = UIButton(type: .system)
    private let legacyModuleSwitch = UISwitch()
    private let headerStack = UIStackView()
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)

    private var targetIdentifer: String? {
        didSet { updateDeviceLabel() }
    }

    private var transMode: SFTransmissionMode = .ble {
        didSet { updateTransmissionMode() }
    }

    private var showLegacyModule = false
    private var groups: [SFMainNavGroup] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        reloadNavItems()
        _ = SFLocalLogManager.share.allLogFile()
    }

    override func setupView() {
        view.backgroundColor = .systemGroupedBackground

        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
        versionLabel.text = "V\(version)(\(build))"
        logButton.setTitle("查看日志", for: .normal)
        logButton.addTarget(self, action: #selector(onLogBtnTouch(sender:)), for: .touchUpInside)

        deviceButton.setTitle("选择设备", for: .normal)
        deviceButton.addTarget(self, action: #selector(selectDevice), for: .touchUpInside)
        deviceUUIDLabel.numberOfLines = 0
        deviceUUIDLabel.lineBreakMode = .byCharWrapping
        updateDeviceLabel()

        transModeButton.setTitle("切换模式", for: .normal)
        transModeButton.showsMenuAsPrimaryAction = true
        updateTransmissionMode()

        let legacyModuleLabel = UILabel()
        legacyModuleLabel.text = "Legacy Module"
        legacyModuleLabel.isAccessibilityElement = false
        legacyModuleSwitch.accessibilityLabel = legacyModuleLabel.text
        legacyModuleSwitch.isOn = showLegacyModule
        legacyModuleSwitch.addTarget(self, action: #selector(legacyModuleDidChange(_:)), for: .valueChanged)

        let deviceStack = UIStackView(arrangedSubviews: [
            makeHeaderRow(label: deviceUUIDLabel, control: deviceButton),
            makeHeaderRow(label: transModeLabel, control: transModeButton),
            makeHeaderRow(label: legacyModuleLabel, control: legacyModuleSwitch)
        ])
        deviceStack.axis = .vertical
        deviceStack.isLayoutMarginsRelativeArrangement = true
        deviceStack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 4, leading: 12, bottom: 4, trailing: 12)
        deviceStack.backgroundColor = .secondarySystemGroupedBackground
        deviceStack.layer.cornerRadius = 12

        headerStack.axis = .vertical
        headerStack.spacing = 8
        headerStack.addArrangedSubview(makeHeaderRow(label: versionLabel, control: logButton))
        headerStack.addArrangedSubview(deviceStack)
        view.addSubview(headerStack)

        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 60
        let cellIdentifier = SFMainNavItemTableViewCell.reuseIdentifier
        tableView.register(UINib(nibName: cellIdentifier, bundle: nil), forCellReuseIdentifier: cellIdentifier)
        view.addSubview(tableView)
    }

    override func makeConstraint() {
        headerStack.translatesAutoresizingMaskIntoConstraints = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            headerStack.topAnchor.constraint(equalTo: safeArea.topAnchor),
            headerStack.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 20),
            headerStack.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -20),
            tableView.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: safeArea.bottomAnchor)
        ])
    }

    private func makeHeaderRow(label: UILabel, control: UIControl) -> UIStackView {
        label.font = .preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        control.setContentHuggingPriority(.required, for: .horizontal)
        control.setContentCompressionResistancePriority(.required, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [label, control])
        row.alignment = .center
        row.spacing = 8
        let touchTarget: UIView = control is UIButton ? control : row
        touchTarget.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true
        return row
    }

    @objc private func legacyModuleDidChange(_ sender: UISwitch) {
        showLegacyModule = sender.isOn
        reloadNavItems()
    }

    private func reloadNavItems() {
        groups.removeAll()
        Self.populateNavItems(&groups, showLegacyModule: showLegacyModule)
        tableView.reloadData()
    }

    // 已移除的首页入口：Test Automation → SFAutoTestViewController，
    // BT Connect Back → BTConnectBackViewController，PeerCheck → PeerCheckViewController。
    private static func populateNavItems(_ groups: inout [SFMainNavGroup], showLegacyModule: Bool) {
        let otaGroup = SFMainNavGroup(name: "OTA DFU", items: [
            SFMainNavItem(navId: .otaV3, name: "OTA V3", desc: "使用 V3 协议升级设备固件"),
            SFMainNavItem(navId: .otaNorOffline, name: "OTA Nor Offline", desc: "使用离线包升级 NOR Flash 设备")
        ])
        groups.append(otaGroup)

        if showLegacyModule {
            otaGroup.items.append(contentsOf: [
                SFMainNavItem(navId: .otaNand, name: "OTA NAND", desc: "升级 NAND Flash 设备固件"),
                SFMainNavItem(navId: .otaNorV2, name: "OTA NorV2", desc: "使用 V2 协议升级 NOR Flash 设备"),
                SFMainNavItem(navId: .otaNorV1, name: "OTA NorV1", desc: "使用 V1 协议升级 NOR Flash 设备")
            ])
            groups.append(contentsOf: [
                SFMainNavGroup(name: "表盘推送", items: [
                    SFMainNavItem(navId: .dialPlate, name: "表盘推送", desc: "将表盘资源推送到设备"),
                    SFMainNavItem(navId: .dialPlateV2, name: "表盘推送V2", desc: "通过 V2 接口推送表盘资源")
                ]),
                SFMainNavGroup(name: "运动健康", items: [
                    SFMainNavItem(navId: .health, name: "运动健康", desc: "测试设备的运动健康接口")
                ])
            ])
        }

        groups.append(contentsOf: [
            SFMainNavGroup(name: "视频预览", items: [
                SFMainNavItem(navId: .previewNav, name: "地图投屏", desc: "将地图画面发送到设备预览"),
                SFMainNavItem(navId: .previewVideo, name: "视频投屏", desc: "将视频画面发送到设备预览"),
                SFMainNavItem(navId: .previewBadge, name: "电子吧唧", desc: "预览并发送电子徽章素材")
            ]),
            SFMainNavGroup(name: "GUIBuilder", items: [
                SFMainNavItem(navId: .guiBuilder, name: "表盘编辑", desc: "使用 GUIBuilderSDK 编辑表盘")
            ]),
            SFMainNavGroup(name: "Read Log", items: [
                SFMainNavItem(navId: .reader, name: "Reader", desc: "读取设备日志和诊断数据")
            ]),
            SFMainNavGroup(name: "图像处理", items: [
                SFMainNavItem(navId: .ezip, name: "EZip Test", desc: "测试 EZip 图像压缩")
            ]),
            SFMainNavGroup(name: "视频处理", items: [
                SFMainNavItem(navId: .convertVideo, name: "Convert Video To Strip Mp4", desc: "将视频转换为条带视频或单帧图片")
            ])
        ])
    }

    private func updateDeviceLabel() {
        deviceUUIDLabel.text = "蓝牙 UUID：\(targetIdentifer ?? "未选择")"
    }

    @objc private func selectDevice() {
        let searchVC = GeneralOTASearchVC()
        searchVC.completion = { [weak self] identifier in
            self?.targetIdentifer = identifier
        }
        navigationController?.pushViewController(searchVC, animated: true)
    }

    private func updateTransmissionMode() {
        let modes: [(mode: SFTransmissionMode, title: String)] = [
            (.ble, "BLE"),
            (.socketServer, "Socket Server"),
            (.socketClient, "Socket Client")
        ]
        let currentTitle = modes.first { $0.mode == transMode }?.title ?? "未知"
        transModeLabel.text = "传输模式：\(currentTitle)"
        transModeButton.menu = UIMenu(children: modes.map { mode, title in
            UIAction(title: title, state: mode == transMode ? .on : .off) { [weak self] _ in
                self?.transMode = mode
            }
        })
    }

    private func openModule(_ item: SFMainNavItem) {
        SFLog.i("点击模块\(item.name)")

        let destination: UIViewController
        switch item.navId {
        case .otaV3:
            let vc = OTAV3MainVC(nibName: "OTAV3MainVC", bundle: .main)
            vc.targetDevIdentifier = self.targetIdentifer;
            destination = vc
        case .otaNorOffline:
            let vc = NorOfflineOTAMainVC()
            vc.targetDevIdentifier = self.targetIdentifer;
            destination = vc
        case .otaNand:
            let vc = NandOTAMainVC(nibName: "NandOTAMainVC", bundle: .main)
            vc.targetDevIdentifier = self.targetIdentifer;
            destination = vc
        case .otaNorV2:
            let vc = NorOTAMainVC(version: .v2)
            vc.targetDevIdentifier = self.targetIdentifer
            destination = vc
        case .otaNorV1:
            let vc = NorOTAMainVC(version: .v1)
            vc.targetDevIdentifier = self.targetIdentifer
            destination = vc
        case .dialPlate:
            let vc = DialPlateMainVC(nibName: "DialPlateMainVC", bundle: .main)
            vc.devIdentifier = self.targetIdentifer
            destination = vc
        case .dialPlateV2:
            let vc = DialPlateMainVCV2(nibName: "DialPlateMainVCV2", bundle: .main)
            vc.devIdentifier = self.targetIdentifer;
            destination = vc
        case .health:
            destination = APISearchVC()
        case .previewNav:
            let vc = PreviewNavViewController()
            vc.targetDevIdentifier = self.targetIdentifer;
            switch transMode {
            case .ble:
                vc.setBleTransMode()
            case .socketServer:
                vc.setSocketServerTransMode()
            case .socketClient:
                vc.setSocketClientTransMode()
            @unknown default:
                vc.setBleTransMode()
            }
            destination = vc
        case .previewVideo:
            let vc = PreviewVideoV3ViewController()
            vc.targetDevIdentifier = self.targetIdentifer
            vc.transMode = transMode
            destination = vc
        case .previewBadge:
            let vc = PreviewBadageReadyViewController()
            vc.targetDevIdentifier = targetIdentifer
            destination = vc
        case .guiBuilder:
            let vc = GUIBuildeViewController()
            vc.devIdentifier = self.targetIdentifer
            destination = vc
        case .reader:
            let vc = SFReadLogViewController()
            vc.targetDevIdentifier = self.targetIdentifer
            destination = vc
        case .ezip:
            destination = EZipTestViewController()
        case .convertVideo:
            let vc = ConvertVideoViewController()
            vc.targetDevIdentifier = targetIdentifer
            destination = vc
        case .none, .home:
            return
        }
        navigationController?.pushViewController(destination, animated: true)
    }

    @IBAction func onLogBtnTouch(sender: Any) {
        navigationController?.pushViewController(SFLogListViewController(), animated: true)
    }
}

extension FirstVC: UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int {
        groups.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        groups[section].items.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        groups[section].name
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: SFMainNavItemTableViewCell.reuseIdentifier,
                                                 for: indexPath) as! SFMainNavItemTableViewCell
        cell.configure(with: groups[indexPath.section].items[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        openModule(groups[indexPath.section].items[indexPath.row])
    }
}
