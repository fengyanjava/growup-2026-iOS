import Foundation
import Alamofire

/// JSONPlaceholder 的 /posts 字段；模型可安全地在网络解析队列之间传递。
nonisolated struct Article: Decodable, Sendable {
    let userId: Int
    let id: Int
    let title: String
    let body: String
}

enum ArticleService {
    static func fetchArticles() async throws -> [Article] {
        try await AF.request(
            "https://jsonplaceholder.typicode.com/posts",
            method: .get,
            requestModifier: { $0.timeoutInterval = 20 }
        )
        .validate()
        // 父 Task 被取消时，同时取消底层请求；解析失败和非 2xx 响应都会抛错。
        .serializingDecodable([Article].self, automaticallyCancelling: true)
        .value
    }
}
