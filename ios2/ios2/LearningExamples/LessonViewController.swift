import UIKit
import SnapKit

/// 共用的教学页面：只负责排版；各知识点的业务代码在各自的 ViewController 中。
/// 阅读顺序：先读具体页面，再回来研究这里的继承、访问控制和布局闭包。
class LessonViewController: UIViewController {
    let contentStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        navigationItem.largeTitleDisplayMode = .never
        let scrollView = UIScrollView()
        scrollView.keyboardDismissMode = .interactive
        scrollView.contentInsetAdjustmentBehavior = .always

        view.addSubview(scrollView)
        contentStack.axis = .vertical
        contentStack.spacing = 16
        scrollView.addSubview(contentStack)
        scrollView.snp.makeConstraints { make in
            make.top.leading.trailing.equalTo(view.safeAreaLayoutGuide)
            make.bottom.equalTo(view)
        }
        contentStack.snp.makeConstraints { make in
            // contentLayoutGuide 决定内容边界，frameLayoutGuide 决定可视宽度。
            make.edges.equalTo(scrollView.contentLayoutGuide).inset(20)
            make.width.equalTo(scrollView.frameLayoutGuide).offset(-40)
        }
    }

    @discardableResult
    func explain(_ heading: String, _ body: String) -> UILabel {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = .init(top: 16, leading: 16, bottom: 16, trailing: 16)
        stack.backgroundColor = .secondarySystemGroupedBackground
        stack.layer.cornerRadius = 16
        stack.addArrangedSubview(Self.label(heading, style: .headline))
        let label = Self.label(body)
        stack.addArrangedSubview(label)
        contentStack.addArrangedSubview(stack)
        return label
    }

    func output() -> UILabel {
        let label = explain("观察结果", "操作上面的控件，观察这里的变化。")
        label.textColor = .systemIndigo
        label.accessibilityTraits.insert(.updatesFrequently)
        return label
    }

    @discardableResult
    func button(_ title: String, action: @escaping () -> Void) -> UIButton {
        let button = UIButton(type: .system)
        var config = UIButton.Configuration.tinted()
        config.title = title
        config.titleLineBreakMode = .byWordWrapping
        config.contentInsets = .init(top: 14, leading: 16, bottom: 14, trailing: 16)
        button.configuration = config
        // 页面拥有按钮，按钮拥有 UIAction；调用处用 [weak self] 避免再强持有页面。
        button.addAction(UIAction { _ in action() }, for: .touchUpInside)
        contentStack.addArrangedSubview(button)
        return button
    }

    func textField(_ placeholder: String) -> UITextField {
        let field = UITextField()
        field.placeholder = placeholder
        field.borderStyle = .roundedRect
        field.font = .preferredFont(forTextStyle: .body)
        field.adjustsFontForContentSizeCategory = true
        field.autocorrectionType = .no
        field.snp.makeConstraints { $0.height.greaterThanOrEqualTo(48) }
        contentStack.addArrangedSubview(field)
        return field
    }

    static func label(_ text: String, style: UIFont.TextStyle = .body) -> UILabel {
        let label = UILabel()
        label.text = text
        label.numberOfLines = 0
        label.font = .preferredFont(forTextStyle: style)
        label.adjustsFontForContentSizeCategory = true
        return label
    }
}
