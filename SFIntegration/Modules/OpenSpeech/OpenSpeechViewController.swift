//
//  OpenSpeechViewController.swift
//  SFIntegration
//
//  Created by congqiang on 2026/11/20.
//

import UIKit
import SnapKit
import SifliOCore
import SifliOpusLib
import SifliOpenSpeechSDK
import SifliSpeechTransferSDK

class OpenSpeechViewController: BaseViewController {

    // MARK: - Constants

    /// 火山同声传译 API Key
    private static let apiKey = "21f9e678-69e5-4501-8edf-9dd5097b2b94"

    /// 默认目标设备 Identifier（BLE 外设 UUID）
    private static let defaultTargetIdentifier = ""

    /// Socket Client 模式默认地址
    private static let defaultIP = "192.168.48.1"
    private static let defaultPort: UInt16 = 2025

    // MARK: - Controls

    private lazy var scrollView = UIScrollView.init()
    private lazy var contentView = UIView.init()

    /// 标题
    private lazy var titleLabel = UILabel.init()

    /// 返回 / 选择设备
    private lazy var backBtn = UIButton.init(type: .system)
    private lazy var chooseDeviceBtn = UIButton.init(type: .system)

    /// 目标设备显示
    private lazy var macLabel = UILabel.init()

    /// 同声传译配置
    private lazy var sourceLanguageLabel = UILabel.init()
    private lazy var targetLanguageLabel = UILabel.init()
    private lazy var sourceLanguageField = UITextField.init()
    private lazy var targetLanguageField = UITextField.init()

    /// 测试模式
    private lazy var modeSegment = UISegmentedControl.init(items: ["本地测试", "板子测试"])

    /// 状态显示
    private lazy var statusLabel = UILabel.init()

    /// 话筒音量进度条
    private lazy var progressBar: SFProgressBar = SFProgressBar.init(frame: CGRect())

    /// 按钮行
    private lazy var startBtn = UIButton.init(type: .system)
    private lazy var stopBtn = UIButton.init(type: .system)

    /// 上下行速度
    private lazy var upSpeedLabel = UILabel.init()
    private lazy var downSpeedLabel = UILabel.init()

    /// 服务器返回文本
    private lazy var resultTitleLabel = UILabel.init()
    private lazy var resultTextView = UITextView.init()

    /// 日志
    private lazy var logTitleLabel = UILabel.init()
    private lazy var logView: SFLogView = SFLogView.init(frame: CGRect())

    // MARK: - Business

    /// 目标蓝牙外设 Identifier（UUID），对应 Android 的 targetMac
    private var targetIdentifier = OpenSpeechViewController.defaultTargetIdentifier

    /// 传输方式，与 Android 默认值一致
    private var transMode: SFTransmissionMode = .ble

    /// 测试模式，默认板子测试
    private var testMode: SFSpeechTestMode = .board

    private let openSpeechManager = SifliOpenSpeechManager.shared
    private let transferManager = SFSpeechTransferManager.shared()

    private lazy var audioRecorder = SFAudioRecorder()
    private lazy var audioPlayer = SFAudioPlayer()

    /// raw Opus packet -> PCM
    private lazy var opusDecoder = SifliOpusDecoder(sampleRate: 16000, channels: 1)

    /// PCM -> raw Opus packet
    private lazy var opusEncoder = SifliOpusEncoder(sampleRate: 16000, channels: 1)

    /// Ogg Opus 流式解封装
    private lazy var oggStreamDecoder = SifliOggDecoder()

    /// PCM 60ms 帧累积器
    private lazy var pcm60Buffer = SFPcmBuffer()

    /// 板子下发的会话配置
    private var speechConfig: SFSpeechConfig?

    /// 译文累积
    private var textBuffer = ""

    private let upSpeedView = SpeedView()
    private let downSpeedView = SpeedView()

    private var isRecordAuthed = false

    /// 防止 Socket Server 连入回调重复触发
    private var isStartingTransfer = false

    // MARK: - Life cycle

    override func viewDidLoad() {
        super.viewDidLoad()

        self.initBusiness()
        self.checkPermission()

        self.upSpeedView.clear()
        self.downSpeedView.clear()

        self.appendLog("init done, targetIdentifier=\(self.targetIdentifier)")
        self.appendLog("transMode = socket server")
    }

    deinit {
        self.audioRecorder.release()
        self.audioPlayer.stop()
        self.opusDecoder?.close()
        self.opusEncoder?.close()
        self.transferManager.stop()
        self.openSpeechManager.release()
    }

    // MARK: - Setup

    private func initBusiness() {
        self.openSpeechManager.delegate = self
        self.openSpeechManager.setApiKey(OpenSpeechViewController.apiKey)
        self.openSpeechManager.setLanguages(
            sourceLang: self.sourceLanguageField.text ?? "zh",
            targetLang: self.targetLanguageField.text ?? "en"
        )

        self.audioRecorder.callback = self

        self.transferManager.delegate = self
        self.transferManager.initSdk(with: self.transMode)

        self.updateBtnState(Int(SFBleShellStatus.none.rawValue))
    }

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

        self.titleLabel.text = "OpenSpeech Test"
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
        self.macLabel.text = "目标设备:" + self.targetIdentifier
        self.macLabel.textColor = SFColor.color333333
        self.macLabel.font = UIFont.systemFont(ofSize: 15)
        self.contentView.addSubview(self.macLabel)

        // 源语言 / 目标语言
        self.sourceLanguageLabel.text = "源语言:"
        self.sourceLanguageLabel.textColor = SFColor.color333333
        self.sourceLanguageLabel.font = UIFont.systemFont(ofSize: 14)
        self.contentView.addSubview(self.sourceLanguageLabel)

        self.sourceLanguageField.text = "zh"
        self.sourceLanguageField.textColor = .black
        self.sourceLanguageField.font = UIFont.systemFont(ofSize: 14)
        self.sourceLanguageField.textAlignment = .center
        self.sourceLanguageField.borderStyle = .roundedRect
        self.sourceLanguageField.autocapitalizationType = .none
        self.sourceLanguageField.autocorrectionType = .no
        self.sourceLanguageField.returnKeyType = .done
        self.sourceLanguageField.delegate = self
        self.contentView.addSubview(self.sourceLanguageField)

        self.targetLanguageLabel.text = "目标语言:"
        self.targetLanguageLabel.textColor = SFColor.color333333
        self.targetLanguageLabel.font = UIFont.systemFont(ofSize: 14)
        self.contentView.addSubview(self.targetLanguageLabel)

        self.targetLanguageField.text = "en"
        self.targetLanguageField.textColor = .black
        self.targetLanguageField.font = UIFont.systemFont(ofSize: 14)
        self.targetLanguageField.textAlignment = .center
        self.targetLanguageField.borderStyle = .roundedRect
        self.targetLanguageField.autocapitalizationType = .none
        self.targetLanguageField.autocorrectionType = .no
        self.targetLanguageField.returnKeyType = .done
        self.targetLanguageField.delegate = self
        self.contentView.addSubview(self.targetLanguageField)

        // 测试模式
        self.modeSegment.selectedSegmentIndex = 1
        self.modeSegment.tintColor = SFColor.mainBlueColor
        self.contentView.addSubview(self.modeSegment)

        // 状态
        self.statusLabel.text = "Status: idle"
        self.statusLabel.textColor = SFColor.color333333
        self.statusLabel.font = UIFont.systemFont(ofSize: 14)
        self.contentView.addSubview(self.statusLabel)

        // 话筒音量
        self.progressBar.setDesc("Mic")
        self.progressBar.setProgress(0)
        self.contentView.addSubview(self.progressBar)

        // 开始 / 停止
        self.startBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.startBtn.setTitle("开始", for: .normal)
        self.startBtn.setTitleColor(.white, for: .normal)
        self.startBtn.backgroundColor = SFColor.mainBlueColor
        self.startBtn.addTarget(self, action: #selector(onStartBtnTouch(sender:)), for: .touchUpInside)
        self.contentView.addSubview(self.startBtn)

        self.stopBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        self.stopBtn.setTitle("停止", for: .normal)
        self.stopBtn.setTitleColor(.white, for: .normal)
        self.stopBtn.backgroundColor = SFColor.mainBlueColor
        self.stopBtn.addTarget(self, action: #selector(onStopBtnTouch(sender:)), for: .touchUpInside)
        self.contentView.addSubview(self.stopBtn)

        // 上行 / 下行
        self.upSpeedLabel.text = "上行:"
        self.upSpeedLabel.textColor = SFColor.color333333
        self.upSpeedLabel.font = UIFont.systemFont(ofSize: 14)
        self.contentView.addSubview(self.upSpeedLabel)

        self.downSpeedLabel.text = "下行:"
        self.downSpeedLabel.textColor = SFColor.color333333
        self.downSpeedLabel.font = UIFont.systemFont(ofSize: 14)
        self.contentView.addSubview(self.downSpeedLabel)

        // 服务器返回文本
        self.resultTitleLabel.text = "Result Text"
        self.resultTitleLabel.textColor = SFColor.color333333
        self.resultTitleLabel.font = UIFont.systemFont(ofSize: 14)
        self.contentView.addSubview(self.resultTitleLabel)

        self.resultTextView.text = "--text--"
        self.resultTextView.textColor = .white
        self.resultTextView.backgroundColor = .black
        self.resultTextView.font = UIFont.systemFont(ofSize: 12)
        self.resultTextView.isEditable = false
        self.resultTextView.isSelectable = true
        self.resultTextView.textContainerInset = UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)
        self.resultTextView.isScrollEnabled = true
        self.contentView.addSubview(self.resultTextView)

        // 日志
        self.logTitleLabel.text = "Log"
        self.logTitleLabel.textColor = SFColor.color333333
        self.logTitleLabel.font = UIFont.systemFont(ofSize: 14)
        self.contentView.addSubview(self.logTitleLabel)

        self.contentView.addSubview(self.logView)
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

        self.macLabel.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.right.equalTo(-20)
            make.top.equalToSuperview().offset(8)
        }

        self.sourceLanguageLabel.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.macLabel.snp.bottom).offset(8)
            make.centerY.equalTo(self.sourceLanguageField)
        }

        self.sourceLanguageField.snp.makeConstraints { make in
            make.left.equalTo(self.sourceLanguageLabel.snp.right).offset(5)
            make.top.equalTo(self.macLabel.snp.bottom).offset(8)
            make.width.equalTo(50)
            make.height.equalTo(40)
        }

        self.targetLanguageLabel.snp.makeConstraints { make in
            make.left.equalTo(self.sourceLanguageField.snp.right).offset(15)
            make.centerY.equalTo(self.sourceLanguageField)
        }

        self.targetLanguageField.snp.makeConstraints { make in
            make.left.equalTo(self.targetLanguageLabel.snp.right).offset(5)
            make.centerY.equalTo(self.sourceLanguageField)
            make.width.equalTo(50)
            make.height.equalTo(40)
        }

        self.modeSegment.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.sourceLanguageField.snp.bottom).offset(5)
            make.height.equalTo(32)
        }

        self.statusLabel.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.right.equalTo(-20)
            make.top.equalTo(self.modeSegment.snp.bottom).offset(5)
        }

        self.progressBar.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.right.equalTo(-20)
            make.top.equalTo(self.statusLabel.snp.bottom).offset(10)
            make.height.equalTo(40)
        }

        self.startBtn.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.progressBar.snp.bottom).offset(10)
            make.height.equalTo(40)
        }

        self.stopBtn.snp.makeConstraints { make in
            make.left.equalTo(self.startBtn.snp.right).offset(20)
            make.right.equalTo(-20)
            make.top.equalTo(self.startBtn)
            make.height.equalTo(self.startBtn)
            make.width.equalTo(self.startBtn)
        }

        self.upSpeedLabel.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.startBtn.snp.bottom).offset(10)
        }

        self.downSpeedLabel.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.upSpeedLabel.snp.bottom).offset(10)
        }

        self.resultTitleLabel.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.downSpeedLabel.snp.bottom).offset(10)
        }

        self.resultTextView.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.right.equalTo(-20)
            make.top.equalTo(self.resultTitleLabel.snp.bottom).offset(4)
            make.height.equalTo(150)
        }

        self.logTitleLabel.snp.makeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(self.resultTextView.snp.bottom).offset(10)
        }

        self.logView.snp.makeConstraints { make in
            make.left.right.equalTo(self.contentView)
            make.top.equalTo(self.logTitleLabel.snp.bottom).offset(5)
            make.height.equalTo(150)
            make.bottom.equalTo(self.contentView).offset(-10)
        }
    }

    // MARK: - Permission

    private func checkPermission() {
        self.isRecordAuthed = SFAudioRecorder.isRecordPermissionGranted
        if !self.isRecordAuthed {
            SFAudioRecorder.requestRecordPermission { [weak self] granted in
                DispatchQueue.main.async {
                    guard let self = self else { return }
                    self.isRecordAuthed = granted
                    if !granted {
                        SFLog.i("RECORD_AUDIO denied")
                    }
                }
            }
        }
    }

    // MARK: - Actions

    @objc private func onBackBtnTouch(sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }

    @objc private func onChooseDeviceBtnTouch(sender: Any) {
        let searchVC = GeneralOTASearchVC.init()
        searchVC.completion = { [weak self] identifier in
            guard let self = self else { return }
            self.targetIdentifier = identifier
            self.macLabel.text = "目标设备:" + identifier
            self.appendLog("selected device: \(identifier)")
        }
        self.navigationController?.pushViewController(searchVC, animated: true)
    }

    @objc private func onStartBtnTouch(sender: Any) {
        if !self.isRecordAuthed {
            // 弹窗申请，结果在回调里更新；本次不启动会话
            self.checkPermission()
            return
        }

        self.appendLog("start clicked")
        self.upSpeedView.clear()
        self.downSpeedView.clear()
        self.updateSpeedDisplay()

        // 使用界面配置
        let sourceLang = self.sourceLanguageField.text ?? ""
        let targetLang = self.targetLanguageField.text ?? ""
        self.openSpeechManager.setLanguages(sourceLang: sourceLang, targetLang: targetLang)

        self.testMode = self.modeSegment.selectedSegmentIndex == 0 ? .local : .board

        self.updateStatus("connecting...")

        if self.testMode == .local {
            _ = self.openSpeechManager.startSession()
            _ = self.audioRecorder.startRecord()
            self.audioPlayer.start()
            self.updateBtnState(Int(SFBleShellStatus.moduleWorking.rawValue))
        } else {
            if self.transMode == .socketServer {
                self.transferManager.startTcpListen(OpenSpeechViewController.defaultPort)
            } else {
                self.startTransfer()
            }
        }
    }

    @objc private func onStopBtnTouch(sender: Any) {
        self.appendLog("stop clicked")

        self.updateStatus("idle")
        self.progressBar.setProgress(0)

        self.audioRecorder.stopRecord()
        self.openSpeechManager.finishSession()
        self.transferManager.stop()
        self.audioPlayer.stop()

        self.isStartingTransfer = false
        self.updateBtnState(Int(SFBleShellStatus.none.rawValue))
    }

    /// 根据传输方式启动数据传输
    private func startTransfer() {
        if self.transMode == .socketServer {
            self.transferManager.startAsSocketServer()
        } else if self.transMode == .ble {
            guard !self.targetIdentifier.isEmpty else {
                SVProgressHUD.showInfo(withStatus: "请先选择设备")
                return
            }
            self.transferManager.start(withIdentifer: self.targetIdentifier)
        } else if self.transMode == .socketClient {
            self.transferManager.start(
                withIP: OpenSpeechViewController.defaultIP,
                port: OpenSpeechViewController.defaultPort
            )
        }
    }

    /// Socket Server 模式下，等客户端连入并稳定后再启动传输模块
    private func scheduleStartTransfer() {
        guard !self.isStartingTransfer else { return }
        self.isStartingTransfer = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }
            self.isStartingTransfer = false

            guard !self.transferManager.isBusy() else { return }
            self.startTransfer()
        }
    }

    // MARK: - UI helpers

    /// 更新状态栏文本
    private func updateStatus(_ status: String) {
        self.statusLabel.text = "Status: \(status)"
    }

    /// 追加日志
    private func appendLog(_ log: String) {
        SFLog.i(log)
        self.logView.appendLog(log)
    }

    /// 根据传输状态刷新按钮可用性
    private func updateBtnState(_ status: Int) {
        guard let state = SFBleShellStatus(rawValue: UInt(max(0, status))) else { return }

        if state == .none {
            self.startBtn.isEnabled = true
            self.stopBtn.isEnabled = false
        } else if self.isWorkingStatus(status) {
            self.startBtn.isEnabled = false
            self.stopBtn.isEnabled = true
        }
    }

    /// iOS Socket Server 在客户端连入时上报 socketClientConnected，
    /// 握手完成后上报 moduleWorking，两者都表示可以开始传输。
    private func isWorkingStatus(_ status: Int) -> Bool {
        return status == Int(SFBleShellStatus.moduleWorking.rawValue)
            || status == Int(SFBleShellStatus.socketClientConnected.rawValue)
    }

    private func updateSpeedDisplay() {
        self.upSpeedLabel.text = "上行: " + self.upSpeedView.getSpeedText()
        self.downSpeedLabel.text = "下行: " + self.downSpeedView.getSpeedText()
    }

    private func appendTranslationText(_ text: String) {
        self.textBuffer.append(text)
        self.resultTextView.text = self.textBuffer

        if self.textBuffer.count > 300 {
            self.textBuffer = ""
        }
    }

    // MARK: - TTS

    /// 本地测试：直接解码播放
    private func playLocal(audioData: Data, eventCode: Int) {
        if eventCode == SFSpeechResponseEvent.ttsSentenceStart.rawValue {
            self.oggStreamDecoder.reset()
            self.pcm60Buffer.reset()
            return
        }

        if eventCode == SFSpeechResponseEvent.ttsResponse.rawValue, !audioData.isEmpty {
            self.processOpusPacketsForPlay(self.oggStreamDecoder.feed(audioData))
            return
        }

        if eventCode == SFSpeechResponseEvent.ttsSentenceEnd.rawValue {
            // 处理流式解析器可能残留的 packet
            self.processOpusPacketsForPlay(self.oggStreamDecoder.finish())

            // 处理 PCM 累积器里不足 60ms 的残余
            let remain = self.pcm60Buffer.finish()
            if !remain.isEmpty {
                self.audioPlayer.write(remain)
            }
        }
    }

    private func processOpusPacketsForPlay(_ packets: [Data]?) {
        guard let packets = packets else { return }
        for opus in packets {
            guard let pcm = self.opusDecoder?.decode(opus) else { continue }
            self.audioPlayer.write(pcm)
        }
    }

    /// 板子测试：解码后重新编码为 60ms 帧，通过 transferManager 下发
    private func processOpusPackets(_ packets: [Data]?) {
        if packets != nil{
            SFLog.i("processOpusPackets \(packets!.count)")
        }
        guard let packets = packets else {
            SFLog.i("processOpusPackets is null")
            return
        }
        for opus in packets {
            guard let pcm = self.opusDecoder?.decode(opus) else { continue }
            let frames = self.pcm60Buffer.feed(pcm)
            for frame in frames {
                self.sendEncodedPcm(frame)
            }
        }
    }

    private func sendEncodedPcm(_ pcm: Data) {
        guard let opus = self.opusEncoder?.encode(pcm) else { return }
        let rsp = SFSpeechResponse(
            eventCode: SFSpeechResponseEvent.ttsResponse.rawValue,
            audioData: opus
        )
        self.transferManager.send(rsp)
    }
}

// MARK: - UITextFieldDelegate

extension OpenSpeechViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

// MARK: - SifliOpenSpeechManagerDelegate

extension OpenSpeechViewController: SifliOpenSpeechManagerDelegate {

    func onSessionStarted(_ sessionId: String) {
        self.appendLog("onSessionStarted \(sessionId)")
        self.transferManager.sendSessionStarted()
    }

    func onSourceText(_ text: String, eventCode: Int) {
        SFLog.i("onSourceText \(text),\(eventCode)")

        guard let config = self.speechConfig else {
            SFLog.w(m_: "speechConfig is null")
            return
        }

        if config.needDownSourceText() {
            let rsp = SFSpeechResponse(eventCode: eventCode, text: text)
            self.transferManager.send(rsp)
        }
    }

    func onTranslationText(_ text: String, eventCode: Int) {
        SFLog.i("onTranslationText \(text),\(eventCode)")

        self.appendTranslationText(text)

        guard let config = self.speechConfig else {
            SFLog.w(m_: "speechConfig is null")
            return
        }

        if config.needDownTargetText() {
            let rsp = SFSpeechResponse(eventCode: eventCode, text: text)
            self.transferManager.send(rsp)
        }
    }

    func onTtsAudio(_ audioData: Data, eventCode: Int) {
        SFLog.i("onTtsAudio \(eventCode) data len=\(audioData.count)")

        if self.testMode == .local {
            self.playLocal(audioData: audioData, eventCode: eventCode)
            return
        }

        guard let config = self.speechConfig else { return }
        if !config.needDownTTSAudio() { return }

        if eventCode == SFSpeechResponseEvent.ttsSentenceStart.rawValue {
            self.oggStreamDecoder.reset()
            self.pcm60Buffer.reset()
            return
        }

        if eventCode == SFSpeechResponseEvent.ttsResponse.rawValue, !audioData.isEmpty {
            self.processOpusPackets(self.oggStreamDecoder.feed(audioData))
            return
        }

        if eventCode == SFSpeechResponseEvent.ttsSentenceEnd.rawValue {
            // 处理流式解析器可能残留的 packet
            self.processOpusPackets(self.oggStreamDecoder.finish())

            // 处理 PCM 累积器里不足 60ms 的残余
            let remain = self.pcm60Buffer.finish()
            if !remain.isEmpty {
                self.sendEncodedPcm(remain)
            }

            self.transferManager.send(
                SFSpeechResponse(eventCode: SFSpeechResponseEvent.ttsSentenceEnd.rawValue)
            )
        }
    }

    func onSessionFinished() {
        self.appendLog("onSessionFinished")
    }

    func onError(_ errorCode: Int, message: String) {
        SFLog.e("onError \(errorCode),\(message)")
        SVProgressHUD.showError(withStatus: message)

        let rsp = SFSpeechResponse(eventCode: SFSpeechResponseEvent.sessionFailed.rawValue)
        rsp.message = message
        self.transferManager.send(rsp)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.transferManager.stop()
        }
    }

    func onLog(_ log: String) {
        SFLog.i("onLog:\(log)")
    }
}

// MARK: - ISFAudioRecorderCallback

extension OpenSpeechViewController: ISFAudioRecorderCallback {

    func onPcmData(_ pcm: Data, offset: Int, length: Int) {
        guard self.testMode == .local else { return }

        let start = max(0, offset)
        let end = min(pcm.count, start + max(0, length))
        guard start < end else { return }

        if start == 0 && end == pcm.count {
            self.openSpeechManager.pushPcm(pcm)
        } else {
            self.openSpeechManager.pushPcm(pcm.subdata(in: start..<end))
        }
    }

    func onVolume(_ volume: Int) {
        self.progressBar.setProgress(Float(volume) / 100.0)
    }

    func onRecordError(_ code: Int, message: String) {
        SFLog.i("onRecordError \(code),\(message)")
    }
}

// MARK: - ISFSpeechTransferManagerCallback

extension OpenSpeechViewController: ISFSpeechTransferManagerCallback {

    func onManagerStatusChanged(_ status: NSInteger) {
        SFLog.i("onManagerStatusChanged \(status)")

        if self.transMode == .socketServer {
            if !self.transferManager.isBusy(),
               self.isWorkingStatus(status) {
                self.scheduleStartTransfer()
            }
        }

        if self.isWorkingStatus(status) {
            self.updateStatus("working")
        }

        self.updateBtnState(status)
    }

    func onComplete(_ success: Bool, error: SFCoreError?) {
        SFLog.i("onComplete \(success),\(error?.errInfo ?? "")")
    }

    func onStartSessionRequest(_ request: StartSessionRequest) {
        let config = request.config
        self.speechConfig = config

        SFLog.i("onStartSessionRequest \(config.descriptionText())")
        self.appendLog("onStartSessionRequest \(config.descriptionText())")

        self.openSpeechManager.setLanguages(
            sourceLang: config.sourceLang,
            targetLang: config.targetLang
        )
        _ = self.openSpeechManager.startSession()
    }

    func onUpdateConfigRequest(_ request: UpdateConfigRequest) {
        SFLog.i("onUpdateConfigRequest")
    }

    func onAudioTaskRequest(_ request: AudioTaskRequest) {
        SFLog.i("onAudioTaskRequest")

        guard let audioData = request.audioData else { return }
        guard let pcm = self.opusDecoder?.decode(audioData) else { return }

        self.openSpeechManager.pushPcm(pcm)
    }

    func onFinishSessionRequest(_ request: FinishSessionRequest) {
        SFLog.i("onFinishSessionRequest")
    }

    func onProgress(withUpBytes upBytes: Int, downBytes: Int) {
        SFLog.i("onProgress up=\(upBytes) down=\(downBytes)")
        self.upSpeedView.viewSpeedByCompleteBytes(Int64(upBytes))
        self.downSpeedView.viewSpeedByCompleteBytes(Int64(downBytes))

        self.updateSpeedDisplay()
    }
}
