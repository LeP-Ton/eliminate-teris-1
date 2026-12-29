# 首页与成就页统一解锁图标配色

## 背景与目标

会话-163 起按用户选择，取代上一轮首页专用的单色方案。两处均在未解锁时显示灰度图案，解锁后显示原版彩色渐变。

## 实施与验证

- [x] 首页按成就编号和解锁状态从成就页共用的图标目录取图。移除专用着色、间距分支和缓存键，保留可见轮廓缩放、左侧状态图标及现有文字样式。
- [x] 在同一首页成就栏上先显示锁定状态，再解锁前五项。测试排除左侧对勾，检查实际图案区域的彩色像素。专项测试通过。
- [x] 用独立测试存档渲染「小试身手」「指尖火花」「四格齐鸣」两种状态并对照，未修改玩家进度。
- [x] 运行 `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test`，111 项测试全部通过。逐行差异已通过反向应用检查。

## 测试方法

运行 `./run.sh`，在首页「成就之路」查看图标，再打开「查看全部」比较同一成就。未解锁图案应为灰度，解锁后两处均应显示相同的彩色图案。

## 代码变更

以会话-163 开始前工作区的单色方案为基准，包含上一轮未提交代码的移除。

```diff
diff --git a/Sources/AchievementBadgeArtwork.swift b/Sources/AchievementBadgeArtwork.swift
index 5e1137de7255bf0e2aeaa297bdc5d0794fdf11be..8d9898508cd835a4289be846ba7382b4ec8ac89f 100644
--- a/Sources/AchievementBadgeArtwork.swift
+++ b/Sources/AchievementBadgeArtwork.swift
@@ -1,6 +1,6 @@
 import Cocoa
 
-/// 成就图案共用透明背景，支持原配色和首页单色。
+/// 成就专用的彩色游戏图案，使用透明背景，不绘制外框或底板。
 /// 所有几何以 48 点画布绘制，不依赖系统功能图标或玩家解锁状态。
 enum AchievementBadgeArtwork {
     static func accent(for definition: AchievementDefinition) -> NSColor {
@@ -14,14 +14,13 @@ enum AchievementBadgeArtwork {
         }
     }
 
-    static func draw(_ definition: AchievementDefinition, muted: Bool, tint: NSColor?) {
-        Painter(base: accent(for: definition), muted: muted, tint: tint).draw(definition)
+    static func draw(_ definition: AchievementDefinition, muted: Bool) {
+        Painter(base: accent(for: definition), muted: muted).draw(definition)
     }
 
     private struct Painter {
         let base: NSColor
         let muted: Bool
-        let tint: NSColor?
         private let gold = NSColor(calibratedRed: 1, green: 0.73, blue: 0.13, alpha: 1)
         private let coral = NSColor(calibratedRed: 0.98, green: 0.33, blue: 0.28, alpha: 1)
         private let blue = NSColor(calibratedRed: 0.12, green: 0.57, blue: 0.95, alpha: 1)
@@ -29,13 +28,8 @@ enum AchievementBadgeArtwork {
         private let ink = NSColor(calibratedRed: 0.20, green: 0.24, blue: 0.33, alpha: 1)
 
         private func tone(_ color: NSColor) -> NSColor {
-            guard muted || tint != nil, let rgb = color.usingColorSpace(.deviceRGB) else { return color }
-            let luminance = rgb.redComponent * 0.21 + rgb.greenComponent * 0.72 + rgb.blueComponent * 0.07
-            if let tint {
-                // 用同色深浅区分相叠的部件，例如钟面指针、旗布纹样和火箭舷窗。
-                return mix(tint, .black, (1 - luminance) * 0.6).withAlphaComponent(tint.alphaComponent * rgb.alphaComponent)
-            }
-            let level = 0.34 + luminance * 0.55
+            guard muted, let rgb = color.usingColorSpace(.deviceRGB) else { return color }
+            let level = 0.34 + (rgb.redComponent * 0.21 + rgb.greenComponent * 0.72 + rgb.blueComponent * 0.07) * 0.55
             return NSColor(calibratedWhite: level, alpha: rgb.alphaComponent)
         }
 
@@ -45,7 +39,7 @@ enum AchievementBadgeArtwork {
 
         private func fill(_ path: NSBezierPath, _ color: NSColor, shaded: Bool = true) {
             let color = tone(color)
-            if shaded, tint == nil {
+            if shaded {
                 NSGradient(colors: [mix(color, .white, 0.30), color, mix(color, .black, 0.16)])?.draw(in: path, angle: -90)
             } else { color.setFill(); path.fill() }
         }
@@ -138,7 +132,7 @@ enum AchievementBadgeArtwork {
                 NSGraphicsContext.saveGraphicsState(); cloth.addClip()
                 for row in 0..<3 { for column in 0..<5 where (row + column).isMultiple(of: 2) { rect(16 + CGFloat(column) * 4, 12 + CGFloat(row) * 4, 4, 4, ink, radius: 0) } }
                 NSGraphicsContext.restoreGraphicsState()
-            } else { star(25, 18, radius: 3, color: tint == nil ? gold : ink) }
+            } else { star(25, 18, radius: 3, color: gold) }
             rect(11, 34, 10, 3, gold)
         }
 
@@ -166,9 +160,8 @@ enum AchievementBadgeArtwork {
 
         private func line(count: Int) {
             let size: CGFloat = count == 4 ? 6.6 : 5.6
-            let stride = size + (tint == nil ? 0.7 : 1.6)
-            let start = 24 - CGFloat(count) * stride / 2
-            for index in 0..<count { rect(start + CGFloat(index) * stride, 23, size, 9, [blue, teal, gold, coral, base][index]) }
+            let start = 24 - CGFloat(count) * (size + 0.7) / 2
+            for index in 0..<count { rect(start + CGFloat(index) * (size + 0.7), 23, size, 9, [blue, teal, gold, coral, base][index]) }
             star(24, 15, radius: count == 4 ? 4 : 6, color: gold)
         }
 
diff --git a/Sources/GameIcons.swift b/Sources/GameIcons.swift
index 1942edb6612b6f7d8b14ab8b1e15c8b7216b88c9..7769165c7eb0175d7dfd1cdd9ff5356be53bd178 100644
--- a/Sources/GameIcons.swift
+++ b/Sources/GameIcons.swift
@@ -97,7 +97,7 @@ enum GameIconRenderer {
     }
 }
 
-/// 成就徽章共用游戏主题图案，首页可以指定单色，其余入口使用原配色。
+/// 所有成就徽章的唯一入口；正式界面和测试总览使用同一幅游戏主题图案。
 enum AchievementIconCatalog {
     private static var cache: [String: NSImage] = [:]
 
@@ -105,11 +105,11 @@ enum AchievementIconCatalog {
         AchievementBadgeArtwork.accent(for: definition)
     }
 
-    static func image(for definition: AchievementDefinition, muted: Bool = false, tint: NSColor? = nil) -> NSImage {
-        let key = "\(definition.id).\(muted).\(tint?.description ?? "")"
+    static func image(for definition: AchievementDefinition, muted: Bool = false) -> NSImage {
+        let key = "\(definition.id).\(muted)"
         if let cached = cache[key] { return cached }
         let image = NSImage(size: NSSize(width: 48, height: 48), flipped: true) { _ in
-            AchievementBadgeArtwork.draw(definition, muted: muted, tint: tint)
+            AchievementBadgeArtwork.draw(definition, muted: muted)
             return true
         }
         image.isTemplate = false
diff --git a/Sources/HomeDashboardView.swift b/Sources/HomeDashboardView.swift
index 43f0fb7b4139aa7cbb94f518b056bb31f6f64201..38cf27f409c2da2ea16fa65143a092f4dcca830f 100644
--- a/Sources/HomeDashboardView.swift
+++ b/Sources/HomeDashboardView.swift
@@ -360,7 +360,8 @@ private final class HomeAchievementButton: HomeButton {
         // 仅成就图案与文字作为一组居中；完成/锁定状态独立固定在左侧。
         // 窄窗口先缩小字级，再按完整字符截短，避免较短的名称也出现省略号。
         let color = unlocked ? HomeDashboardStyle.ink : HomeDashboardStyle.muted
-        let artwork = AchievementIconCatalog.image(for: definition, tint: color)
+        // 与成就页共用彩色和灰度图案，标题颜色只影响文字。
+        let artwork = AchievementIconCatalog.image(for: definition, muted: !unlocked)
         let artworkBounds = Self.visibleBounds(of: artwork, id: definition.id)
         let artworkScale = Self.iconSize / max(artworkBounds.width, artworkBounds.height)
         let fixedWidth = ceil(artworkBounds.width * artworkScale) + 9
diff --git a/Tests/GameIconPresentationTests.swift b/Tests/GameIconPresentationTests.swift
index b3fd0985d8e50508f969c55241aeb7a11de098e2..1c96a731bed213bf65bd0f82b9944c32fff6229e 100644
--- a/Tests/GameIconPresentationTests.swift
+++ b/Tests/GameIconPresentationTests.swift
@@ -68,92 +68,40 @@ final class GameIconPresentationTests: AchievementTestCase {
         }
     }
 
-    func testMonochromeAchievementIconsPreserveThirtyTwoDistinctDesigns() throws {
+    func testHomeBadgesChangeFromGrayscaleToColorWhenUnlocked() throws {
         _ = NSApplication.shared
-        let definitions = AchievementDefinition.all
-        let referenceBounds = try definitions.map { inkBounds(try bitmap(AchievementIconCatalog.image(for: $0))) }
-
-        func colors(in bitmap: NSBitmapImageRep) -> (chroma: CGFloat, brightness: CGFloat) {
-            var chroma: CGFloat = 0
-            var brightness: CGFloat = 0
-            var count: CGFloat = 0
-            for y in 0..<bitmap.pixelsHigh {
-                for x in 0..<bitmap.pixelsWide {
-                    guard let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB), color.alphaComponent > 0.5 else { continue }
-                    let channels = [color.redComponent, color.greenComponent, color.blueComponent]
-                    chroma = max(chroma, (channels.max() ?? 0) - (channels.min() ?? 0))
-                    brightness += channels.reduce(0, +) / 3
-                    count += 1
-                }
-            }
-            return (chroma, brightness / max(1, count))
-        }
-
-        var representativeTones: [CGFloat] = []
-        for tint in [HomeDashboardStyle.ink, HomeDashboardStyle.muted] {
-            var artwork = Set<Data>()
-            for (definition, reference) in zip(definitions, referenceBounds) {
-                let pixels = try bitmap(AchievementIconCatalog.image(for: definition, tint: tint))
-                let ink = inkBounds(pixels)
-                XCTAssertGreaterThan(ink.width, 10, "成就 \(definition.id) 的单色图案应可见")
-                XCTAssertGreaterThan(ink.height, 10)
-                // 平涂与渐变对轮廓边缘的抗锯齿像素略有差异，两枚连排图标另加了格间距。
-                let widthTolerance: CGFloat = [5, 6].contains(definition.id) ? 6 : 3
-                XCTAssertEqual(ink.width, reference.width, accuracy: widthTolerance, "成就 \(definition.id) 轮廓宽度")
-                XCTAssertEqual(ink.height, reference.height, accuracy: 3, "成就 \(definition.id) 轮廓高度")
-                XCTAssertEqual(ink.midX, reference.midX, accuracy: 2, "成就 \(definition.id) 水平中心")
-                XCTAssertEqual(ink.midY, reference.midY, accuracy: 2, "成就 \(definition.id) 垂直中心")
-
-                // 只比较实际像素，避免 TIFF 的元数据或每行补齐字节被误判为图案差异。
-                XCTAssertFalse(pixels.isPlanar)
-                let bytes = try XCTUnwrap(pixels.bitmapData)
-                let rowLength = (pixels.pixelsWide * pixels.bitsPerPixel + 7) / 8
-                var raster = Data()
+        let original = Localizer.shared.language
+        defer { Localizer.shared.setLanguage(original) }
+        Localizer.shared.setLanguage(.chineseSimplified)
+        let path = HomeAchievementPathView(frame: NSRect(x: 0, y: 0, width: 1120, height: 140))
+        // 两次刷新保持前五枚成就的顺序，检查已有按钮能否随解锁切换配色。
+        for unlocked in [[], [1, 2, 3, 4, 5]] {
+            defaults.set(["version": 1, "unlocked": unlocked, "metrics": [:]], forKey: AchievementsManager.storageKey)
+            path.refresh(manager: AchievementsManager(defaults: defaults))
+            path.layoutSubtreeIfNeeded()
+            let badges = path.subviews.compactMap { $0 as? HomeButton }.filter { !$0.isHidden && $0.toolTip != nil }
+            XCTAssertEqual(badges.count, 5)
+            for badge in badges {
+                let pixels = try XCTUnwrap(badge.bitmapImageRepForCachingDisplay(in: badge.bounds))
+                badge.cacheDisplay(in: badge.bounds, to: pixels)
+                // 排除左侧绿色对勾，只统计图案所在区域的高饱和度像素。
+                let scale = CGFloat(pixels.pixelsWide) / badge.bounds.width
+                var colorfulPixels = 0
                 for y in 0..<pixels.pixelsHigh {
-                    raster.append(bytes.advanced(by: y * pixels.bytesPerRow), count: rowLength)
+                    for x in Int(44 * scale)..<(pixels.pixelsWide / 2) {
+                        guard let color = pixels.colorAt(x: x, y: y)?.usingColorSpace(.sRGB), color.alphaComponent > 0.5 else { continue }
+                        let channels = [color.redComponent, color.greenComponent, color.blueComponent]
+                        if (channels.max() ?? 0) - (channels.min() ?? 0) > 0.35 { colorfulPixels += 1 }
+                    }
                 }
-                XCTAssertTrue(artwork.insert(raster).inserted, "成就 \(definition.id) 的单色图案应能与前面的图案区分")
-
-                if definition.id == 1 {
-                    let tone = colors(in: pixels)
-                    XCTAssertLessThan(tone.chroma, 0.18, "大厅徽章沿用低饱和度的灰蓝色系")
-                    XCTAssertGreaterThan(tone.brightness, 0.45)
-                    representativeTones.append(tone.brightness)
+                let name = badge.accessibilityLabel() ?? "成就"
+                if unlocked.isEmpty {
+                    XCTAssertEqual(colorfulPixels, 0, "\(name) 未解锁时应显示灰度图案")
+                } else {
+                    XCTAssertGreaterThan(colorfulPixels, 10, "\(name) 解锁后应显示彩色图案")
                 }
             }
-            XCTAssertEqual(artwork.count, 32)
-        }
-        let first = try XCTUnwrap(definitions.first)
-        let colorful = try bitmap(AchievementIconCatalog.image(for: first))
-        XCTAssertGreaterThan(colors(in: colorful).chroma, 0.35, "默认成就图标仍保留彩色图案")
-        XCTAssertGreaterThan(try XCTUnwrap(representativeTones.first), try XCTUnwrap(representativeTones.last),
-                             "已解锁图案的浅色比未解锁图案更亮")
-    }
-
-    func testExportHomeWithMonochromeAchievementIcons() throws {
-        _ = NSApplication.shared
-        let original = Localizer.shared.language
-        defer { Localizer.shared.setLanguage(original) }
-        Localizer.shared.setLanguage(.chineseSimplified)
-        let unlocked = [1, 3, 4, 5, 7, 8, 9]
-        defaults.set(["version": 1, "unlocked": unlocked, "metrics": [:]], forKey: AchievementsManager.storageKey)
-        let progress = AchievementsManager(defaults: defaults)
-        XCTAssertEqual(progress.unlockedIDs().sorted(), unlocked)
-        let home = HomeDashboardView(frame: NSRect(x: 0, y: 0, width: 1585, height: 992))
-        home.refresh(snapshot: GameSnapshot(mode: .free, elapsedTime: 0, remainingTime: nil,
-                                           remainingSwaps: nil, isRunning: false, isFinished: false), mode: .free, manager: progress)
-        home.layoutSubtreeIfNeeded()
-
-        let badges = home.achievementPath.subviews.compactMap { $0 as? HomeButton }.filter { !$0.isHidden && $0.toolTip != nil }
-        let titles = unlocked.map { AchievementText.string(AchievementDefinition.all[$0 - 1].titleKey) }
-        XCTAssertEqual(badges.count, titles.count)
-        for (badge, title) in zip(badges, titles) {
-            XCTAssertTrue(badge.accessibilityLabel()?.contains(title) == true)
         }
-        let image = try XCTUnwrap(home.bitmapImageRepForCachingDisplay(in: home.bounds))
-        home.cacheDisplay(in: home.bounds, to: image)
-        let url = FileManager.default.temporaryDirectory.appendingPathComponent("eliminate-home-monochrome-achievements.png")
-        try XCTUnwrap(image.representation(using: .png, properties: [:])).write(to: url)
     }
 
     func testProductionPanelHasNoIconPreviewEntryAndDoesNotChangeProgress() throws {
```
