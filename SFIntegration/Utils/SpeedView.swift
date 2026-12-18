import Foundation

class SpeedPoint {
    var timestamp: TimeInterval
    var completeBytes: Int64
    
    init(timestamp: TimeInterval = Date().timeIntervalSince1970, completeBytes: Int64 = 0) {
        self.timestamp = timestamp
        self.completeBytes = completeBytes
    }
}

class SpeedView {
//    private var firstPoint: SpeedPoint?
//    private var lastPoint: SpeedPoint?
    private var speedPoints: [SpeedPoint] = [] // 用于瞬时速度计算
    private var avgSpeedPoints: [SpeedPoint] = [] // 新增：用于平均速度计算
    private let timeWindow: TimeInterval = 5.0 // 瞬时速度时间窗口
    private let avgTimeWindow: TimeInterval = 60.0 // 新增：平均速度时间窗口
    private let maxPoints: Int = 100
    
    private(set) var currentSpeed: Double = 0.0
    private(set) var averageSpeed: Double = 0.0
    
    func viewSpeedByCompleteBytes(_ completeBytes: Int64) {
        let timeNow = timeNow()
        let newPoint = SpeedPoint(timestamp: timeNow, completeBytes: completeBytes)
        
        // 初始化第一个点
//        if firstPoint == nil && completeBytes > 0 {
//            firstPoint = newPoint
//            lastPoint = newPoint
//            return
//        }
//        
//        lastPoint = newPoint
        
        // 维护瞬时速度时间窗口内的数据点
        speedPoints.append(newPoint)
        while speedPoints.count > 1 && timeNow - speedPoints[0].timestamp > timeWindow {
            speedPoints.removeFirst()
        }
        
        // 维护平均速度时间窗口内的数据点
        avgSpeedPoints.append(newPoint)
        while avgSpeedPoints.count > 1 && timeNow - avgSpeedPoints[0].timestamp > avgTimeWindow {
            avgSpeedPoints.removeFirst()
        }
        
        // 计算瞬时速度
        if speedPoints.count >= 2 {
            let deltaBytes = speedPoints.last!.completeBytes - speedPoints.first!.completeBytes
            let deltaTime = timeNow - speedPoints.first!.timestamp
            currentSpeed = getKbPerSec(size: deltaBytes, time: deltaTime)
        } else {
            currentSpeed = 0
        }
        
        // 计算平均速度（使用60秒时间窗口）
        if avgSpeedPoints.count >= 2 {
            let deltaBytes = avgSpeedPoints.last!.completeBytes - avgSpeedPoints.first!.completeBytes
            let deltaTime = timeNow - avgSpeedPoints.first!.timestamp
            averageSpeed = getKbPerSec(size: deltaBytes, time: deltaTime)
        } else {
            averageSpeed = 0
        }
    }
    
    func clear() {
        speedPoints.removeAll()
        avgSpeedPoints.removeAll() // 新增：清除平均速度数据点
        currentSpeed = 0
        averageSpeed = 0
//        firstPoint = nil
//        lastPoint = nil
    }
    
    func getSpeedText() -> String {
        return String(format: "瞬时 %.1f KB/s 平均 %.1f KB/s", currentSpeed, averageSpeed)
    }
    
    func getSpeedText(currentBytes: Int64, totalBytes: Int64) -> String {
        let currentMB = Double(currentBytes) / (1024 * 1024)
        let totalMB = Double(totalBytes) / (1024 * 1024)
        return String(format: "瞬时 %.1f KB/s 平均 %.1f KB/s %.1f/%.1fMB", currentSpeed, averageSpeed, currentMB, totalMB)
    }
    
    private func getKbPerSec(size: Int64, time: TimeInterval) -> Double {
        let kb = Double(size) / 1024
        return time == 0 ? 0 : kb / time
    }
    
    private func timeNow() -> TimeInterval {
        return Date().timeIntervalSince1970
    }
}
