//
//  ViewController.swift
//  ios2
//
//  Created by 客户端 on 2026/11/26.
//

import UIKit

class ViewController: UIViewController {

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
        let scrollView = UIScrollView()
        scrollView.alwaysBounceVertical = true
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        let content = UIStackView()
        content.axis = .vertical
        content.spacing = 24
        content.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(content)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            content.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 40),
            content.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 28),
            content.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -28),
            content.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -32),
            content.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -56)
        ])

        let iconContainer = UIView()
        let icon = UIImageView(image: UIImage(systemName: "sparkles"))
        icon.backgroundColor = accentColor.withAlphaComponent(0.12)
        icon.tintColor = accentColor
        icon.contentMode = .center
        icon.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 38, weight: .medium)
        icon.layer.cornerRadius = 26
        icon.translatesAutoresizingMaskIntoConstraints = false
        iconContainer.addSubview(icon)
        NSLayoutConstraint.activate([
            iconContainer.heightAnchor.constraint(equalToConstant: 96),
            icon.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            icon.topAnchor.constraint(equalTo: iconContainer.topAnchor),
            icon.widthAnchor.constraint(equalToConstant: 96),
            icon.heightAnchor.constraint(equalToConstant: 96)
        ])
        content.addArrangedSubview(iconContainer)

        let heading = UIStackView(arrangedSubviews: [
            makeLabel("你好，欢迎来到这里", style: .largeTitle, color: .label, centered: true),
            makeLabel("从一个小小的开始，\n发现今天的更多可能。", style: .body, color: .secondaryLabel, centered: true)
        ])
        heading.axis = .vertical
        heading.spacing = 12
        content.addArrangedSubview(heading)

        let card = UIView()
        card.backgroundColor = .secondarySystemGroupedBackground
        card.layer.cornerRadius = 24
        let cardContent = UIStackView()
        cardContent.axis = .vertical
        cardContent.spacing = 18
        cardContent.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(cardContent)
        NSLayoutConstraint.activate([
            cardContent.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            cardContent.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 24),
            cardContent.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -24),
            cardContent.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -24)
        ])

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
        content.addArrangedSubview(card)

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
        content.addArrangedSubview(startButton)
        content.addArrangedSubview(makeLabel("每一天，都值得期待", style: .footnote, color: .tertiaryLabel, centered: true))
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

