//
//  Second.swift
//  ios2
//
//  Created by 客户端 on 2026/11/26.
//

import UIKit
import SnapKit

class Second: UIViewController {

    private let accentColor = UIColor.systemIndigo
    private let messageLabel = UILabel()
    private let startButton = UIButton(type: .system)
    private var hasStarted = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGroupedBackground
        buildHomePage()
    }

    private func buildHomePage() {
        let content = makeScrollableContent()
        content.addArrangedSubview(makeWelcomeIcon())
        content.addArrangedSubview(makeHeading())
        content.addArrangedSubview(makeInspirationCard())
        content.addArrangedSubview(makeStartButton())
        content.addArrangedSubview(makeLabel("每一天，都值得期待", style: .footnote, color: .tertiaryLabel, centered: true))
    }

    private func makeScrollableContent() -> UIStackView {
        let scrollView = UIScrollView()
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)

        let content = UIStackView()
        content.axis = .vertical
        content.spacing = 24
        scrollView.addSubview(content)

        scrollView.snp.makeConstraints { make in
            make.top.bottom.equalTo(view.safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
        }

        content.snp.makeConstraints { make in
            // 四边决定滚动内容大小，宽度跟随可视区域，保持仅纵向滚动。
            make.top.equalTo(scrollView.contentLayoutGuide).offset(40)
            make.leading.trailing.equalTo(scrollView.contentLayoutGuide).inset(28)
            make.bottom.equalTo(scrollView.contentLayoutGuide).inset(32)
            make.width.equalTo(scrollView.frameLayoutGuide).offset(-56)
        }
        return content
    }

    private func makeWelcomeIcon() -> UIView {
        let iconContainer = UIView()
        let icon = UIImageView(image: UIImage(systemName: "sparkles"))
        icon.backgroundColor = accentColor.withAlphaComponent(0.12)
        icon.tintColor = accentColor
        icon.contentMode = .center
        icon.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 38, weight: .medium)
        icon.layer.cornerRadius = 26
        iconContainer.addSubview(icon)

        iconContainer.snp.makeConstraints { make in
            make.height.equalTo(96)
        }
        icon.snp.makeConstraints { make in
            make.centerX.top.equalToSuperview()
            make.size.equalTo(96)
        }
        return iconContainer
    }

    private func makeHeading() -> UIStackView {
        let heading = UIStackView(arrangedSubviews: [
            makeLabel("Second 你好，欢迎来到这里", style: .largeTitle, color: .label, centered: true),
            makeLabel("从一个小小的开始，\n发现今天的更多可能。", style: .body, color: .secondaryLabel, centered: true)
        ])
        heading.axis = .vertical
        heading.spacing = 12
        return heading
    }

    private func makeInspirationCard() -> UIView {
        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 24
        let cardContent = UIStackView()
        cardContent.axis = .vertical
        cardContent.spacing = 18
        card.addSubview(cardContent)
        cardContent.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(24)
        }

        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "zh_CN")
        dateFormatter.dateFormat = "M月d日 EEEE"
        cardContent.addArrangedSubview(makeLabel(dateFormatter.string(from: Date()), style: .subheadline, color: accentColor))
        cardContent.addArrangedSubview(makeLabel("今日灵感", style: .title2, color: .label))
        messageLabel.text = "不必急着抵达远方，\n先把眼前的一步走好。"
        messageLabel.font = .preferredFont(forTextStyle: .body)
        messageLabel.adjustsFontForContentSizeCategory = true
        messageLabel.textColor = .secondaryLabel
        messageLabel.numberOfLines = 0
        cardContent.addArrangedSubview(messageLabel)
        return card
    }

    private func makeStartButton() -> UIButton {
        var configuration = UIButton.Configuration.filled()
        configuration.title = "开启今天"
        configuration.image = UIImage(systemName: "arrow.right")
        configuration.imagePlacement = .trailing
        configuration.imagePadding = 10
        configuration.baseBackgroundColor = accentColor
        configuration.baseForegroundColor = .white
        configuration.cornerStyle = .large
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 18, leading: 24, bottom: 18, trailing: 24)
        startButton.configuration = configuration
        startButton.addTarget(self, action: #selector(startToday), for: .touchUpInside)
        return startButton
    }

    private func makeLabel(_ text: String, style: UIFont.TextStyle, color: UIColor, centered: Bool = false) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .preferredFont(forTextStyle: style)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = color
        label.numberOfLines = 0
        label.textAlignment = centered ? .center : .natural
        return label
    }

    @objc private func startToday() {
        guard !hasStarted else { return }
        hasStarted = true
        messageLabel.text = "今天的第一步，已经迈出。\n去做一件让自己开心的小事吧！"
        startButton.configuration?.title = "今天也要加油"
        startButton.configuration?.image = UIImage(systemName: "checkmark.circle.fill")
        startButton.accessibilityValue = "已开启今天"
        UIAccessibility.post(notification: .announcement, argument: messageLabel.text)
    }

}

