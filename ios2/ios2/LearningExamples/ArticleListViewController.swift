import UIKit

@MainActor
final class ArticleListViewController: UITableViewController {
    private var articles: [Article] = []
    private var requestTask: Task<Void, Never>?

    init() { super.init(style: .insetGrouped) }
    required init?(coder: NSCoder) { fatalError("请使用代码初始化") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "文章列表"
        navigationItem.largeTitleDisplayMode = .never
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "article")
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 180
        tableView.allowsSelection = false
        tableView.accessibilityIdentifier = "articleList"

        let refresh = UIRefreshControl()
        refresh.addTarget(self, action: #selector(loadArticles), for: .valueChanged)
        refreshControl = refresh

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "arrow.clockwise"),
            style: .plain,
            target: self,
            action: #selector(loadArticles)
        )
        navigationItem.rightBarButtonItem?.accessibilityLabel = "刷新文章"
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if articles.isEmpty && requestTask == nil { loadArticles() }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        requestTask?.cancel()
        requestTask = nil
        refreshControl?.endRefreshing()
    }

    @objc private func loadArticles() {
        requestTask?.cancel()
        if articles.isEmpty {
            var loading = UIContentUnavailableConfiguration.loading()
            loading.text = "正在加载文章"
            contentUnavailableConfiguration = loading
        }

        // 等待期间不强持有页面；取消旧任务后只允许新任务更新列表。
        requestTask = Task { [weak self] in
            do {
                let articles = try await ArticleService.fetchArticles()
                try Task.checkCancellation()
                guard let self else { return }
                self.articles = articles
                self.finishLoading()
                self.tableView.reloadData()
                self.contentUnavailableConfiguration = nil
                if articles.isEmpty {
                    self.showMessage(title: "暂无文章", message: "下拉刷新或点击重试，获取最新文章。")
                }
            } catch {
                // 被替换或离开页面的请求不显示错误，也不结束新请求的刷新状态。
                guard !Task.isCancelled, let self else { return }
                self.finishLoading()
                if self.articles.isEmpty {
                    self.showMessage(title: "文章加载失败", message: "请检查网络连接后重试。\n\(error.localizedDescription)")
                } else {
                    let alert = UIAlertController(
                        title: "刷新失败",
                        message: "已保留当前文章。\n\(error.localizedDescription)",
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "取消", style: .cancel))
                    alert.addAction(UIAlertAction(title: "重试", style: .default) { [weak self] _ in
                        self?.loadArticles()
                    })
                    self.present(alert, animated: true)
                }
            }
        }
    }

    private func finishLoading() {
        requestTask = nil
        refreshControl?.endRefreshing()
    }

    private func showMessage(title: String, message: String) {
        var configuration = UIContentUnavailableConfiguration.empty()
        configuration.image = UIImage(systemName: "doc.text")
        configuration.text = title
        configuration.secondaryText = message
        configuration.button = .borderedProminent()
        configuration.button.title = "重试"
        configuration.buttonProperties.primaryAction = UIAction { [weak self] _ in
            self?.loadArticles()
        }
        contentUnavailableConfiguration = configuration
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        articles.count
    }

    override func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        articles.isEmpty ? nil : "共 \(articles.count) 篇 · JSONPlaceholder"
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "article", for: indexPath)
        let article = articles[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = article.title
        content.textProperties.font = .preferredFont(forTextStyle: .headline)
        content.textProperties.numberOfLines = 0
        content.secondaryText = "作者 #\(article.userId) · 文章 #\(article.id)\n\n\(article.body)"
        content.secondaryTextProperties.font = .preferredFont(forTextStyle: .subheadline)
        content.secondaryTextProperties.color = .secondaryLabel
        content.secondaryTextProperties.numberOfLines = 0
        content.textToSecondaryTextVerticalPadding = 8
        cell.contentConfiguration = content
        return cell
    }
}
