# 首页成就采用旧版造型的单色绘制

## 背景与目标

- 会话-153 选择混合方案。首页模式卡使用无穷符号、拼图、秒表和 30，首页成就沿用辨识度更高的游戏造型，改为与深色界面协调的单色。

## 实施

- 首页 32 枚成就共享原彩色图案的轮廓。平涂用同色深浅区分旗布、钟面、方块和火花。四格与五格成就略增分格间距。
- 已解锁图案使用浅灰白，未解锁使用灰蓝。首页标签按图案的可见范围统一等比缩放并配合文字居中。成就面板通过同一图案入口使用原配色。
- 预览用独立测试存档显示小试身手、有始有终、指尖火花、四格齐鸣、连锁反应、余波未平和步步有解。

## 验证

- 使用 `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test` 运行全量测试，112 项全部通过。
- 验证 32 枚单色图案的像素均可区分，测量已解锁与未解锁亮度，核对原彩色图案、五语言居中与标签点击。
- 查看 1585 × 992 点的原生大厅预览，确认摇杆、手指火花和分格在一行标签中可辨认。运行 `./run.sh` 后可在大厅下方及右侧模式栏查看。

## 本轮完整增量 diff

以会话-153 开始时的提交为基线。

```diff
diff --git a/.agentdocs/index.md b/.agentdocs/index.md
index 479d0e0acce695d5413ace276de2946f23934dee..530d1ca6406f410980a1f91c385fb13a4bda4a0b 100644
--- a/.agentdocs/index.md
+++ b/.agentdocs/index.md
@@ -1,6 +1,7 @@
 # Agent 文档索引
 
 ## 当前变更文档
+`workflow/20261128112029-use-game-art-for-monochrome-home-achievements.md` - 会话-153 起让首页成就使用原彩色图案的单色绘制，并按可见轮廓适配标签。
 `workflow/20261128104839-update-free-mode-practice-copy.md` - 会话-149 起更新自由模式背板文案，补充无时间与目标限制的说明。
 `workflow/20261128103633-match-practice-hint-and-start-hint-size.md` - 会话-147 起让自由模式提示和开局提示共用字号与蓝色斜杠尺寸。
 `workflow/20261128102721-match-practice-hint-description-tone.md` - 会话-145 起让自由模式练习提示与联系我们说明使用同样的常规字重和灰蓝色。
@@ -125,6 +126,7 @@
 `workflow/20260214200042-run-script-always-rebuild.md` - 启动脚本改为每次先编译再启动，避免旧版本残留。
 
 ## 读取场景
+- 需要调整首页成就图标的单色、造型或与成就面板共用图案时，读取 `20261128112029-use-game-art-for-monochrome-home-achievements.md`。
 - 需要核对自由模式练习提示的五种语言文案时，读取 `20261128104839-update-free-mode-practice-copy.md`。
 - 需要调整自由模式提示或开局提示的字号、斜杠尺寸时，读取 `20261128103633-match-practice-hint-and-start-hint-size.md`。
 - 需要核对自由模式练习提示和联系我们说明的字重或颜色时，读取 `20261128102721-match-practice-hint-description-tone.md`。
@@ -254,7 +256,7 @@
 - `GameControlFeedback` 的 0.18 秒反馈仅由交互变化触发，减少动态效果时立即到位。任何模式在大厅均显示 `GameSnapshot` 的本局统计，挑战卡切换时保留独立转场。
 - 开局由 `GameStartSequence` 统一管理；`prepareRound` 仅生成预览，`beginPreparedRound` 在开场结束后启用同一棋盘并开始计时。待机 Touch Bar 显示滑轨，开局指针全部抬起后才接受交换；私有 modal 刷新保持开场进度。
 - 成就筛选由 `AchievementFilterControl` 统一绘制滑轨与数量，沿用 `NSSegmentedControl` 的真实选择值。深色版滑块使用青色，刷新列表时继续当前动画，减少动态效果时即时定位。
-- `GameIconRenderer` 保留模式图标的等比绘制与奖杯兼容；成就使用 `AchievementIconCatalog` 和 `AchievementBadgeArtwork` 的透明背景彩色游戏图案，不绘制徽章外框或底板。正式应用没有测试预览入口；`Tests/AchievementIconContactSheet.swift` 仅在 XCTest 导出全部图标，静态测试图位于 `docs/previews/`。
+- `GameIconRenderer` 保留模式图标的等比绘制与奖杯兼容。首页成就通过 `AchievementIconCatalog` 使用 `AchievementBadgeArtwork` 的单色游戏图案，按可见范围缩放；成就面板使用同一图案的原配色。正式应用没有测试预览入口；`Tests/AchievementIconContactSheet.swift` 仅在 XCTest 导出全部图标，静态测试图位于 `docs/previews/`。
 - 深色大厅的四种立体方块、触控栏示意和统计图标由 `HomeLobbyArtwork` 等比绘制，减少动态效果时方块静止。历史浅色设计稿与提取图用于追溯和像素校验。
 - `experiment/ui-refactor` 探索分支使用暖白首页：左侧标题/方块插画/开始按钮，右侧模式卡片与本局实时统计，底部五枚成就及完成度；设置、玩法说明与挑战记录从顶部导航打开。
 - 本局分类数量来自 `GameState`/`GameSnapshot`，重开或实际切换模式清零；点击已选模式不清零。跨局成就继续由 `AchievementsManager` 持久化。
diff --git a/Sources/AchievementBadgeArtwork.swift b/Sources/AchievementBadgeArtwork.swift
index 8d9898508cd835a4289be846ba7382b4ec8ac89f..5e1137de7255bf0e2aeaa297bdc5d0794fdf11be 100644
--- a/Sources/AchievementBadgeArtwork.swift
+++ b/Sources/AchievementBadgeArtwork.swift
@@ -1,6 +1,6 @@
 import Cocoa
 
-/// 成就专用的彩色游戏图案，使用透明背景，不绘制外框或底板。
+/// 成就图案共用透明背景，支持原配色和首页单色。
 /// 所有几何以 48 点画布绘制，不依赖系统功能图标或玩家解锁状态。
 enum AchievementBadgeArtwork {
     static func accent(for definition: AchievementDefinition) -> NSColor {
@@ -14,13 +14,14 @@ enum AchievementBadgeArtwork {
         }
     }
 
-    static func draw(_ definition: AchievementDefinition, muted: Bool) {
-        Painter(base: accent(for: definition), muted: muted).draw(definition)
+    static func draw(_ definition: AchievementDefinition, muted: Bool, tint: NSColor?) {
+        Painter(base: accent(for: definition), muted: muted, tint: tint).draw(definition)
     }
 
     private struct Painter {
         let base: NSColor
         let muted: Bool
+        let tint: NSColor?
         private let gold = NSColor(calibratedRed: 1, green: 0.73, blue: 0.13, alpha: 1)
         private let coral = NSColor(calibratedRed: 0.98, green: 0.33, blue: 0.28, alpha: 1)
         private let blue = NSColor(calibratedRed: 0.12, green: 0.57, blue: 0.95, alpha: 1)
@@ -28,8 +29,13 @@ enum AchievementBadgeArtwork {
         private let ink = NSColor(calibratedRed: 0.20, green: 0.24, blue: 0.33, alpha: 1)
 
         private func tone(_ color: NSColor) -> NSColor {
-            guard muted, let rgb = color.usingColorSpace(.deviceRGB) else { return color }
-            let level = 0.34 + (rgb.redComponent * 0.21 + rgb.greenComponent * 0.72 + rgb.blueComponent * 0.07) * 0.55
+            guard muted || tint != nil, let rgb = color.usingColorSpace(.deviceRGB) else { return color }
+            let luminance = rgb.redComponent * 0.21 + rgb.greenComponent * 0.72 + rgb.blueComponent * 0.07
+            if let tint {
+                // 用同色深浅区分相叠的部件，例如钟面指针、旗布纹样和火箭舷窗。
+                return mix(tint, .black, (1 - luminance) * 0.6).withAlphaComponent(tint.alphaComponent * rgb.alphaComponent)
+            }
+            let level = 0.34 + luminance * 0.55
             return NSColor(calibratedWhite: level, alpha: rgb.alphaComponent)
         }
 
@@ -39,7 +45,7 @@ enum AchievementBadgeArtwork {
 
         private func fill(_ path: NSBezierPath, _ color: NSColor, shaded: Bool = true) {
             let color = tone(color)
-            if shaded {
+            if shaded, tint == nil {
                 NSGradient(colors: [mix(color, .white, 0.30), color, mix(color, .black, 0.16)])?.draw(in: path, angle: -90)
             } else { color.setFill(); path.fill() }
         }
@@ -132,7 +138,7 @@ enum AchievementBadgeArtwork {
                 NSGraphicsContext.saveGraphicsState(); cloth.addClip()
                 for row in 0..<3 { for column in 0..<5 where (row + column).isMultiple(of: 2) { rect(16 + CGFloat(column) * 4, 12 + CGFloat(row) * 4, 4, 4, ink, radius: 0) } }
                 NSGraphicsContext.restoreGraphicsState()
-            } else { star(25, 18, radius: 3, color: gold) }
+            } else { star(25, 18, radius: 3, color: tint == nil ? gold : ink) }
             rect(11, 34, 10, 3, gold)
         }
 
@@ -160,8 +166,9 @@ enum AchievementBadgeArtwork {
 
         private func line(count: Int) {
             let size: CGFloat = count == 4 ? 6.6 : 5.6
-            let start = 24 - CGFloat(count) * (size + 0.7) / 2
-            for index in 0..<count { rect(start + CGFloat(index) * (size + 0.7), 23, size, 9, [blue, teal, gold, coral, base][index]) }
+            let stride = size + (tint == nil ? 0.7 : 1.6)
+            let start = 24 - CGFloat(count) * stride / 2
+            for index in 0..<count { rect(start + CGFloat(index) * stride, 23, size, 9, [blue, teal, gold, coral, base][index]) }
             star(24, 15, radius: count == 4 ? 4 : 6, color: gold)
         }
 
diff --git a/Sources/GameIcons.swift b/Sources/GameIcons.swift
index 7769165c7eb0175d7dfd1cdd9ff5356be53bd178..1942edb6612b6f7d8b14ab8b1e15c8b7216b88c9 100644
--- a/Sources/GameIcons.swift
+++ b/Sources/GameIcons.swift
@@ -97,7 +97,7 @@ enum GameIconRenderer {
     }
 }
 
-/// 所有成就徽章的唯一入口；正式界面和测试总览使用同一幅游戏主题图案。
+/// 成就徽章共用游戏主题图案，首页可以指定单色，其余入口使用原配色。
 enum AchievementIconCatalog {
     private static var cache: [String: NSImage] = [:]
 
@@ -105,11 +105,11 @@ enum AchievementIconCatalog {
         AchievementBadgeArtwork.accent(for: definition)
     }
 
-    static func image(for definition: AchievementDefinition, muted: Bool = false) -> NSImage {
-        let key = "\(definition.id).\(muted)"
+    static func image(for definition: AchievementDefinition, muted: Bool = false, tint: NSColor? = nil) -> NSImage {
+        let key = "\(definition.id).\(muted).\(tint?.description ?? "")"
         if let cached = cache[key] { return cached }
         let image = NSImage(size: NSSize(width: 48, height: 48), flipped: true) { _ in
-            AchievementBadgeArtwork.draw(definition, muted: muted)
+            AchievementBadgeArtwork.draw(definition, muted: muted, tint: tint)
             return true
         }
         image.isTemplate = false
diff --git a/Sources/HomeDashboardView.swift b/Sources/HomeDashboardView.swift
index 30e366cd7807bac297525323db1f718b3c37b840..43f0fb7b4139aa7cbb94f518b056bb31f6f64201 100644
--- a/Sources/HomeDashboardView.swift
+++ b/Sources/HomeDashboardView.swift
@@ -326,9 +326,8 @@ private final class HomeTouchBarGuideView: NSView {
 }
 
 private final class HomeAchievementButton: HomeButton {
-    private static let iconSize: CGFloat = 28
-    private static var iconBounds: [String: NSRect] = [:]
-    private static var icons: [String: NSImage] = [:]
+    private static let iconSize: CGFloat = 24
+    private static var iconBounds: [Int: NSRect] = [:]
     private(set) var definition: AchievementDefinition?
     private var unlocked = false
     private var displayedLanguage: AppLanguage?
@@ -360,11 +359,11 @@ private final class HomeAchievementButton: HomeButton {
         let title = AchievementText.string(definition.titleKey)
         // 仅成就图案与文字作为一组居中；完成/锁定状态独立固定在左侧。
         // 窄窗口先缩小字级，再按完整字符截短，避免较短的名称也出现省略号。
-        let key = "\(definition.id).\(unlocked)"
         let color = unlocked ? HomeDashboardStyle.ink : HomeDashboardStyle.muted
-        let artwork = Self.icon(for: definition, color: color, key: key)
-        let artworkBounds = Self.visibleBounds(of: artwork, key: key)
-        let fixedWidth = ceil(artworkBounds.width) + 9
+        let artwork = AchievementIconCatalog.image(for: definition, tint: color)
+        let artworkBounds = Self.visibleBounds(of: artwork, id: definition.id)
+        let artworkScale = Self.iconSize / max(artworkBounds.width, artworkBounds.height)
+        let fixedWidth = ceil(artworkBounds.width * artworkScale) + 9
         // 覆盖状态图标及抗锯齿边缘，并为图文居中在另一侧预留同等空间。
         let statusX = max(14, HomeDashboardStyle.edgeOffset(for: bounds.height / 2) + 4)
         let availableWidth = max(0, floor(bounds.width - (statusX + 22) * 2 - fixedWidth))
@@ -390,8 +389,8 @@ private final class HomeAchievementButton: HomeButton {
         let status = unlocked ? "checkmark.circle.fill" : "lock.fill"
         HomeStyle.symbol(status, in: NSRect(x: statusX, y: bounds.midY - 9, width: 18, height: 18),
                          color: unlocked ? HomeDashboardStyle.green : HomeDashboardStyle.muted)
-        artwork.draw(in: NSRect(x: startX - artworkBounds.minX, y: bounds.midY - artworkBounds.midY,
-                               width: Self.iconSize, height: Self.iconSize),
+        artwork.draw(in: NSRect(x: startX - artworkBounds.minX * artworkScale, y: bounds.midY - artworkBounds.midY * artworkScale,
+                               width: artwork.size.width * artworkScale, height: artwork.size.height * artworkScale),
                      from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
         if titleWidth > 0, let context = NSGraphicsContext.current?.cgContext {
             context.saveGState()
@@ -405,33 +404,9 @@ private final class HomeAchievementButton: HomeButton {
         }
     }
 
-    private static func icon(for definition: AchievementDefinition, color: NSColor, key: String) -> NSImage {
-        if let icon = icons[key] { return icon }
-        let symbols = [
-            1: "trophy", 2: "waveform", 3: "flag", 4: "sparkle", 5: "square.stack",
-            6: "square.3.layers.3d", 7: "link", 8: "wifi", 9: "point.topleft.down.to.point.bottomright.curvepath",
-            10: "stopwatch", 11: "stopwatch", 12: "stopwatch", 13: "flag.checkered", 14: "scope",
-            15: "scope", 16: "flag.checkered", 20: "ticket",
-        ]
-        let size = NSSize(width: iconSize, height: iconSize)
-        let icon = NSImage(size: size, flipped: true) { rect in
-            if let symbol = symbols[definition.id] {
-                GameIconRenderer.drawSymbol(symbol, in: rect, color: color)
-            } else {
-                AchievementIconCatalog.image(for: definition, muted: false)
-                    .draw(in: rect, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
-                color.setFill()
-                rect.fill(using: .sourceAtop)
-            }
-            return true
-        }
-        icons[key] = icon
-        return icon
-    }
-
-    private static func visibleBounds(of artwork: NSImage, key: String) -> NSRect {
-        if let cached = iconBounds[key] { return cached }
-        let canvas = NSRect(x: 0, y: 0, width: iconSize, height: iconSize)
+    private static func visibleBounds(of artwork: NSImage, id: Int) -> NSRect {
+        if let cached = iconBounds[id] { return cached }
+        let canvas = NSRect(origin: .zero, size: artwork.size)
         guard let data = artwork.tiffRepresentation, let image = NSBitmapImageRep(data: data) else { return canvas }
         var left = image.pixelsWide, right = -1, top = image.pixelsHigh, bottom = -1
         // 忽略透明留白与抗锯齿细边，用图案轮廓对齐。
@@ -443,11 +418,11 @@ private final class HomeAchievementButton: HomeButton {
             }
         }
         guard left <= right, top <= bottom else { return canvas }
-        let scaleX = iconSize / CGFloat(image.pixelsWide)
-        let scaleY = iconSize / CGFloat(image.pixelsHigh)
+        let scaleX = canvas.width / CGFloat(image.pixelsWide)
+        let scaleY = canvas.height / CGFloat(image.pixelsHigh)
         let result = NSRect(x: CGFloat(left) * scaleX, y: CGFloat(top) * scaleY,
                             width: CGFloat(right - left + 1) * scaleX, height: CGFloat(bottom - top + 1) * scaleY)
-        iconBounds[key] = result
+        iconBounds[id] = result
         return result
     }
 }
diff --git a/Tests/GameIconPresentationTests.swift b/Tests/GameIconPresentationTests.swift
index 8a939801e1b0d228ee654b8ece01b7e6987e6078..b3fd0985d8e50508f969c55241aeb7a11de098e2 100644
--- a/Tests/GameIconPresentationTests.swift
+++ b/Tests/GameIconPresentationTests.swift
@@ -68,6 +68,94 @@ final class GameIconPresentationTests: AchievementTestCase {
         }
     }
 
+    func testMonochromeAchievementIconsPreserveThirtyTwoDistinctDesigns() throws {
+        _ = NSApplication.shared
+        let definitions = AchievementDefinition.all
+        let referenceBounds = try definitions.map { inkBounds(try bitmap(AchievementIconCatalog.image(for: $0))) }
+
+        func colors(in bitmap: NSBitmapImageRep) -> (chroma: CGFloat, brightness: CGFloat) {
+            var chroma: CGFloat = 0
+            var brightness: CGFloat = 0
+            var count: CGFloat = 0
+            for y in 0..<bitmap.pixelsHigh {
+                for x in 0..<bitmap.pixelsWide {
+                    guard let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB), color.alphaComponent > 0.5 else { continue }
+                    let channels = [color.redComponent, color.greenComponent, color.blueComponent]
+                    chroma = max(chroma, (channels.max() ?? 0) - (channels.min() ?? 0))
+                    brightness += channels.reduce(0, +) / 3
+                    count += 1
+                }
+            }
+            return (chroma, brightness / max(1, count))
+        }
+
+        var representativeTones: [CGFloat] = []
+        for tint in [HomeDashboardStyle.ink, HomeDashboardStyle.muted] {
+            var artwork = Set<Data>()
+            for (definition, reference) in zip(definitions, referenceBounds) {
+                let pixels = try bitmap(AchievementIconCatalog.image(for: definition, tint: tint))
+                let ink = inkBounds(pixels)
+                XCTAssertGreaterThan(ink.width, 10, "成就 \(definition.id) 的单色图案应可见")
+                XCTAssertGreaterThan(ink.height, 10)
+                // 平涂与渐变对轮廓边缘的抗锯齿像素略有差异，两枚连排图标另加了格间距。
+                let widthTolerance: CGFloat = [5, 6].contains(definition.id) ? 6 : 3
+                XCTAssertEqual(ink.width, reference.width, accuracy: widthTolerance, "成就 \(definition.id) 轮廓宽度")
+                XCTAssertEqual(ink.height, reference.height, accuracy: 3, "成就 \(definition.id) 轮廓高度")
+                XCTAssertEqual(ink.midX, reference.midX, accuracy: 2, "成就 \(definition.id) 水平中心")
+                XCTAssertEqual(ink.midY, reference.midY, accuracy: 2, "成就 \(definition.id) 垂直中心")
+
+                // 只比较实际像素，避免 TIFF 的元数据或每行补齐字节被误判为图案差异。
+                XCTAssertFalse(pixels.isPlanar)
+                let bytes = try XCTUnwrap(pixels.bitmapData)
+                let rowLength = (pixels.pixelsWide * pixels.bitsPerPixel + 7) / 8
+                var raster = Data()
+                for y in 0..<pixels.pixelsHigh {
+                    raster.append(bytes.advanced(by: y * pixels.bytesPerRow), count: rowLength)
+                }
+                XCTAssertTrue(artwork.insert(raster).inserted, "成就 \(definition.id) 的单色图案应能与前面的图案区分")
+
+                if definition.id == 1 {
+                    let tone = colors(in: pixels)
+                    XCTAssertLessThan(tone.chroma, 0.18, "大厅徽章沿用低饱和度的灰蓝色系")
+                    XCTAssertGreaterThan(tone.brightness, 0.45)
+                    representativeTones.append(tone.brightness)
+                }
+            }
+            XCTAssertEqual(artwork.count, 32)
+        }
+        let first = try XCTUnwrap(definitions.first)
+        let colorful = try bitmap(AchievementIconCatalog.image(for: first))
+        XCTAssertGreaterThan(colors(in: colorful).chroma, 0.35, "默认成就图标仍保留彩色图案")
+        XCTAssertGreaterThan(try XCTUnwrap(representativeTones.first), try XCTUnwrap(representativeTones.last),
+                             "已解锁图案的浅色比未解锁图案更亮")
+    }
+
+    func testExportHomeWithMonochromeAchievementIcons() throws {
+        _ = NSApplication.shared
+        let original = Localizer.shared.language
+        defer { Localizer.shared.setLanguage(original) }
+        Localizer.shared.setLanguage(.chineseSimplified)
+        let unlocked = [1, 3, 4, 5, 7, 8, 9]
+        defaults.set(["version": 1, "unlocked": unlocked, "metrics": [:]], forKey: AchievementsManager.storageKey)
+        let progress = AchievementsManager(defaults: defaults)
+        XCTAssertEqual(progress.unlockedIDs().sorted(), unlocked)
+        let home = HomeDashboardView(frame: NSRect(x: 0, y: 0, width: 1585, height: 992))
+        home.refresh(snapshot: GameSnapshot(mode: .free, elapsedTime: 0, remainingTime: nil,
+                                           remainingSwaps: nil, isRunning: false, isFinished: false), mode: .free, manager: progress)
+        home.layoutSubtreeIfNeeded()
+
+        let badges = home.achievementPath.subviews.compactMap { $0 as? HomeButton }.filter { !$0.isHidden && $0.toolTip != nil }
+        let titles = unlocked.map { AchievementText.string(AchievementDefinition.all[$0 - 1].titleKey) }
+        XCTAssertEqual(badges.count, titles.count)
+        for (badge, title) in zip(badges, titles) {
+            XCTAssertTrue(badge.accessibilityLabel()?.contains(title) == true)
+        }
+        let image = try XCTUnwrap(home.bitmapImageRepForCachingDisplay(in: home.bounds))
+        home.cacheDisplay(in: home.bounds, to: image)
+        let url = FileManager.default.temporaryDirectory.appendingPathComponent("eliminate-home-monochrome-achievements.png")
+        try XCTUnwrap(image.representation(using: .png, properties: [:])).write(to: url)
+    }
+
     func testProductionPanelHasNoIconPreviewEntryAndDoesNotChangeProgress() throws {
         _ = NSApplication.shared
         let original = Localizer.shared.language
```
