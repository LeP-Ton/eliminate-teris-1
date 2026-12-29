import Cocoa
@testable import EliminateTeris1

/// 仅测试使用。左侧放大检查切面，右侧按成就列表的真实尺寸检查锁定态。
final class AchievementIconContactSheet: NSView {
    override var isFlipped: Bool { true }
    static let width: CGFloat = 760
    static let cell: CGFloat = 118
    static let height: CGFloat = 8 * cell + 68

    override func draw(_ dirtyRect: NSRect) {
        typealias Style = HomeDashboardStyle
        Style.navy.setFill()
        bounds.fill()
        Style.mark(in: NSRect(x: 27, y: 21, width: 10, height: 21))
        Style.text("成就图鉴", in: NSRect(x: 46, y: 15, width: 200, height: 32), size: 21, weight: .bold)
        Style.text("解锁  /  锁定", in: NSRect(x: bounds.maxX - 189, y: 22, width: 160, height: 20),
                   size: 12, weight: .medium, color: Style.muted, alignment: .right)
        let width = (bounds.width - 40) / 4
        for (index, definition) in AchievementDefinition.all.enumerated() {
            let rect = NSRect(x: 20 + CGFloat(index % 4) * width, y: 56 + CGFloat(index / 4) * Self.cell,
                              width: width, height: Self.cell)
            Style.panel.setFill()
            NSRect(x: rect.minX + 6, y: rect.minY, width: width - 12, height: 1).fill()
            for muted in [false, true] {
                let size: CGFloat = muted ? 30 : 76
                let x = rect.midX + (muted ? 43 : -18)
                let target = NSRect(x: x - size / 2, y: rect.minY + 45 - size / 2, width: size, height: size)
                AchievementIconCatalog.image(for: definition, muted: muted).draw(
                    in: target, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
            }
            let caption = NSRect(x: rect.minX + 3, y: rect.minY + 84, width: width - 6, height: 22)
            Style.text(AchievementText.string(definition.titleKey), in: caption, size: 13, weight: .semibold, alignment: .center)
        }
    }
}
