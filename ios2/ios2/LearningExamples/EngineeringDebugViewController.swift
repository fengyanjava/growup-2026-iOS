import UIKit
import OSLog

final class EngineeringDebugViewController: LessonViewController {
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "ios2", category: "Learning")
    private var result: UILabel!
    private var tapCount = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        explain("当前运行环境", "App 名称：\(Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "未知")\nBundle ID：\(Bundle.main.bundleIdentifier ?? "未知")\n版本：\(Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "未知")\n系统：\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)\n配置：\(buildMode)")
        button("断点练习：累计学习积分并记录日志") { [weak self] in self?.debugPoints() }
        result = output()
        explain("断点操作", "① 打开 EngineeringDebugViewController.swift，在 debugPoints() 的 let total 行号旁单击。\n② 运行 App，点击按钮，暂停后在 Variables 中看 tapCount。\n③ 用 Step Over 单步执行，在 LLDB 输入 po total。\n④ 继续运行；控制台按 Learning 筛选日志。不要在生产日志打印密码或令牌。")
        explain("Target / Bundle ID / 签名", "Project 管理工程；Target 定义构建出的产品。选中 ios2 target → General 查看版本与部署系统；Signing & Capabilities 查看 Team 和 Bundle Identifier。\n真机运行：连接设备、信任电脑，按 Xcode 提示开启开发者模式，选择你自己的 Team 与可用 Bundle ID，选中设备后运行。签名需要你的账号配置。")
        explain("CocoaPods 与 SDK", "本项目已有 SnapKit 和 WechatOpenSDK。\n请打开 ios2.xcworkspace；Podfile 声明依赖，Podfile.lock 记录解析版本，Pods 是安装产物。\n改依赖后在包含 Podfile 的 ios2 目录运行 pod install。不要直接修改 Pods 源码。AppDelegate 中可查看微信 SDK 版本日志。")
        explain("Git 练习", "在仓库根目录运行：\ngit status\ngit diff\n理解改动后再 git add 与 git commit。\n本次教学代码位于 ios2/ios2/LearningExamples；入口改动位于 SceneDelegate。")
        explain("自己练习", "① 给 total 加条件断点 tapCount == 3。\n② 故意把乘法改成加法，用断点找出与预期不符的值，再还原。\n③ 在 Memory Graph 中检查生命周期子页是否已释放。\n④ 对比 Debug 和 Release：编译条件与优化可能影响断点及变量可见性。")
    }

    private var buildMode: String {
        #if DEBUG
        return "Debug"
        #else
        return "Release"
        #endif
    }

    private func debugPoints() {
        tapCount += 1
        let total = tapCount * 10 // 在这一行下断点，单步后观察 total。
        logger.info("学习按钮点击次数：\(self.tapCount)，积分：\(total)")
        result.text = "第 \(tapCount) 次点击，总积分 \(total)。\n请同时观察 Xcode 控制台与断点变量。"
    }
}
