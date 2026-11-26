import UIKit

final class SwiftBasicsViewController: LessonViewController {
    private var input: UITextField!
    private var result: UILabel!
    private var runCount = 0 // var 可修改；private 表示只有本类型及同文件扩展能访问。

    override func viewDidLoad() {
        super.viewDidLoad()
        explain("先理解", "let 声明常量，var 声明变量。Swift 能推断类型，也可以写 Int、String、[Int]。\n可选值 String? 可能是 nil，使用前要安全解包；不要用 ! 强行处理用户输入。")
        input = textField("输入 1～10，留空或输入文字试试")
        input.keyboardType = .numbersAndPunctuation
        button("运行：计算学习积分") { [weak self] in self?.calculate() }
        result = output()
        explain("代码对照", "calculate() 用 guard 提前退出，for 遍历数组，if 判断，map 接收闭包，reduce 合计。\nString? 的 ?? 是空值兜底；Int(文字) 的结果是 Int?。\n按钮的 { [weak self] in … } 也是闭包。")
        explain("自己练习", "① 分别输入空白、abc、0、3、11，预测结果。\n② 将 bonus 的加分从 2 改成 5。\n③ 将 map 改成 filter，筛出偶数天，并比较输出。")
    }

    /// 函数的输入是天数，返回值是数组；调用者无需知道数组如何构造。
    private func dailyPoints(days: Int) -> [Int] {
        var points: [Int] = []
        for day in 1...days {
            let bonus = day % 2 == 0 ? 2 : 0
            points.append(10 + bonus)
        }
        return points
    }

    private func calculate() {
        view.endEditing(true)
        let rawText: String = input.text ?? ""
        guard let days = Int(rawText.trimmingCharacters(in: .whitespacesAndNewlines)),
              (1...10).contains(days) else {
            result.text = "guard 提前返回：请输入 1～10 的整数。\n没有执行后面的积分计算。"
            return
        }
        runCount += 1
        let points = dailyPoints(days: days)
        let descriptions = points.enumerated().map { index, point in
            "第 \(index + 1) 天：\(point) 分"
        }
        let total = points.reduce(0) { partial, point in partial + point }
        let comment: String
        if total >= 50 { comment = "已经积累了不少进步！" }
        else { comment = "继续保持！" }
        result.text = descriptions.joined(separator: "\n")
            + "\n合计 \(total) 分。\(comment)\n成功运行 \(runCount) 次（var 状态）。"
    }
}
