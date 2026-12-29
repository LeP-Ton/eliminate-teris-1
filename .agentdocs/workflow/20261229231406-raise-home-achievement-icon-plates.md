# 成就之路采用方案 B 的双层卡片

## 背景与目标

会话-175 起落实会话-174 中确认的方案 B。沿用模式卡的双层结构，将成就图案置于左上前层，主卡显示名称，右侧显示无圆底绿色对勾或灰蓝色锁。保留原有排序、解锁规则、存档、进度条和详情入口。

## 实施与风险

- [x] 模式和成就共用斜面绘制逻辑，保持同一倾斜度、阴影、渐变和上沿高光。标准成就前层高 45 点，紧凑窗口按卡片宽高缩小。
- [x] 预留 7 点空间容纳前层，键盘焦点和点击范围覆盖凸出区域。窄窗口至少显示五枚成就。
- [x] 图案按可见轮廓居中，沿用成就页彩色和灰度状态。名称按可用空间适配，长名称省略时可悬停查看完整名称。
- [x] 改写原来针对左侧圆形状态和图文成组居中的断言，分别核对图案、标题和状态标识的像素范围，验证前层点击与对勾上方留空。

## 测试与结果

- TC-001 在独立测试存档上切换前五枚成就的锁定状态，检查左上图标颜色与右侧对勾。通过。
- TC-002 在五种语言、960 至 2560 点的五档窗口宽度下渲染成就卡，检查前层未被裁切、标题居中、状态间距、悬停标题和点击命中。通过。
- TC-003 按方案 B 的示例存档解锁第 1、3、4 项，检查 1224 × 976 的实际首页和 960 × 720 的中、英、俄文横栏。标准尺寸与参考图一致，窄窗口仍有五张卡片。通过。
- 运行 `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test`，111 项测试全部通过。
- 手动复核时运行 `./run.sh`，查看首页「成就之路」，点击左上图案与主卡应打开相应成就，缩窄窗口后悬停检查完整名称。

## 代码变更

以下为相对提交 `1280415` 的完整代码及测试差异。

```diff
diff --git a/Sources/HomeDashboardStyle.swift b/Sources/HomeDashboardStyle.swift
index f4692a3370de8baea0d0933459da8e8a32f07233..10f708c2749fb6a5cf847fb1bc7441dceba3105d 100644
--- a/Sources/HomeDashboardStyle.swift
+++ b/Sources/HomeDashboardStyle.swift
@@ -70,6 +70,31 @@ enum HomeDashboardStyle {
         face.stroke()
     }
 
+    /// 游戏模式和成就共用图标前层，厚度、受光和斜边随同一块面板缩放。
+    static func drawIconPlate(_ plate: NSRect, tint: CGFloat = 0) {
+        let depth = min(3.5, plate.height * 0.07)
+        let side = color(0x09151E)
+        let activeSide = color(0x12424B)
+        (side.blended(withFraction: tint, of: activeSide) ?? side).setFill()
+        slant(plate.offsetBy(dx: depth, dy: depth)).fill()
+
+        let upper = color(0x354858)
+        let lower = color(0x162631)
+        let edge = color(0x617889)
+        surface(plate,
+                colors: [upper.blended(withFraction: tint, of: color(0x236570)) ?? upper,
+                         lower.blended(withFraction: tint, of: color(0x0D303A)) ?? lower],
+                border: edge.blended(withFraction: tint * 0.72, of: cyan) ?? edge)
+
+        // 只提亮前层受光的一段上沿，让下沿的侧面保有厚度。
+        let cut = edgeOffset(for: plate.height)
+        let light = color(0xB4D3E8).blended(withFraction: tint * 0.55, of: cyan) ?? cyan
+        let highlight = NSRect(x: plate.minX + cut + 1.3, y: plate.minY + 1,
+                               width: (plate.width - cut) * 0.81, height: 1)
+        NSGradient(starting: light.withAlphaComponent(0.78), ending: light.withAlphaComponent(0))?
+            .draw(in: highlight, angle: 0)
+    }
+
     static func line(from start: NSPoint, to end: NSPoint, color: NSColor, width: CGFloat = 1) {
         let path = NSBezierPath()
         path.move(to: start)
diff --git a/Sources/HomeDashboardView.swift b/Sources/HomeDashboardView.swift
index 38cf27f409c2da2ea16fa65143a092f4dcca830f..384a1a4f01254a6eb08a7c60ccd8b93a0e5100da 100644
--- a/Sources/HomeDashboardView.swift
+++ b/Sources/HomeDashboardView.swift
@@ -169,7 +169,7 @@ final class HomeModeButton: HomeButton {
         let stroke = HomeDashboardStyle.border.blended(withFraction: tint, of: cyan) ?? cyan
         HomeDashboardStyle.surface(face, colors: colors, border: stroke,
                                    lineWidth: 1 + 1.7 * effect.selection)
-        drawIconPlate(iconPlateRect, tint: tint)
+        HomeDashboardStyle.drawIconPlate(iconPlateRect, tint: tint)
         drawModeIcon(in: modeIconRect, color: HomeDashboardStyle.ink.blended(withFraction: effect.selection, of: cyan) ?? cyan)
         let textX = face.minX + face.height * 0.83 + min(48, face.height * 0.56) + 13
         let textWidth = face.maxX - textX - max(31, face.height * 0.67)
@@ -187,31 +187,6 @@ final class HomeModeButton: HomeButton {
                                        preferred: min(16, face.height * 0.23))
     }
 
-    private func drawIconPlate(_ plate: NSRect, tint: CGFloat) {
-        let depth = min(3.5, plate.height * 0.07)
-        let side = HomeDashboardStyle.color(0x09151E)
-        let activeSide = HomeDashboardStyle.color(0x12424B)
-        (side.blended(withFraction: tint, of: activeSide) ?? side).setFill()
-        HomeDashboardStyle.slant(plate.offsetBy(dx: depth, dy: depth)).fill()
-
-        let upper = HomeDashboardStyle.color(0x354858)
-        let lower = HomeDashboardStyle.color(0x162631)
-        let edge = HomeDashboardStyle.color(0x617889)
-        let cyan = HomeDashboardStyle.cyan
-        HomeDashboardStyle.surface(plate,
-                                   colors: [upper.blended(withFraction: tint, of: HomeDashboardStyle.color(0x236570)) ?? upper,
-                                            lower.blended(withFraction: tint, of: HomeDashboardStyle.color(0x0D303A)) ?? lower],
-                                   border: edge.blended(withFraction: tint * 0.72, of: cyan) ?? edge)
-
-        // 只提亮前层受光的一段上沿，让下沿的侧面保有厚度。
-        let cut = HomeDashboardStyle.edgeOffset(for: plate.height)
-        let light = HomeDashboardStyle.color(0xB4D3E8).blended(withFraction: tint * 0.55, of: cyan) ?? cyan
-        let highlight = NSRect(x: plate.minX + cut + 1.3, y: plate.minY + 1,
-                               width: (plate.width - cut) * 0.81, height: 1)
-        NSGradient(starting: light.withAlphaComponent(0.78), ending: light.withAlphaComponent(0))?
-            .draw(in: highlight, angle: 0)
-    }
-
     private func drawModeIcon(in rect: NSRect, color: NSColor) {
         switch mode {
         case .free:
@@ -325,8 +300,8 @@ private final class HomeTouchBarGuideView: NSView {
     }
 }
 
-private final class HomeAchievementButton: HomeButton {
-    private static let iconSize: CGFloat = 24
+final class HomeAchievementButton: HomeButton {
+    static let iconPlateClearance: CGFloat = 7
     private static var iconBounds: [Int: NSRect] = [:]
     private(set) var definition: AchievementDefinition?
     private var unlocked = false
@@ -344,31 +319,62 @@ private final class HomeAchievementButton: HomeButton {
         self.unlocked = unlocked
         displayedLanguage = language
         displayedProgress = progress
-        toolTip = AchievementText.string(definition.descriptionKey) + "\n" + AchievementText.progress(definition, manager: manager)
+        // 长名称可能在卡片上省略，悬停时仍可读到完整标题。
+        toolTip = [AchievementText.string(definition.titleKey), AchievementText.string(definition.descriptionKey),
+                   AchievementText.progress(definition, manager: manager)].joined(separator: "\n")
         setAccessibilityLabel(AchievementText.title(definition, manager: manager))
         needsDisplay = true
     }
 
+    var faceRect: NSRect {
+        let top = Self.iconPlateClearance
+        return NSRect(x: 0.5, y: top + 0.5 + feedback.values.press * 0.5,
+                      width: bounds.width - 1, height: max(0, bounds.height - top - 1))
+    }
+
+    var iconPlateRect: NSRect {
+        let face = faceRect
+        // 窄窗口也保留五枚成就，略缩前层给名称留白。
+        let height = min(45, face.height * 0.77, face.width * 0.22)
+        return NSRect(x: face.minX + 2, y: face.minY - Self.iconPlateClearance + 0.5,
+                      width: height + HomeDashboardStyle.edgeOffset(for: height), height: height)
+    }
+
+    var statusCenter: NSPoint {
+        NSPoint(x: bounds.maxX - min(37, bounds.width * 0.19), y: faceRect.midY)
+    }
+
+    override var focusRingMaskBounds: NSRect { faceRect.union(iconPlateRect) }
+
+    override func drawFocusRingMask() {
+        HomeDashboardStyle.slant(faceRect).fill()
+        HomeDashboardStyle.slant(iconPlateRect).fill()
+    }
+
     override func draw(_ dirtyRect: NSRect) {
-        guard let definition else { return }
-        let effect = feedback.values
-        let border = HomeDashboardStyle.border.blended(withFraction: effect.hover * 0.66, of: HomeDashboardStyle.cyan) ?? HomeDashboardStyle.border
-        HomeDashboardStyle.surface(bounds.insetBy(dx: 0.5, dy: 0.5).offsetBy(dx: 0, dy: effect.press),
-                                   colors: [HomeDashboardStyle.color(0x212D37), HomeDashboardStyle.color(0x101B26)],
+        guard let definition, faceRect.height > 0, bounds.width > 1 else { return }
+        let face = faceRect
+        let plate = iconPlateRect
+        let hover = feedback.values.hover
+        let border = HomeDashboardStyle.border.blended(withFraction: hover * 0.66, of: HomeDashboardStyle.cyan) ?? HomeDashboardStyle.border
+        HomeDashboardStyle.surface(face, colors: [HomeDashboardStyle.color(0x212D37), HomeDashboardStyle.color(0x101B26)],
                                    border: border)
+        HomeDashboardStyle.drawIconPlate(plate, tint: hover * 0.26)
+        // 用可见轮廓对齐前层中心，保持与成就页相同的彩色和灰度图案。
+        let artwork = AchievementIconCatalog.image(for: definition, muted: !unlocked)
+        let ink = Self.visibleBounds(of: artwork, id: definition.id)
+        let scale = plate.height * 0.55 / max(ink.width, ink.height)
+        artwork.draw(in: NSRect(x: plate.midX - ink.midX * scale, y: plate.midY - ink.midY * scale,
+                                width: artwork.size.width * scale, height: artwork.size.height * scale),
+                     from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
+        drawStatus(at: statusCenter)
+
+        // 标题略向右补偿前层的宽度，左右均保留空隙，长名称先缩小再按字符截短。
+        let centerX = face.midX + 6
+        let availableWidth = max(0, floor(2 * min(centerX - plate.maxX, statusCenter.x - 15 - centerX)))
         let title = AchievementText.string(definition.titleKey)
-        // 仅成就图案与文字作为一组居中；完成/锁定状态独立固定在左侧。
-        // 窄窗口先缩小字级，再按完整字符截短，避免较短的名称也出现省略号。
         let color = unlocked ? HomeDashboardStyle.ink : HomeDashboardStyle.muted
-        // 与成就页共用彩色和灰度图案，标题颜色只影响文字。
-        let artwork = AchievementIconCatalog.image(for: definition, muted: !unlocked)
-        let artworkBounds = Self.visibleBounds(of: artwork, id: definition.id)
-        let artworkScale = Self.iconSize / max(artworkBounds.width, artworkBounds.height)
-        let fixedWidth = ceil(artworkBounds.width * artworkScale) + 9
-        // 覆盖状态图标及抗锯齿边缘，并为图文居中在另一侧预留同等空间。
-        let statusX = max(14, HomeDashboardStyle.edgeOffset(for: bounds.height / 2) + 4)
-        let availableWidth = max(0, floor(bounds.width - (statusX + 22) * 2 - fixedWidth))
-        let preferredSize = min(17, max(12, bounds.height * 0.28))
+        let preferredSize = min(17, max(12, face.height * 0.28))
         let titleSize = GameLobbyStyle.fittedSize(title, width: availableWidth - 2, preferred: preferredSize,
                                                   minimum: 12, weight: .bold)
         let font = NSFont.systemFont(ofSize: titleSize, weight: .bold)
@@ -385,18 +391,10 @@ private final class HomeAchievementButton: HomeButton {
         // 按截断后字形的实际轮廓居中，兼顾没有下伸笔画的标题和各语言的字体回退。
         let tilt = CGAffineTransform(a: 1, b: 0, c: HomeDashboardStyle.letterSlant, d: 1, tx: 0, ty: 0)
         let textBounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds).applying(tilt)
-        let titleWidth = displayedTitle.isEmpty || textBounds.isNull ? 0 : textBounds.width
-        let startX = bounds.midX - (fixedWidth + titleWidth) / 2
-        let status = unlocked ? "checkmark.circle.fill" : "lock.fill"
-        HomeStyle.symbol(status, in: NSRect(x: statusX, y: bounds.midY - 9, width: 18, height: 18),
-                         color: unlocked ? HomeDashboardStyle.green : HomeDashboardStyle.muted)
-        artwork.draw(in: NSRect(x: startX - artworkBounds.minX * artworkScale, y: bounds.midY - artworkBounds.midY * artworkScale,
-                               width: artwork.size.width * artworkScale, height: artwork.size.height * artworkScale),
-                     from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
-        if titleWidth > 0, let context = NSGraphicsContext.current?.cgContext {
+        if !textBounds.isEmpty, let context = NSGraphicsContext.current?.cgContext {
             context.saveGState()
             // 当前视图的 y 向下，文字绘制坐标的 y 向上。
-            context.translateBy(x: startX + fixedWidth - textBounds.minX, y: bounds.midY + textBounds.midY)
+            context.translateBy(x: centerX - textBounds.midX, y: face.midY + textBounds.midY)
             context.scaleBy(x: 1, y: -1)
             context.textMatrix = tilt
             context.textPosition = .zero
@@ -405,6 +403,22 @@ private final class HomeAchievementButton: HomeButton {
         }
     }
 
+    private func drawStatus(at center: NSPoint) {
+        guard unlocked else {
+            HomeStyle.symbol("lock.fill", in: NSRect(x: center.x - 8, y: center.y - 8, width: 16, height: 16),
+                             color: HomeDashboardStyle.muted)
+            return
+        }
+        // 直切端点和尖角与斜卡呼应，去掉原来的圆形底板。
+        let check = NSBezierPath()
+        check.move(to: NSPoint(x: center.x - 6, y: center.y - 0.6))
+        check.line(to: NSPoint(x: center.x - 2.4, y: center.y + 4))
+        check.line(to: NSPoint(x: center.x + 6.7, y: center.y - 4.8))
+        check.lineWidth = 2.6
+        HomeDashboardStyle.green.setStroke()
+        check.stroke()
+    }
+
     private static func visibleBounds(of artwork: NSImage, id: Int) -> NSRect {
         if let cached = iconBounds[id] { return cached }
         let canvas = NSRect(origin: .zero, size: artwork.size)
@@ -486,11 +500,14 @@ final class HomeAchievementPathView: NSView {
         let gap: CGFloat = 10
         let columns = min(badges.count, max(5, Int((width + gap) / 193)))
         let badgeWidth = max(0, width - CGFloat(columns - 1) * gap) / CGFloat(columns)
-        let rowY = min(71, bounds.height * 0.46)
+        // 保持主卡原有基线，把凸出部分纳入按钮，避免绘制裁切并支持点击。
+        let clearance = HomeAchievementButton.iconPlateClearance
+        let rowY = min(bounds.height, max(all.frame.maxY + clearance, min(71, bounds.height * 0.46)))
         for (index, badge) in badges.enumerated() {
             badge.isHidden = index >= columns
             guard !badge.isHidden else { continue }
-            badge.frame = NSRect(x: CGFloat(index) * (badgeWidth + gap), y: rowY, width: badgeWidth, height: min(62, bounds.height - rowY))
+            badge.frame = NSRect(x: CGFloat(index) * (badgeWidth + gap), y: rowY - clearance,
+                                 width: badgeWidth, height: min(62, bounds.height - rowY) + clearance)
         }
     }
 
diff --git a/Tests/GameIconPresentationTests.swift b/Tests/GameIconPresentationTests.swift
index 1c96a731bed213bf65bd0f82b9944c32fff6229e..5ac5dceaeccc0589afd672239ff529f148f7878e 100644
--- a/Tests/GameIconPresentationTests.swift
+++ b/Tests/GameIconPresentationTests.swift
@@ -79,22 +79,33 @@ final class GameIconPresentationTests: AchievementTestCase {
             defaults.set(["version": 1, "unlocked": unlocked, "metrics": [:]], forKey: AchievementsManager.storageKey)
             path.refresh(manager: AchievementsManager(defaults: defaults))
             path.layoutSubtreeIfNeeded()
-            let badges = path.subviews.compactMap { $0 as? HomeButton }.filter { !$0.isHidden && $0.toolTip != nil }
+            let badges = path.subviews.compactMap { $0 as? HomeAchievementButton }.filter { !$0.isHidden }
             XCTAssertEqual(badges.count, 5)
             for badge in badges {
                 let pixels = try XCTUnwrap(badge.bitmapImageRepForCachingDisplay(in: badge.bounds))
                 badge.cacheDisplay(in: badge.bounds, to: pixels)
-                // 排除左侧绿色对勾，只统计图案所在区域的高饱和度像素。
+                // 只统计左上前层，右侧绿色对勾不能被视为彩色图案。
+                let plate = badge.iconPlateRect
                 let scale = CGFloat(pixels.pixelsWide) / badge.bounds.width
                 var colorfulPixels = 0
                 for y in 0..<pixels.pixelsHigh {
-                    for x in Int(44 * scale)..<(pixels.pixelsWide / 2) {
+                    for x in Int(plate.minX * scale)..<Int(plate.maxX * scale) {
                         guard let color = pixels.colorAt(x: x, y: y)?.usingColorSpace(.sRGB), color.alphaComponent > 0.5 else { continue }
                         let channels = [color.redComponent, color.greenComponent, color.blueComponent]
                         if (channels.max() ?? 0) - (channels.min() ?? 0) > 0.35 { colorfulPixels += 1 }
                     }
                 }
                 let name = badge.accessibilityLabel() ?? "成就"
+                // 对勾下折点应为绿色，上方留空。圆形实底会把两处同时填满。
+                let center = badge.statusCenter
+                func isGreen(_ offsetY: CGFloat) throws -> Bool {
+                    let x = Int((center.x - 2.4) * scale)
+                    let y = Int((center.y + offsetY) * CGFloat(pixels.pixelsHigh) / badge.bounds.height)
+                    let color = try XCTUnwrap(pixels.colorAt(x: x, y: y)?.usingColorSpace(.sRGB))
+                    return color.greenComponent - color.redComponent > 0.3
+                }
+                XCTAssertFalse(try isGreen(-4), name)
+                XCTAssertEqual(try isGreen(3.5), !unlocked.isEmpty, name)
                 if unlocked.isEmpty {
                     XCTAssertEqual(colorfulPixels, 0, "\(name) 未解锁时应显示灰度图案")
                 } else {
@@ -171,7 +182,7 @@ final class GameIconPresentationTests: AchievementTestCase {
         try XCTUnwrap(bitmap.representation(using: .png, properties: [:])).write(to: FileManager.default.temporaryDirectory.appendingPathComponent("eliminate-game-badge-labels.png"))
     }
 
-    func testHomeBadgesStayCenteredAtFullscreenWidths() throws {
+    func testHomeBadgePlatesTitlesAndStatusAcrossWindowWidths() throws {
         _ = NSApplication.shared
         let original = Localizer.shared.language
         defer { Localizer.shared.setLanguage(original) }
@@ -187,41 +198,56 @@ final class GameIconPresentationTests: AchievementTestCase {
                     home.setFrameSize(NSSize(width: width, height: width > 1440 ? 1080 : 800))
                     home.refresh(snapshot: snapshot, mode: .free, manager: progress)
                     home.layoutSubtreeIfNeeded()
-                    let badges = home.achievementPath.subviews.compactMap { $0 as? HomeButton }.filter { !$0.isHidden && $0.toolTip != nil }
+                    let badges = home.achievementPath.subviews.compactMap { $0 as? HomeAchievementButton }.filter { !$0.isHidden }
                     XCTAssertGreaterThanOrEqual(badges.count, 5)
                     for badge in badges {
                         let name = badge.accessibilityLabel() ?? "成就"
+                        let context = "\(language.rawValue) / \(width) / \(name)"
+                        let definition = try XCTUnwrap(badge.definition)
+                        XCTAssertTrue(badge.toolTip?.hasPrefix(AchievementText.string(definition.titleKey)) == true, context)
+                        let plate = badge.iconPlateRect
+                        let face = badge.faceRect
+                        XCTAssertTrue(badge.bounds.contains(plate), context)
+                        XCTAssertGreaterThan(face.minY - plate.minY, 5, context)
+                        XCTAssertLessThan(plate.maxY, face.maxY, context)
+                        let top = NSPoint(x: plate.midX, y: plate.minY + 3)
+                        XCTAssertTrue(home.achievementPath.hitTest(badge.convert(top, to: home)) === badge, context)
+
                         let pixels = try XCTUnwrap(badge.bitmapImageRepForCachingDisplay(in: badge.bounds))
                         badge.cacheDisplay(in: badge.bounds, to: pixels)
                         let scale = CGFloat(pixels.pixelsWide) / badge.bounds.width
                         let verticalScale = CGFloat(pixels.pixelsHigh) / badge.bounds.height
-                        var minX = pixels.pixelsWide, minY = pixels.pixelsHigh, maxX = -1, maxY = -1
-                        var statusMinX = pixels.pixelsWide, statusMaxX = -1
-                        // 状态标记单独检查；按亮度将图案与文字从深色卡面中提取。
-                        let statusCenter = max(14, HomeDashboardStyle.edgeOffset(for: badge.bounds.height / 2) + 4) + 9
-                        let insetX = Int(8 * scale), insetY = Int(4 * verticalScale)
-                        for y in stride(from: insetY, to: pixels.pixelsHigh - insetY, by: 2) {
-                            for x in stride(from: insetX, to: pixels.pixelsWide - insetX, by: 2) {
+                        let raisedPixel = try XCTUnwrap(pixels.colorAt(x: Int(top.x * scale), y: Int(top.y * verticalScale)))
+                        XCTAssertGreaterThan(raisedPixel.alphaComponent, 0.7, context)
+
+                        // 分开测量前层图案、居中标题和右侧状态的实际像素轮廓。
+                        var icon = NSRect.null, title = NSRect.null, status = NSRect.null
+                        let statusX = badge.statusCenter.x
+                        for y in stride(from: Int(6 * verticalScale), to: pixels.pixelsHigh - Int(4 * verticalScale), by: 2) {
+                            for x in stride(from: Int(8 * scale), to: pixels.pixelsWide - Int(8 * scale), by: 2) {
                                 guard let color = pixels.colorAt(x: x, y: y)?.usingColorSpace(.sRGB),
                                       color.alphaComponent > 0.5,
-                                      max(color.redComponent, color.greenComponent, color.blueComponent) > 0.58 else { continue }
-                                if CGFloat(x) / scale < statusCenter + 11 {
-                                    statusMinX = min(statusMinX, x); statusMaxX = max(statusMaxX, x)
+                                      max(color.redComponent, color.greenComponent, color.blueComponent) > 0.60 else { continue }
+                                let point = NSRect(x: CGFloat(x) / scale, y: CGFloat(y) / verticalScale,
+                                                   width: 1 / scale, height: 1 / verticalScale)
+                                if point.midX < plate.maxX - 4 {
+                                    icon = icon.union(point)
+                                } else if point.midX > statusX - 12 {
+                                    status = status.union(point)
                                 } else {
-                                    minX = min(minX, x); maxX = max(maxX, x)
-                                    minY = min(minY, y); maxY = max(maxY, y)
+                                    title = title.union(point)
                                 }
                             }
                         }
-                        XCTAssertGreaterThan(maxX, minX)
-                        XCTAssertGreaterThan(statusMaxX, statusMinX, "完成/锁定标记应独立保留在左侧")
-                        XCTAssertEqual(CGFloat(statusMinX + statusMaxX + 1) / (2 * scale), statusCenter, accuracy: 2,
-                                       "状态标记与斜边的间距不应随名称或窗口宽度改变")
-                        let centerX = CGFloat(minX + maxX + 1) / (2 * scale)
-                        let centerY = CGFloat(minY + maxY + 1) / (2 * verticalScale)
-                        // 与实际绘制相比，隔点取样及浅色边缘过滤会略微改变测得的轮廓。
-                        XCTAssertEqual(centerX, badge.bounds.midX, accuracy: 5, "\(language.rawValue) / \(width) / \(name)：仅成就图案与文字水平居中")
-                        XCTAssertEqual(centerY, badge.bounds.midY, accuracy: 4, "\(language.rawValue) / \(width) / \(name)：标签图文应垂直居中")
+                        XCTAssertFalse(icon.isNull || title.isNull || status.isNull, context)
+                        XCTAssertEqual(icon.midX, plate.midX, accuracy: 4, context)
+                        XCTAssertEqual(icon.midY, plate.midY, accuracy: 4, context)
+                        XCTAssertEqual(title.midX, face.midX + 6, accuracy: 3, context)
+                        XCTAssertEqual(title.midY, face.midY, accuracy: 3, context)
+                        XCTAssertEqual(status.midX, badge.bounds.maxX - min(37, badge.bounds.width * 0.19), accuracy: 2, context)
+                        XCTAssertEqual(status.midY, face.midY, accuracy: 2, context)
+                        XCTAssertGreaterThan(title.minX - icon.maxX, 4, context)
+                        XCTAssertGreaterThan(status.minX - title.maxX, 4, context)
                     }
                     if language == .chineseSimplified, width == 1920, !unlocked.isEmpty {
                         let rect = try XCTUnwrap(badges.map(\.frame).reduce(nil as NSRect?) { $0?.union($1) ?? $1 })
```
