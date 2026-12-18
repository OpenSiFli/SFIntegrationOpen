//
//  SFCaputureButton.swift
//  SFIntegration
//
//  Created by congqiang on 2026/7/16.
//

import UIKit

class SFCaputureButton: UIButton {
    
    // MARK: - 按钮外观状态枚举
    enum ButtonAppearance {
        case photo          // 拍照按钮外观（白色背景 + 黑色圆圈）
        case record         // 录制按钮外观（白色背景 + 红色实心圆），点击后开始录制
        case stopRecord     // 停止录制按钮外观（白色背景 + 红色正方形），点击后停止录制
    }
    
    // MARK: - 属性
    private var currentAppearance: ButtonAppearance = .photo
    
    // 绘制参数
    private let circlePadding: CGFloat = 4
    private let borderWidth: CGFloat = 2
    private let photoCircleColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0) // #333333
    private let recordFillColor = UIColor(red: 0.824, green: 0.173, blue: 0.173, alpha: 1.0) // #D22C2C
    private var bgColor = UIColor.white
    
    // MARK: - 初始化
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupButton()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupButton()
    }
    
    private func setupButton() {
        self.backgroundColor = .clear
        self.clipsToBounds = false
        self.addTarget(self, action: #selector(buttonTapped), for: .touchUpInside)
    }
    
    // MARK: - 更新外观方法
    
    /// 更新为拍照按钮外观
    public func updateUIForPhoto() {
        currentAppearance = .photo
        self.bgColor = .white;
        setNeedsDisplay()
    }
    
    /// 更新为录制按钮外观（点击后开始录制）
    public func updateUIForRecord() {
        currentAppearance = .record
        self.bgColor = .white;
        setNeedsDisplay()
    }
    
    /// 更新为停止录制按钮外观（点击后停止录制）
    public func updateUIForStopRecord() {
        currentAppearance = .stopRecord
        self.bgColor = .clear;
        setNeedsDisplay()
    }
    
    // MARK: - 按钮点击
    @objc private func buttonTapped() {
        // 按钮点击事件由外部处理
        // 这里只负责触发点击事件
    }
    
    // MARK: - 绘制
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        let centerX = rect.width / 2
        let centerY = rect.height / 2
        let radius = min(rect.width, rect.height) / 2
        let innerRadius = radius - circlePadding
        
        // 1. 绘制白色圆形背景（外圈）
        context.setFillColor(self.bgColor.cgColor)
        context.addArc(center: CGPoint(x: centerX, y: centerY), radius: radius, startAngle: 0, endAngle: CGFloat.pi * 2, clockwise: true)
        context.fillPath()
        
        // 2. 绘制外圈边框（增加视觉层次）
        context.setStrokeColor(UIColor.lightGray.withAlphaComponent(0.3).cgColor)
        context.setLineWidth(1.0)
        context.addArc(center: CGPoint(x: centerX, y: centerY), radius: radius, startAngle: 0, endAngle: CGFloat.pi * 2, clockwise: true)
        context.strokePath()
        
        // 3. 根据外观状态绘制内部元素
        switch currentAppearance {
        case .photo:
            drawPhotoAppearance(context: context, centerX: centerX, centerY: centerY, innerRadius: innerRadius)
        case .record:
            drawRecordAppearance(context: context, centerX: centerX, centerY: centerY, innerRadius: innerRadius)
        case .stopRecord:
            drawStopRecordAppearance(context: context, centerX: centerX, centerY: centerY, innerRadius: innerRadius)
        }
    }
    
    // MARK: - 各外观绘制方法
    
    /// 拍照外观：黑色圆圈（描边）
    private func drawPhotoAppearance(context: CGContext, centerX: CGFloat, centerY: CGFloat, innerRadius: CGFloat) {
        context.setStrokeColor(photoCircleColor.cgColor)
        context.setLineWidth(2.0)
        context.addArc(center: CGPoint(x: centerX, y: centerY), radius: innerRadius, startAngle: 0, endAngle: CGFloat.pi * 2, clockwise: true)
        context.strokePath()
    }
    
    /// 录制外观：红色实心圆（点击后开始录制）
    private func drawRecordAppearance(context: CGContext, centerX: CGFloat, centerY: CGFloat, innerRadius: CGFloat) {
        context.setFillColor(recordFillColor.cgColor)
        context.addArc(center: CGPoint(x: centerX, y: centerY), radius: innerRadius, startAngle: 0, endAngle: CGFloat.pi * 2, clockwise: true)
        context.fillPath()
    }
    
    /// 停止录制外观：红色正方形（点击后停止录制）
    private func drawStopRecordAppearance(context: CGContext, centerX: CGFloat, centerY: CGFloat, innerRadius: CGFloat) {
        
        // 1. 绘制外部圆环（描边）
        context.saveGState()
        context.setShouldAntialias(true)                // 开启抗锯齿
        context.setStrokeColor(recordFillColor.cgColor)
        context.setLineWidth(3)                        // 宽度 6 点
        // 圆心 (centerX, centerY)，半径 innerRadius
        let circleRect = CGRect(
            x: centerX - innerRadius,
            y: centerY - innerRadius,
            width: innerRadius * 2,
            height: innerRadius * 2
        )
        context.strokeEllipse(in: circleRect)          // 描边椭圆（圆）
        context.restoreGState()
        
        // 2. 绘制内部正方形（填充）
        let squareSize = innerRadius                   // 边长 = innerRadius
        let originX = centerX - squareSize / 2
        let originY = centerY - squareSize / 2
        let rect = CGRect(x: originX, y: originY, width: squareSize, height: squareSize)
        context.setFillColor(recordFillColor.cgColor)
        context.fill(rect)
    }
    
    // MARK: - 辅助方法
    
    /// 获取当前外观状态
    public func getCurrentAppearance() -> ButtonAppearance {
        return currentAppearance
    }
}

// MARK: - 扩展：便捷使用
extension SFCaputureButton {
    
    /// 根据相机状态更新按钮外观
    public func updateWithCameraStatus(isRecording: Bool) {
        if isRecording {
            // 正在录制 → 显示"停止录制"按钮
            updateUIForStopRecord()
        } else {
            // 未录制 → 显示"录制"按钮
            updateUIForRecord()
        }
    }
    
    /// 根据相机模式和状态更新按钮外观
    public func updateWithCameraMode(mode: CameraMode, status: CameraStatus) {
        switch status {
        case .recording, .timeLapseRecording:
            // 录制中 → 显示"停止录制"按钮
            updateUIForStopRecord()
        case .capturing:
            // 拍照中 → 显示"拍照"按钮（或禁用状态）
            updateUIForPhoto()
        case .previewing, .idle:
            // 预览或空闲状态 → 根据模式决定
            if mode == .video || mode == .timeLapse {
                // 视频或延时摄影模式，显示"录制"按钮
                updateUIForRecord()
            } else {
                // 照片、人像、夜景模式，显示"拍照"按钮
                updateUIForPhoto()
            }
        }
    }
}
