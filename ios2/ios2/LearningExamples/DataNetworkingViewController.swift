import UIKit

/// JSON 键名与属性一致时，编译器可以自动合成编解码实现。
private struct LearningInspiration: Codable {
    let id: Int
    let text: String
}

private enum InspirationError: LocalizedError {
    case invalidURL, httpStatus(Int), emptyText
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "请输入有效的 HTTPS URL（包含服务器域名）。"
        case .httpStatus(let status): return "服务器返回 HTTP \(status)，不能当成成功数据处理。"
        case .emptyText: return "JSON 的 text 不能为空。"
        }
    }
}

private enum InspirationSource {
    case sample, malformedJSON, offline, remote(String)
}

private enum InspirationService {
    static func load(_ source: InspirationSource) async throws -> LearningInspiration {
        let data: Data
        switch source {
        case .sample, .malformedJSON, .offline:
            // 离线教学数据：只模拟等待与响应，不向服务器发送请求。
            // sleep 会挂起当前任务，不会像 Thread.sleep 一样阻塞主线程。
            try await Task.sleep(for: .milliseconds(800))
            switch source {
            case .sample: data = Data(#"{"id":1,"text":"先把眼前的一步走好，今天也有新的进步。"}"#.utf8)
            case .malformedJSON: data = Data(#"{"id":"类型错误","text":123}"#.utf8)
            default: throw URLError(.notConnectedToInternet)
            }
        case .remote(let address):
            guard let url = URL(string: address), url.scheme?.lowercased() == "https", url.host != nil else {
                throw InspirationError.invalidURL
            }
            var request = URLRequest(url: url)
            request.timeoutInterval = 15
            // 真正的 URLSession 请求：只有点击“请求真实 URL”才会访问网络。
            let (responseData, response) = try await URLSession.shared.data(for: request)
            guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
            guard (200...299).contains(http.statusCode) else { throw InspirationError.httpStatus(http.statusCode) }
            data = responseData
        }
        try Task.checkCancellation()
        let model = try JSONDecoder().decode(LearningInspiration.self, from: data)
        guard !model.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw InspirationError.emptyText
        }
        return model
    }
}

/// UIKit 页面运行于主 actor；await 网络不会阻塞 UI。
/// 这个小示例的 JSON 很小；大数据解析可移到专门的非主 actor 服务中。
@MainActor
final class DataNetworkingViewController: LessonViewController {
    private var result: UILabel!
    private var addressField: UITextField!
    private var current: LearningInspiration?
    private var requestTask: Task<Void, Never>?
    private let cacheKey = "ios2.learning.inspiration.v1"

    override func viewDidLoad() {
        super.viewDidLoad()
        explain("从固定文案到数据驱动", "流程：获取 Data → JSONDecoder → Codable 模型 → 更新 UILabel。\n先用离线样例观察 loading / success / error，再尝试自己的 HTTPS 接口。离线样例不经过网络，真实请求使用 URLSession + async/await。")
        explain("JSON 格式", #"{"id":1,"text":"今日灵感"}"# + "\n真实接口也需返回同样的结构。id 是整数，text 是字符串。")
        button("加载离线样例（成功）") { [weak self] in self?.load(.sample) }
        button("加载错误 JSON（解析失败）") { [weak self] in self?.load(.malformedJSON) }
        button("模拟无网络（请求失败）") { [weak self] in self?.load(.offline) }
        addressField = textField("自己的 HTTPS JSON 接口地址")
        addressField.keyboardType = .URL
        addressField.autocapitalizationType = .none
        button("请求真实 URL") { [weak self] in
            guard let self else { return }
            self.load(.remote(self.addressField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""))
        }
        button("取消当前请求") { [weak self] in
            self?.requestTask?.cancel()
            self?.requestTask = nil
            self?.result.text = "请求已取消。可以重新加载。"
        }
        result = output()
        button("将成功结果保存到本地") { [weak self] in self?.save() }
        button("读取上次保存的数据") { [weak self] in self?.restore() }
        button("清除教学缓存") { [weak self] in
            guard let self else { return }
            UserDefaults.standard.removeObject(forKey: self.cacheKey)
            self.result.text = "教学缓存已清除；内存中的最近一次成功结果仍可再次保存。"
        }
        explain("观察与练习", "① 点击加载后快速重复点击，只显示最后一次请求结果。\n② 加载成功 → 保存 → 退出并重开 App → 读取，验证持久化。\n③ 点击错误 JSON，读 catch 如何处理错误。\n④ 请求过程中返回上一页，在 viewWillDisappear 中取消任务。\nUserDefaults 适合少量偏好与演示数据；真实大量缓存应使用文件或数据库。")
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if requestTask != nil { result.text = "离开页面，已取消请求。" }
        requestTask?.cancel()
        requestTask = nil
    }

    private func load(_ source: InspirationSource) {
        view.endEditing(true)
        requestTask?.cancel() // 连续点击时取消旧任务，避免旧响应覆盖新响应。
        result.text = "加载中…（可以继续滚动，也可以取消）"
        requestTask = Task { [weak self] in
            do {
                // 不在 await 前把 weak self 解包成长时间持有的强引用。
                let model = try await InspirationService.load(source)
                try Task.checkCancellation()
                guard let self else { return }
                self.current = model
                self.result.text = "成功 · id = \(model.id)\n今日灵感：\(model.text)\nUI 更新由 @MainActor 隔离的页面执行。"
                self.requestTask = nil
            } catch {
                // 旧任务取消后静默退出，不覆盖新任务的加载状态。
                guard !Task.isCancelled, let self else { return }
                self.result.text = "失败：\(error.localizedDescription)\n可以修改输入或重新加载；最近一次成功结果仍可保存。"
                self.requestTask = nil
            }
        }
    }

    private func save() {
        guard let current else {
            result.text = "还没有成功结果，请先加载样例或读取缓存。"
            return
        }
        do {
            let data = try JSONEncoder().encode(current)
            UserDefaults.standard.set(data, forKey: cacheKey)
            result.text = "已保存 \(data.count) 字节 JSON。重启 App 后仍可读取。\n\(current.text)"
        } catch { result.text = "保存失败：\(error.localizedDescription)" }
    }

    private func restore() {
        guard let data = UserDefaults.standard.data(forKey: cacheKey) else {
            result.text = "没有教学缓存。先加载成功样例，再保存。"
            return
        }
        do {
            let model = try JSONDecoder().decode(LearningInspiration.self, from: data)
            current = model
            result.text = "已从本地恢复 · id = \(model.id)\n\(model.text)"
        } catch { result.text = "缓存解析失败：\(error.localizedDescription)\n请清除缓存后重新保存。" }
    }
}
