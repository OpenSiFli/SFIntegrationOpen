import UIKit

class SFMainNavGroup: NSObject {
    public var name: String
    public var items: [SFMainNavItem]      // ← 这就是容器

    init(name: String, items: [SFMainNavItem] = []) {
        self.name = name
        self.items = items
        super.init()                        // 继承 NSObject 必须调用
    }
}
