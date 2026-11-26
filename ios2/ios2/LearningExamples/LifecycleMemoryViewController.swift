import UIKit

/// 只保存文字，不保存 VC，避免“观察器自己把被观察对象留住”。
/// App、Scene 和 VC 的 UIKit 回调都在主线程调用。
enum LearningTrace {
    static let changed = Notification.Name("ios2.learning.trace.changed")
    private(set) static var lines: [String] = []

    static func record(_ message: String) {
        lines.append(message)
        lines = Array(lines.suffix(35))
        print("[学习生命周期] \(message)")
        NotificationCenter.default.post(name: changed, object: nil)
    }
}

private final class ClosureOwner {
    var action: (() -> String)?
    let name: String
    init(_ name: String) { self.name = name }
    deinit { print("[ARC] \(name) deinit，已释放") }
}

/// 用对象属性保存 weak 探针；它只观察对象，不阻止对象释放。
private final class WeakOwnerProbe {
    weak var owner: ClosureOwner?
    init(_ owner: ClosureOwner?) { self.owner = owner }
}

final class LifecycleMemoryViewController: LessonViewController {
    private var traceLabel: UILabel!
    private var memoryLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        explain("如何观察生命周期", "AppDelegate 管进程级事件，SceneDelegate 管窗口场景事件，UIViewController 管页面显示。\n点击打开子页再返回；按 Home / 回前台后再读日志。viewDidLoad 通常每个 VC 实例一次，viewWillAppear 可多次。后台不保证进程会获得终止通知。")
        button("打开生命周期子页，再返回") { [weak self] in
            self?.navigationController?.pushViewController(LifecycleProbeViewController(), animated: true)
        }
        button("运行 ARC / weak / 循环引用实验") { [weak self] in self?.runMemoryExperiment() }
        memoryLabel = output()
        traceLabel = explain("最近 35 条生命周期记录", "")
        NotificationCenter.default.addObserver(self, selector: #selector(refreshTrace), name: LearningTrace.changed, object: nil)
        LearningTrace.record("生命周期教学页 viewDidLoad")
        refreshTrace()
        explain("自己练习", "① 返回后观察子页 deinit；与 viewDidDisappear 区分。\n② 给 Probe 的 viewWillAppear 下断点，反复进入页面。\n③ 用 Debug Memory Graph 查看对象引用。本例会主动断开演示循环，不留下泄漏。")
    }

    isolated deinit { NotificationCenter.default.removeObserver(self) }

    @objc private func refreshTrace() { traceLabel.text = LearningTrace.lines.joined(separator: "\n") }

    private func runMemoryExperiment() {
        var strongOwner: ClosureOwner? = ClosureOwner("强捕获对象")
        let strongProbe = WeakOwnerProbe(strongOwner)
        // 捕获列表把当前对象存进闭包：对象 → action → 对象，形成循环。
        strongOwner?.action = { [captured = strongOwner!] in captured.name }
        strongOwner = nil
        let retained = strongProbe.owner != nil
        strongProbe.owner?.action = nil // 主动断开循环，否则最后一个外部强引用消失也不会释放。
        let releasedAfterBreaking = strongProbe.owner == nil

        var weakOwner: ClosureOwner? = ClosureOwner("弱捕获对象")
        let weakProbe = WeakOwnerProbe(weakOwner)
        weakOwner?.action = { [weak captured = weakOwner] in captured?.name ?? "对象已释放" }
        weakOwner = nil
        memoryLabel.text = "强捕获：外部变量置 nil 后仍存活 = \(retained)\n清空闭包后已释放 = \(releasedAfterBreaking)\nweak 捕获：外部变量置 nil 后已释放 = \(weakProbe.owner == nil)\n\nARC 统计强引用；weak 不增加引用计数，对象释放后自动变成 nil。控制台可看到两个 deinit。"
    }
}

private final class LifecycleProbeViewController: LessonViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "生命周期观察子页"
        LearningTrace.record("Probe viewDidLoad：创建视图后")
        explain("返回上一页观察日志", "按返回按钮依次观察 viewWillDisappear、viewDidDisappear 和 deinit。\n被其他页面暂时遮住也可能触发 disappear，所以 disappear 不代表对象已释放。")
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        LearningTrace.record("Probe viewWillAppear")
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        LearningTrace.record("Probe viewDidAppear")
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        LearningTrace.record("Probe viewWillDisappear")
    }
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        LearningTrace.record("Probe viewDidDisappear")
    }
    isolated deinit {
        // isolated deinit 与 UIKit 父类保持主 actor 隔离；这里只打印日志。
        print("[学习生命周期] Probe deinit：已释放")
    }
}
