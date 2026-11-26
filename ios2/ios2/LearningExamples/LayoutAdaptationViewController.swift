import UIKit
import SnapKit

final class LayoutAdaptationViewController: LessonViewController {
    private let sample = UILabel()
    private let box = UIView()
    private var isNarrow = false
    private var isLong = false
    private var isLarge = false
    private let shortText = "短文字也不需要写死高度。"
    private let longText = "Auto Layout 根据约束和控件固有内容尺寸推导位置与大小。UILabel 设置 numberOfLines = 0 后，宽度确定，文字就能自动换行，卡片高度随之增长。旋转设备或更换窄屏设备，继续观察布局。"

    override func viewDidLoad() {
        super.viewDidLoad()
        explain("先理解", "Safe Area 避开导航栏和底部指示条。约束描述控件之间的关系，SnapKit 是 Auto Layout 的 Swift 写法。\n本页不固定文字高度：左右边距确定宽度，上下边距和文字内容共同撑开卡片。")
        contentStack.addArrangedSubview(box)
        box.backgroundColor = .tertiarySystemGroupedBackground
        box.layer.cornerRadius = 12
        sample.numberOfLines = 0
        sample.adjustsFontForContentSizeCategory = true
        box.addSubview(sample)
        sample.snp.makeConstraints { make in
            make.top.bottom.equalToSuperview().inset(16)
            // 与下面 updateConstraints 使用相同属性。
            // edges 展开为 top/left/bottom/right，不能用 leading/trailing 匹配更新。
            make.leading.trailing.equalToSuperview().inset(16)
        }
        updateSample()
        button("切换短文 / 长文") { [weak self] in
            self?.isLong.toggle()
            self?.updateSample()
        }
        button("改变左右内边距：16 / 48") { [weak self] in
            guard let self else { return }
            self.isNarrow.toggle()
            // 仅更新已有约束的常量；属性、关联视图、关系等必须与创建时一致。
            // leading/trailing 与 left/right 是不同属性，即使当前语言下位置看起来一样。
            self.sample.snp.updateConstraints { make in
                make.leading.trailing.equalToSuperview().inset(self.isNarrow ? 48 : 16)
            }
        }
        button("模拟大字体：正文 / 大标题") { [weak self] in
            self?.isLarge.toggle()
            self?.updateSample()
        }
        explain("观察与验证", "点击三个按钮：文字自动换行，卡片变高，整页可以滚动。\n模拟按钮只切换字体样式；真实 Dynamic Type 请到系统「设置 → 辅助功能 → 显示与文字大小 → 更大字体」调节，或用 Xcode 的环境覆盖。")
        explain("代码对照", "在 LessonViewController 中看滚动布局：\ncontent 四边连接 contentLayoutGuide；宽度等于 frameLayoutGuide 减去 40。\n缺少宽度可能产生横向滚动，缺少底部约束会让内容高度无法确定。")
        explain("自己练习", "① 把 sample.numberOfLines 改为 1，观察截断。\n② 对比原来的 Second 和 ViewController，找出等价约束。\n③ 横屏、大字体、深色模式下检查每个按钮是否仍能访问。")
    }

    private func updateSample() {
        sample.text = isLong ? longText : shortText
        sample.font = .preferredFont(forTextStyle: isLarge ? .largeTitle : .body)
    }
}
