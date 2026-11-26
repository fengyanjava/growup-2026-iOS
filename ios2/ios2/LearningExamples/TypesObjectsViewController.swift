import UIKit

private protocol StudyDescribing {
    var name: String { get }
    func summary() -> String
}

private enum StudyStage: String {
    case beginner = "入门"
    case practicing = "练习中"
}

private struct StudyPlan: StudyDescribing {
    var name: String
    var minutes: Int
    // 计算属性不额外存储值；每次读取时根据 minutes 推导。
    var stage: StudyStage { minutes >= 30 ? .practicing : .beginner }
    init(name: String, minutes: Int = 10) {
        self.name = name
        self.minutes = minutes
    }
}

private extension StudyPlan {
    func summary() -> String { "\(name)：\(minutes) 分钟，\(stage.rawValue)" }
}

private class StudyNotebook {
    var pages: Int
    init(pages: Int) { self.pages = pages }
    func describe() -> String { "普通笔记 \(pages) 页" }
}

private final class SwiftNotebook: StudyNotebook {
    override func describe() -> String { "Swift 笔记 \(pages) 页（override 覆盖父类方法）" }
}

final class TypesObjectsViewController: LessonViewController {
    private var result: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad() // 先让父类搭好滚动页面，再添加本页内容。
        explain("先理解", "struct 是值类型：赋值后各自修改。class 是引用类型：两个变量可以指向同一个对象。\nenum 表达有限状态；protocol 约定能力；extension 补充实现。")
        button("运行：复制计划与共享笔记") { [weak self] in self?.compareCopies() }
        result = output()
        explain("继承与访问控制", "本页继承 LessonViewController，再间接继承 UIViewController。override 替换父类实现；super 调用父类实现。\nprivate 限制访问范围；final 禁止继续继承；省略访问修饰符时默认 internal（模块内可见）。")
        explain("自己练习", "① 先预测 a.minutes 与 b.minutes 的值，再运行。\n② 把 b.minutes 改成 15，观察 enum 状态。\n③ 给 StudyDescribing 添加新要求，观察编译器提示。")
    }

    private func compareCopies() {
        let a = StudyPlan(name: "UIKit")
        var b = a
        b.minutes = 40
        let first = SwiftNotebook(pages: 1)
        let second = first
        second.pages = 9
        // 协议类型只要求具备约定能力，调用处不依赖具体 struct。
        let describable: any StudyDescribing = b
        result.text = "struct 副本：\n原计划 \(a.summary())\n新计划 \(describable.summary())\n\nclass 共享引用：\nfirst.pages = \(first.pages)\nsecond.pages = \(second.pages)\n指向同一对象：\(first === second)\n\(first.describe())"
    }
}
