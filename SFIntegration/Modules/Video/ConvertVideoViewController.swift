//
//  ConvertVideoViewController.swift
//  SFIntegration
//
//  Created by congqiang on 2026/12/15.
//

import UIKit
import SnapKit
import SifliVideoSDK

class ConvertVideoViewController: BaseViewController {

    // MARK: - Controls

    private lazy var scrollView = UIScrollView.init()
    private lazy var contentView = UIView.init()

    /// 标题
    private lazy var titleLabel = UILabel.init()

    /// 返回 / 选择设备
    private lazy var backBtn = UIButton.init(type: .system)
    private lazy var chooseDeviceBtn = UIButton.init(type: .system)

    /// 目标设备显示
    private lazy var deviceLabel = UILabel.init()

    /// 选择视频
    private lazy var selectBtn = UIButton.init(type: .system)
    private lazy var fileNameLabel = UILabel.init()

    /// 输出模式 / 音频
    private lazy var modeSegment = UISegmentedControl.init(items: ["视频", "单帧图片"])
    private lazy var audioButton = UIButton.init(type: .custom)

    /// 参数输入
    private lazy var widthField = UITextField.init()
    private lazy var heightField = UITextField.init()
    private lazy var rowsField = UITextField.init()
    private lazy var fpsField = UITextField.init()
    private lazy var framesField = UITextField.init()
    private lazy var qualityField = UITextField.init()
    private lazy var parameterRow1 = UIStackView.init()
    private lazy var parameterRow2 = UIStackView.init()

    /// 日志
    private lazy var logTitleLabel = UILabel.init()
    private lazy var logView: SFLogView = SFLogView.init(frame: CGRect())

    /// 进度
    private lazy var progressLabel = UILabel.init()
    private lazy var progressIndicator = UIActivityIndicatorView.init(style: .medium)
    private lazy var progressBar = UIProgressView.init(progressViewStyle: .default)

    /// 底部按钮
    private lazy var startBtn = UIButton.init(type: .system)
    private lazy var shareBtn = UIButton.init(type: .system)

    // MARK: - Business

    /// 首页传入的目标设备 Identifier（UUID）
    var targetDevIdentifier: String?

    private var selectedSourceURL: URL?
    private var outputFile: URL?
    private var shareableFile: URL?
    private let manager = SFVideoToStripMp4Manager()
    private var lastStage: SFVideoToStripMp4Stage?
    private var isBusy = false

    private struct ParameterValidationError: Error {
        let message: String
    }

    // MARK: - Life cycle

    override func viewDidLoad() {
        super.viewDidLoad()
        self.manager.delegate = self

        self.updateDeviceLabel()
        self.logView.appendLog("--log--")
        self.updateParameterControls()
    }

    // MARK: - Setup

    override func setupView() {
        self.view.backgroundColor = .white

        self.scrollView.backgroundColor = .white
        self.scrollView.alwaysBounceVertical = true
        self.scrollView.keyboardDismissMode = .onDrag
        self.view.addSubview(self.scrollView)
        self.scrollView.addSubview(self.contentView)

        // 返回 / 标题 / 选择设备
        self.backBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.backBtn.setTitle("Back", for: .normal)
        self.backBtn.setTitleColor(SFColor.mainBlueColor, for: .normal)
        self.backBtn.backgroundColor = .clear
        self.backBtn.addTarget(self, action: #selector(onBackBtnTouch(sender:)), for: .touchUpInside)
        self.view.addSubview(self.backBtn)

        self.titleLabel.text = "视频转换测试"
        self.titleLabel.textColor = .black
        self.titleLabel.font = UIFont.systemFont(ofSize: 16)
        self.titleLabel.textAlignment = .center
        self.titleLabel.adjustsFontSizeToFitWidth = true
        self.titleLabel.minimumScaleFactor = 0.7
        self.view.addSubview(self.titleLabel)

        self.chooseDeviceBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.chooseDeviceBtn.setTitle("Choose Device", for: .normal)
        self.chooseDeviceBtn.setTitleColor(SFColor.mainBlueColor, for: .normal)
        self.chooseDeviceBtn.backgroundColor = .clear
        self.chooseDeviceBtn.addTarget(self, action: #selector(onChooseDeviceBtnTouch(sender:)), for: .touchUpInside)
        self.view.addSubview(self.chooseDeviceBtn)

        // 目标设备
        self.deviceLabel.text = "目标设备:---"
        self.deviceLabel.textColor = SFColor.color333333
        self.deviceLabel.font = UIFont.systemFont(ofSize: 13)
        self.deviceLabel.numberOfLines = 0
        self.deviceLabel.lineBreakMode = .byCharWrapping
        self.contentView.addSubview(self.deviceLabel)

        // 选择视频 / 文件名
        self.styleActionButton(self.selectBtn, title: "SELECT VIDEO", fontSize: 13)
        self.selectBtn.addTarget(self, action: #selector(onSelectBtnTouch(sender:)), for: .touchUpInside)
        self.contentView.addSubview(self.selectBtn)

        self.fileNameLabel.text = "---"
        self.fileNameLabel.textColor = SFColor.color333333
        self.fileNameLabel.font = UIFont.systemFont(ofSize: 14)
        self.fileNameLabel.numberOfLines = 1
        self.fileNameLabel.lineBreakMode = .byTruncatingMiddle
        self.contentView.addSubview(self.fileNameLabel)

        // 输出模式 / 包含音频
        self.modeSegment.selectedSegmentIndex = 0
        self.modeSegment.selectedSegmentTintColor = SFColor.mainBlueColor
        self.modeSegment.setTitleTextAttributes([
            .foregroundColor: UIColor.white,
            .font: UIFont.systemFont(ofSize: 13)
        ], for: .selected)
        self.modeSegment.setTitleTextAttributes([
            .foregroundColor: SFColor.color333333,
            .font: UIFont.systemFont(ofSize: 13)
        ], for: .normal)
        self.modeSegment.addTarget(self, action: #selector(onModeChanged(sender:)), for: .valueChanged)
        self.contentView.addSubview(self.modeSegment)

        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 16, weight: .regular)
        self.audioButton.setImage(UIImage(systemName: "square", withConfiguration: symbolConfig), for: .normal)
        self.audioButton.setImage(UIImage(systemName: "checkmark.square.fill", withConfiguration: symbolConfig), for: .selected)
        self.audioButton.setTitle("包含音频", for: .normal)
        self.audioButton.setTitleColor(SFColor.color333333, for: .normal)
        self.audioButton.setTitleColor(.systemGray, for: .disabled)
        self.audioButton.titleLabel?.font = UIFont.systemFont(ofSize: 14)
        self.audioButton.tintColor = SFColor.mainBlueColor
        self.audioButton.isSelected = true
        self.audioButton.addTarget(self, action: #selector(onAudioBtnTouch(sender:)), for: .touchUpInside)
        self.contentView.addSubview(self.audioButton)

        // 参数面板（默认值与 Android 测试界面一致）
        self.configureParameterRow(self.parameterRow1, columns: [
            self.makeParameterColumn(title: "宽", field: self.widthField, defaultValue: "410"),
            self.makeParameterColumn(title: "高", field: self.heightField, defaultValue: "494"),
            self.makeParameterColumn(title: "条带行数", field: self.rowsField, defaultValue: "50")
        ])
        self.configureParameterRow(self.parameterRow2, columns: [
            self.makeParameterColumn(title: "帧率", field: self.fpsField, defaultValue: "28"),
            self.makeParameterColumn(title: "帧上限", field: self.framesField, defaultValue: "0"),
            self.makeParameterColumn(title: "质量", field: self.qualityField, defaultValue: "3")
        ])

        // 日志
        self.logTitleLabel.text = "日志"
        self.logTitleLabel.textColor = SFColor.color333333
        self.logTitleLabel.font = UIFont.systemFont(ofSize: 14)
        self.contentView.addSubview(self.logTitleLabel)

        self.contentView.addSubview(self.logView)

        // 进度
        self.progressLabel.text = "等待选择视频"
        self.progressLabel.textColor = SFColor.color333333
        self.progressLabel.font = UIFont.systemFont(ofSize: 13)
        self.progressLabel.numberOfLines = 0
        self.contentView.addSubview(self.progressLabel)

        self.progressIndicator.hidesWhenStopped = true
        self.progressIndicator.stopAnimating()
        self.contentView.addSubview(self.progressIndicator)

        self.progressBar.progressTintColor = SFColor.mainBlueColor
        self.progressBar.trackTintColor = .systemGray5
        self.progressBar.setProgress(0, animated: false)
        self.progressBar.layer.cornerRadius = 4
        self.progressBar.clipsToBounds = true
        self.contentView.addSubview(self.progressBar)

        // 开始转换 / 分享
        self.styleActionButton(self.startBtn, title: "开始转换", fontSize: 15)
        self.startBtn.addTarget(self, action: #selector(onStartBtnTouch(sender:)), for: .touchUpInside)
        self.contentView.addSubview(self.startBtn)

        self.styleActionButton(self.shareBtn, title: "分享", fontSize: 15)
        self.shareBtn.addTarget(self, action: #selector(onShareBtnTouch(sender:)), for: .touchUpInside)
        self.contentView.addSubview(self.shareBtn)
    }

    override func makeConstraint() {
        let statusTop = UIDevice.vg_statusBarHeight()

        self.scrollView.snp.makeConstraints { make in
            make.left.right.bottom.equalTo(self.view)
            make.top.equalTo(self.backBtn.snp.bottom).offset(5)
        }

        self.contentView.snp.makeConstraints { make in
            make.edges.equalTo(self.scrollView.contentLayoutGuide)
            make.width.equalTo(self.scrollView.frameLayoutGuide)
        }

        self.backBtn.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(statusTop)
            make.width.equalTo(60)
            make.height.equalTo(30)
        }

        self.titleLabel.snp.makeConstraints { make in
            make.centerY.equalTo(self.backBtn)
            make.centerX.equalTo(self.view)
            make.left.greaterThanOrEqualTo(self.backBtn.snp.right).offset(8)
            make.right.lessThanOrEqualTo(self.chooseDeviceBtn.snp.left).offset(-8)
        }

        self.chooseDeviceBtn.snp.makeConstraints { make in
            make.right.equalTo(-20)
            make.top.equalTo(self.backBtn)
            make.width.equalTo(130)
            make.height.equalTo(30)
        }

        self.deviceLabel.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.right.equalTo(-20)
            make.top.equalToSuperview().offset(8)
        }

        self.selectBtn.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.deviceLabel.snp.bottom).offset(8)
            make.width.equalTo(120)
            make.height.equalTo(34)
        }

        self.fileNameLabel.snp.makeConstraints { make in
            make.left.equalTo(self.selectBtn.snp.right).offset(10)
            make.right.equalTo(-20)
            make.centerY.equalTo(self.selectBtn)
        }

        self.modeSegment.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.selectBtn.snp.bottom).offset(10)
            make.height.equalTo(30)
        }

        self.audioButton.snp.makeConstraints { make in
            make.left.equalTo(self.modeSegment.snp.right).offset(16)
            make.right.lessThanOrEqualTo(-20)
            make.centerY.equalTo(self.modeSegment)
        }

        self.parameterRow1.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.right.equalTo(-20)
            make.top.equalTo(self.modeSegment.snp.bottom).offset(10)
        }

        self.parameterRow2.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.right.equalTo(-20)
            make.top.equalTo(self.parameterRow1.snp.bottom).offset(8)
        }

        self.logTitleLabel.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.parameterRow2.snp.bottom).offset(10)
        }

        self.logView.snp.makeConstraints { make in
            make.left.right.equalTo(self.contentView)
            make.top.equalTo(self.logTitleLabel.snp.bottom).offset(5)
            make.height.equalTo(190)
        }

        self.progressLabel.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.logView.snp.bottom).offset(8)
            make.right.equalTo(self.progressIndicator.snp.left).offset(-8)
        }

        self.progressIndicator.snp.makeConstraints { make in
            make.right.equalTo(-20)
            make.centerY.equalTo(self.progressLabel)
            make.width.equalTo(20)
            make.height.equalTo(20)
        }

        self.progressBar.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.right.equalTo(-20)
            make.top.equalTo(self.progressLabel.snp.bottom).offset(4)
            make.height.equalTo(8)
        }

        self.startBtn.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.progressBar.snp.bottom).offset(12)
            make.height.equalTo(42)
        }

        self.shareBtn.snp.makeConstraints { make in
            make.left.equalTo(self.startBtn.snp.right).offset(12)
            make.right.equalTo(-20)
            make.top.height.width.equalTo(self.startBtn)
            make.bottom.equalTo(self.contentView).offset(-20)
        }
    }

    // MARK: - UI helpers

    private func styleActionButton(_ button: UIButton, title: String, fontSize: CGFloat) {
        button.titleLabel?.font = UIFont.systemFont(ofSize: fontSize)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.setTitleColor(.white, for: .disabled)
        button.backgroundColor = SFColor.mainBlueColor
        button.layer.cornerRadius = 6
        button.layer.masksToBounds = true
    }

    private func configureParameterRow(_ row: UIStackView, columns: [UIStackView]) {
        row.axis = .horizontal
        row.alignment = .fill
        row.distribution = .fillEqually
        row.spacing = 8
        for column in columns {
            row.addArrangedSubview(column)
        }
        self.contentView.addSubview(row)
    }

    private func makeParameterColumn(title: String, field: UITextField, defaultValue: String) -> UIStackView {
        let label = UILabel.init()
        label.text = title
        label.textColor = SFColor.color333333
        label.font = UIFont.systemFont(ofSize: 12)
        label.textAlignment = .center

        field.text = defaultValue
        field.textColor = .black
        field.font = UIFont.systemFont(ofSize: 14)
        field.textAlignment = .center
        field.borderStyle = .roundedRect
        field.keyboardType = .numberPad
        field.autocorrectionType = .no
        field.autocapitalizationType = .none
        field.heightAnchor.constraint(equalToConstant: 34).isActive = true

        let column = UIStackView.init(arrangedSubviews: [label, field])
        column.axis = .vertical
        column.alignment = .fill
        column.spacing = 4
        return column
    }

    private func appendLog(_ message: String) {
        SFLog.i(message)
        self.logView.appendLog(message)
    }

    private func updateDeviceLabel() {
        let identifier: String
        if let targetDevIdentifier = self.targetDevIdentifier, !targetDevIdentifier.isEmpty {
            identifier = targetDevIdentifier
        } else {
            identifier = "---"
        }
        self.deviceLabel.text = "目标设备:" + identifier
    }

    private func isImageMode() -> Bool {
        return self.modeSegment.selectedSegmentIndex == 1
    }

    private func isShareableFileAvailable() -> Bool {
        guard let file = self.shareableFile else { return false }
        var isDirectory: ObjCBool = false
        let exists = FileManager.default.fileExists(atPath: file.path, isDirectory: &isDirectory)
        return exists && !isDirectory.boolValue
    }

    private func updateParameterControls() {
        let videoMode = !self.isImageMode()
        self.modeSegment.isEnabled = !self.isBusy
        if !videoMode {
            self.audioButton.isSelected = false
        }
        self.audioButton.isEnabled = !self.isBusy && videoMode
        self.framesField.isEnabled = !self.isBusy && videoMode
        self.widthField.isEnabled = !self.isBusy
        self.heightField.isEnabled = !self.isBusy
        self.rowsField.isEnabled = !self.isBusy
        self.fpsField.isEnabled = !self.isBusy
        self.qualityField.isEnabled = !self.isBusy
        self.selectBtn.isEnabled = !self.isBusy
        self.startBtn.isEnabled = !self.isBusy && self.selectedSourceURL != nil
        self.shareBtn.isEnabled = !self.isBusy && self.isShareableFileAvailable()

        let fields = [self.widthField, self.heightField, self.rowsField, self.fpsField, self.framesField, self.qualityField]
        for field in fields {
            field.alpha = field.isEnabled ? 1.0 : 0.5
        }
        self.audioButton.alpha = self.audioButton.isEnabled ? 1.0 : 0.5
        self.audioButton.tintColor = self.audioButton.isEnabled ? SFColor.mainBlueColor : .systemGray

        self.selectBtn.backgroundColor = self.selectBtn.isEnabled ? SFColor.mainBlueColor : SFColor.color999999
        self.startBtn.backgroundColor = self.startBtn.isEnabled ? SFColor.mainBlueColor : SFColor.color999999
        self.shareBtn.backgroundColor = self.shareBtn.isEnabled ? SFColor.mainBlueColor : SFColor.color999999
    }

    private func setBusy(_ busy: Bool) {
        self.isBusy = busy
        self.updateParameterControls()
    }

    // MARK: - Actions

    @objc private func onBackBtnTouch(sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }

    @objc private func onChooseDeviceBtnTouch(sender: Any) {
        let searchVC = GeneralOTASearchVC.init()
        searchVC.completion = { [weak self] identifier in
            guard let self = self else { return }
            self.targetDevIdentifier = identifier
            self.updateDeviceLabel()
            self.appendLog("selected device: \(identifier)")
        }
        self.navigationController?.pushViewController(searchVC, animated: true)
    }

    @objc private func onSelectBtnTouch(sender: Any) {
        guard !self.isBusy else { return }
        let list = OTAFileListVC(nibName: "OTAFileListVC", bundle: .main)
        list.completion = { [weak self] url in
            guard let self = self, let url = url else { return }
            self.selectedSourceURL = url
            self.fileNameLabel.text = url.lastPathComponent
            self.progressBar.setProgress(0, animated: false)
            self.progressLabel.text = "等待转换"
            self.updateParameterControls()
            self.appendLog("已选择视频：\(url.lastPathComponent)")
        }
        self.navigationController?.pushViewController(list, animated: true)
    }

    @objc private func onModeChanged(sender: Any) {
        self.updateParameterControls()
    }

    @objc private func onAudioBtnTouch(sender: Any) {
        guard !self.isBusy, !self.isImageMode() else { return }
        self.audioButton.isSelected.toggle()
    }

    @objc private func onStartBtnTouch(sender: Any) {
        guard !self.isBusy, let sourceURL = self.selectedSourceURL else { return }

        self.setBusy(true)
        self.lastStage = nil
        self.progressBar.setProgress(0, animated: false)
        self.progressIndicator.startAnimating()
        self.progressLabel.text = "正在读取视频"
        let fileName = self.fileNameLabel.text ?? ""
        self.appendLog("开始转换：\(fileName)")

        // 已导入沙盒，SDK 可直接读取原文件。
        self.submitConversion(input: sourceURL)
    }

    @objc private func onShareBtnTouch(sender: Any) {
        guard !self.isBusy else { return }
        guard self.isShareableFileAvailable(), let file = self.shareableFile else {
            self.shareBtn.isEnabled = false
            self.updateParameterControls()
            self.appendLog("找不到可分享的转换文件")
            return
        }
        self.share(path: file.path)
    }

    // MARK: - Conversion

    private func submitConversion(input: URL) {
        do {
            let parameter = SFVideoParameter()
            let image = self.isImageMode()
            parameter.image = image
            parameter.audio = !image && self.audioButton.isSelected
            parameter.width = try self.readNumber(self.widthField, name: "宽", min: 1, max: 2047)
            parameter.height = try self.readNumber(self.heightField, name: "高", min: 1, max: 2047)
            parameter.rows = try self.readNumber(self.rowsField, name: "条带行数", min: 1, max: 65535)
            parameter.fps = try self.readNumber(self.fpsField, name: "帧率", min: 1, max: 1000)
            if !image {
                parameter.frames = try self.readNumber(self.framesField, name: "帧上限", min: 0, max: Int(Int32.max))
            }
            parameter.quality = try self.readNumber(self.qualityField, name: "质量", min: 2, max: 31)

            let output = self.makeOutputURL(image: image)
            self.outputFile = output
            manager.convertVideoToStripMp4(fromPath: input.path, toPath: output.path, parameter: parameter)
        } catch let error as ParameterValidationError {
            self.onComplete(false, errorCode: .invalidArgument, message: error.message)
        } catch {
            self.onComplete(false, errorCode: .conversion, message: error.localizedDescription)
        }
    }

    private func readNumber(_ field: UITextField, name: String, min: Int, max: Int) throws -> Int {
        let text = (field.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if let value = Int(text), value >= min, value <= max {
            field.textColor = .black
            return value
        }
        field.textColor = .systemRed
        throw ParameterValidationError(message: "\(name)必须是 \(min) 到 \(max) 之间的整数")
    }

    private func makeOutputURL(image: Bool) -> URL {
        let directory = URL(fileURLWithPath: FolderHelper.DocumentPath(), isDirectory: true)
            .appendingPathComponent("video2mp4", isDirectory: true)
        let suffix = image ? "_strip.sfjpg" : "_strip.mp4.bin"
        var inputName = (self.fileNameLabel.text ?? "")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "\\", with: "_")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if let dotIndex = inputName.lastIndex(of: "."), dotIndex > inputName.startIndex {
            inputName = String(inputName[..<dotIndex])
        }
        if inputName.isEmpty {
            inputName = "video"
        }
        return directory.appendingPathComponent(inputName + suffix)
    }

    private func finishConversion(success: Bool, message: String) {
        self.appendLog(message)
        self.setBusy(false)
        self.progressIndicator.stopAnimating()
        self.progressBar.setProgress(success ? 1.0 : 0.0, animated: false)
        self.progressLabel.text = success ? "转换完成" : "转换失败"
    }
}

// MARK: - SFVideoToStripMp4ManagerDelegate

extension ConvertVideoViewController: SFVideoToStripMp4ManagerDelegate {

    func onLog(_ msg: String) {
//        self.appendLog(msg)
    }

    func onProgress(_ stage: SFVideoToStripMp4Stage, current: Int64, total: Int64) {
        guard self.isBusy else { return }
        let stageName: String
        switch stage {
        case .video:
            stageName = "编码视频"
        case .audioAndMux:
            stageName = "编码音频并封装"
        case .verifyAudio:
            stageName = "校验音频和封装"
        @unknown default:
            return
        }

        if self.lastStage != stage {
            self.lastStage = stage
            self.appendLog(stageName)
        }

        if total <= 0 {
            self.progressIndicator.startAnimating()
            self.progressLabel.text = "\(stageName)：\(current) 帧"
        } else {
            self.progressIndicator.stopAnimating()
            let percent = min(100.0, Double(current) * 100.0 / Double(total))
            self.progressBar.setProgress(Float(percent / 100.0), animated: false)
            self.progressLabel.text = "\(stageName)：\(current) / \(total) 帧"
        }
    }

    func onComplete(_ success: Bool, errorCode: SFVideoToStripMp4ErrorCode, message: String?) {
        let outputPath = self.outputFile?.path ?? ""
        if success {
            self.shareableFile = self.outputFile
        }
        let resultMessage: String
        if success {
            resultMessage = "转换成功：\(outputPath)"
        } else {
            resultMessage = "转换失败（错误码 \(errorCode.rawValue)）：\(message ?? "")"
        }
        self.finishConversion(success: success, message: resultMessage)
    }
}
