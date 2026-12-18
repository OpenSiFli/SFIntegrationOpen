import Foundation

enum BLECmdName:String {
    case SetUnits           = "设置单位\n(1,1)"
    case SetUserInfo        = "设置用户信息\n(1,2)"
    case SetAlarms          = "设置闹钟\n(1,3)"
    case SetSedentary       = "设置久坐提醒\n(1,4)"
    case SetDrink           = "设置喝水提醒\n(1,5)"
    case SetGesture         = "设置抬手亮屏\n(1,6)"
    case SetSystem          = "设置系统\n(1,7)"
    case SetDoNotDisturb    = "设置勿扰\n(1,8)"
    case SetHRWarning       = "设置心率预警\n(1,9)"
    case SetAutoHR          = "设置自动心率\n(1,10)"
    case SetGoal            = "设置目标\n(1,11)"
    case SetTime            = "设置时间\n(1,12)"
    case SetSleepPeriod     = "设置睡眠时段\n(1,13)"
    case SetTodyWeather     = "设置当天天气\n(1,14)"
    case SetWeekWeather     = "设置一周天气\n(1,15)"
    case SetTimeZone        = "设置时区\n(1,16)"

    case GetVersionProtocol = "获取协议版本\n(2,1)"
    case GetBattery         = "获取电量\n(2,2)"
    case GetDevInfo         = "获取设备信息\n(2,3)"
    case GetProductInfo     = "获取产品信息\n(2,16)"
    case GetHistoryHR       = "获取历史心率\n(2,4)"
    case GetHistorySleep    = "获取历史睡眠\n(2,5)"
    case GetHistorySport    = "获取历史运动\n(2,6)"
    case GetHisotryStep     = "获取历史步数\n(2,7)"
    case GetCallRecord      = "获取通话记录\n(2,8)"
    case GetDailyHR         = "获取当天心率\n(2,9)"
    case GetDailySport      = "获取当天运动\n(2,10)"
    case GetDailyStep       = "获取当天步数\n(2,11)"
    case GetAlarms          = "获取闹钟\n(2,12)"
//    case GetTodayHR         = "获取当天心率\n(2,9)"
//    case GetTodaySport      = "获取当天运动\n(2,10)"
//    case GetTodayStep       = "获取当天步数\n(2,11)"
    
    case ControlFindDev     = "查找设备\n(5,1)"
}


enum BLEEvent:String{
    case BleDisconnect = "BleDisconnect"
}
