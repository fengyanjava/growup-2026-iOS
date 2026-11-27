import UIKit

/// App 启动入口；UITableView 的 dataSource 提供内容，delegate 处理选择事件。
final class LearningMenuViewController: UITableViewController {
    private let lessons: [(String, String, () -> UIViewController)] = [
        ("01 · Swift 基础", "变量、类型、可选值、条件、循环、函数、闭包", { SwiftBasicsViewController() }),
        ("02 · 类型与对象", "值与引用、初始化、继承、协议、扩展、访问控制", { TypesObjectsViewController() }),
        ("03 · UIKit 基础", "视图层级、控件事件、列表、push / present", { UIKitBasicsViewController() }),
        ("04 · 布局与适配", "SnapKit、Safe Area、滚动、自适应、大字体", { LayoutAdaptationViewController() }),
        ("05 · 生命周期与内存", "App / Scene / VC、ARC、weak、循环引用", { LifecycleMemoryViewController() }),
        ("06 · 数据与网络", "Codable、JSON、URLSession、异步、本地保存", { DataNetworkingViewController() }),
        ("07 · 工程与调试", "Target、Bundle ID、签名、断点、日志、Pods、Git", { EngineeringDebugViewController() }),
        ("08 · 文章列表", "JSONPlaceholder、Alamofire、下拉刷新、失败重试", { ArticleListViewController() }),
        ("原页面 · SnapKit", "Second.swift，保留原来的欢迎页", { Second() }),
        ("原页面 · 原生约束", "ViewController.swift，对比两种布局写法", { ViewController() })
    ]

    init() { super.init(style: .insetGrouped) }
    required init?(coder: NSCoder) { fatalError("请使用代码初始化") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "iOS 学习实验室"
        navigationController?.navigationBar.prefersLargeTitles = true
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 90
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        lessons.count
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        "按 01 → 08 学习：先操作，再读同名文件中的注释"
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "lesson")
            ?? UITableViewCell(style: .subtitle, reuseIdentifier: "lesson")
        let lesson = lessons[indexPath.row]
        cell.textLabel?.text = lesson.0
        cell.textLabel?.font = .preferredFont(forTextStyle: .headline)
        cell.textLabel?.adjustsFontForContentSizeCategory = true
        cell.textLabel?.numberOfLines = 0
        cell.detailTextLabel?.text = lesson.1
        cell.detailTextLabel?.font = .preferredFont(forTextStyle: .subheadline)
        cell.detailTextLabel?.adjustsFontForContentSizeCategory = true
        cell.detailTextLabel?.numberOfLines = 0
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let lesson = lessons[indexPath.row]
        let controller = lesson.2()
        controller.title = lesson.0
        navigationController?.pushViewController(controller, animated: true)
    }
}
