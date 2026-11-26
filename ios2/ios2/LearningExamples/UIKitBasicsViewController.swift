import UIKit

final class UIKitBasicsViewController: LessonViewController {
    private var result: UILabel!
    private var count = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        explain("视图层级与事件", "UIViewController 管理页面，view 是根视图。这里的层级是 view → UIScrollView → UIStackView → UILabel / UIButton / UISwitch。\naddSubview 建立父子关系；addArrangedSubview 还会让 StackView 参与排列。")
        button("UIButton：点击计数") { [weak self] in
            guard let self else { return }
            self.count += 1
            self.result.text = "收到 touchUpInside 事件，已点击 \(self.count) 次。"
        }
        let toggle = UISwitch()
        toggle.accessibilityLabel = "切换学习提醒"
        toggle.addTarget(self, action: #selector(toggleChanged(_:)), for: .valueChanged)
        contentStack.addArrangedSubview(toggle)
        button("push：进入列表页面") { [weak self] in
            self?.navigationController?.pushViewController(UIKitTopicsViewController(), animated: true)
        }
        button("present：打开模态页面") { [weak self] in
            let detail = LessonViewController()
            detail.title = "模态页面"
            detail.loadViewIfNeeded()
            detail.explain("关闭后回到原页面", "present 适合独立任务；dismiss 关闭模态页面。push 在导航栈中前进，返回按钮会 pop。")
            detail.button("dismiss：关闭") { [weak detail] in detail?.dismiss(animated: true) }
            self?.present(UINavigationController(rootViewController: detail), animated: true)
        }
        result = output()
        explain("自己练习", "① 对比按钮 UIAction 闭包与开关 target/action 的写法。\n② 打开列表，点击一行，观察数据如何传给下一页。\n③ 在 Xcode 的 Debug View Hierarchy 中找到这个开关。")
    }

    @objc private func toggleChanged(_ sender: UISwitch) {
        result.text = "UISwitch.valueChanged：isOn = \(sender.isOn)"
    }
}

/// UITableViewController 自己管理 tableView，无需放入外层 UIScrollView。
private final class UIKitTopicsViewController: UITableViewController {
    private let topics = ["UILabel 显示文字", "UIButton 接收点击", "UIStackView 排列子视图", "UIScrollView 承载长内容"]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "UIKit 控件列表"
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "topic")
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 60
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { topics.count }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        // 重用离屏 cell，避免为所有数据一次性创建视图。
        let cell = tableView.dequeueReusableCell(withIdentifier: "topic", for: indexPath)
        var config = cell.defaultContentConfiguration()
        config.text = topics[indexPath.row]
        config.textProperties.numberOfLines = 0
        cell.contentConfiguration = config
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let detail = LessonViewController()
        detail.title = "传递数据"
        detail.loadViewIfNeeded()
        detail.explain("你选择了", topics[indexPath.row])
        navigationController?.pushViewController(detail, animated: true)
    }
}
