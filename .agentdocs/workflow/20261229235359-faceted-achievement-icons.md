# 32 枚成就图标重绘

## 背景与目标
- 会话-3 起在 `experiment/icon-exploration` 分支探索成就图标，基线为 `5e790d6`。原工作树未提交的图案改动保持独立。
- 在大厅深蓝斜板和成就列表中保持图案轮廓清晰，让锁定态仍可识别题材和等级。

## 约束与原则
- 沿用 `AchievementIconCatalog` 的 48 点透明图像、按编号与解锁状态缓存的方式，内部以 96 单位绘制矢量路径。无新资源包或外部依赖。
- 不修改成就编号、判定、进度、存档、触控栏和点击范围。

## 阶段与进展
- [x] 重画入门、技巧、挑战和累计图案，统一切面、金属高光与暗部。棋盘形状从 `PieceKind.blocks` 读取，百、千、万级分别使用一、二、三星和不同翼展。
- [x] 首页可见轮廓由斜板高度的 55% 调至 66%，沿用轮廓中心定位。测试总览并排展示彩色大图和 30 点锁定图。
- [x] 针对小尺寸检查收紧三环、火箭和票券外沿，压暗锁定方块侧边，补亮五格闪电下端。

## 关键风险与测试用例
### TC-001 小图边界和灰度
- 高优先级。运行 `GameIconPresentationTests.testSmallBadgesKeepSilhouettesContrastAndDistinctLockedTiers`，将两种状态分别绘制到 24 点画布上，检查轮廓一致、四边留白、饱和色和灰度明暗，验证全部锁定图仍互异。已通过。

### TC-002 原生预览和交互
- 高优先级。使用 Xcode 开发目录执行 `swift test --filter GameIconPresentationTests`。覆盖五种语言、五组窗口宽度、首页定位、点击、锁定配色、等级唯一性和预览隔离。8 项通过。
- 手动检查临时目录的 `eliminate-all-achievement-icons.png` 和 `eliminate-game-badge-labels.png`。确认明暗层次、方块方向、星翼等级及斜板留白。已检查。

### TC-003 全量回归
- 在新工作树执行 `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test`，112 项测试全部通过。已检查成就列表的真实视图预览，测试数据使用隔离存档。
- `git diff --check` 通过。

## 代码变更

以下为相对基线的完整逐行差异，用 `git diff -U0 -- Sources Tests` 生成。

```diff
diff --git a/Sources/AchievementBadgeArtwork.swift b/Sources/AchievementBadgeArtwork.swift
index 8d98985..8b927e4 100644
--- a/Sources/AchievementBadgeArtwork.swift
+++ b/Sources/AchievementBadgeArtwork.swift
@@ -3,2 +3 @@ import Cocoa
-/// 成就专用的彩色游戏图案，使用透明背景，不绘制外框或底板。
-/// 所有几何以 48 点画布绘制，不依赖系统功能图标或玩家解锁状态。
+/// 成就图案以 96 单位的透明画布设计，目录对外仍提供 48 点矢量图。
@@ -18 +17,4 @@ enum AchievementBadgeArtwork {
-        Painter(base: accent(for: definition), muted: muted).draw(definition)
+        NSGraphicsContext.saveGraphicsState()
+        defer { NSGraphicsContext.restoreGraphicsState() }
+        NSGraphicsContext.current?.cgContext.scaleBy(x: 0.5, y: 0.5)
+        Painter(muted: muted).draw(definition)
@@ -21,2 +23,17 @@ enum AchievementBadgeArtwork {
-    private struct Painter {
-        let base: NSColor
+    /// 同一材质从受光棱、主色面到暗侧共用一组色阶。暗面偏冷，避免缩小后呈脏褐色。
+    fileprivate struct Enamel {
+        let light: Int
+        let face: Int
+        let shade: Int
+        static let gold = Enamel(light: 0xFFF9A4, face: 0xFFBC20, shade: 0xE45509)
+        static let ruby = Enamel(light: 0xFFA77A, face: 0xFF364B, shade: 0xA30851)
+        static let ice = Enamel(light: 0xD2FFFF, face: 0x40DEFF, shade: 0x1460EB)
+        static let mint = Enamel(light: 0xDCFF91, face: 0x22F8AD, shade: 0x008590)
+        static let violet = Enamel(light: 0xFFBCFF, face: 0xBD5BFF, shade: 0x5121DC)
+        static let steel = Enamel(light: 0xFFFFFF, face: 0xBFE9FF, shade: 0x5373AF)
+        static let night = Enamel(light: 0x5073AD, face: 0x233D72, shade: 0x101638)
+    }
+
+    fileprivate struct Painter {
+        typealias Point = (CGFloat, CGFloat)
+        typealias Enamel = AchievementBadgeArtwork.Enamel
@@ -24,10 +41,27 @@ enum AchievementBadgeArtwork {
-        private let gold = NSColor(calibratedRed: 1, green: 0.73, blue: 0.13, alpha: 1)
-        private let coral = NSColor(calibratedRed: 0.98, green: 0.33, blue: 0.28, alpha: 1)
-        private let blue = NSColor(calibratedRed: 0.12, green: 0.57, blue: 0.95, alpha: 1)
-        private let teal = NSColor(calibratedRed: 0.13, green: 0.76, blue: 0.60, alpha: 1)
-        private let ink = NSColor(calibratedRed: 0.20, green: 0.24, blue: 0.33, alpha: 1)
-
-        private func tone(_ color: NSColor) -> NSColor {
-            guard muted, let rgb = color.usingColorSpace(.deviceRGB) else { return color }
-            let level = 0.34 + (rgb.redComponent * 0.21 + rgb.greenComponent * 0.72 + rgb.blueComponent * 0.07) * 0.55
-            return NSColor(calibratedWhite: level, alpha: rgb.alphaComponent)
+        let ink = 0x0A102A
+        let white = 0xFFFFFF
+
+        func draw(_ definition: AchievementDefinition) {
+            if case .pieceCleared(let kind, let count) = definition.goal {
+                piece(kind, tier: count == 100 ? 1 : count == 1_000 ? 2 : 3)
+                return
+            }
+            switch definition.id {
+            case 1: joystick()
+            case 2: rhythm()
+            case 3: flag(checkered: false)
+            case 4: sparkTouch()
+            case 5, 6: resonance(count: definition.id - 1)
+            case 7, 8: chain(triple: definition.id == 8)
+            case 9: steps()
+            case 10: trophy()
+            case 11: flame()
+            case 12: crown()
+            case 13: flag(checkered: true)
+            case 14: bullseye()
+            case 15: rocket()
+            case 16: stopwatch()
+            case 17...19: stack(tier: definition.id - 16)
+            case 20: tickets()
+            default: break
+            }
@@ -36,2 +70,10 @@ enum AchievementBadgeArtwork {
-        private func mix(_ color: NSColor, _ other: NSColor, _ fraction: CGFloat) -> NSColor {
-            color.blended(withFraction: fraction, of: other) ?? color
+        // 灰度在各个渐变停靠点上转换，保留高光和暗部的对比，两个状态完全共用轮廓。
+        func color(_ hex: Int) -> NSColor {
+            let r = CGFloat(hex >> 16) / 255
+            let g = CGFloat((hex >> 8) & 255) / 255
+            let b = CGFloat(hex & 255) / 255
+            if muted {
+                let value = 0.10 + 0.78 * (0.26 * r + 0.61 * g + 0.13 * b)
+                return NSColor(srgbRed: value, green: value, blue: value, alpha: 1)
+            }
+            return NSColor(srgbRed: r, green: g, blue: b, alpha: 1)
@@ -40,5 +82,8 @@ enum AchievementBadgeArtwork {
-        private func fill(_ path: NSBezierPath, _ color: NSColor, shaded: Bool = true) {
-            let color = tone(color)
-            if shaded {
-                NSGradient(colors: [mix(color, .white, 0.30), color, mix(color, .black, 0.16)])?.draw(in: path, angle: -90)
-            } else { color.setFill(); path.fill() }
+        func path(_ points: [Point], closed: Bool = true) -> NSBezierPath {
+            let shape = NSBezierPath()
+            for (index, p) in points.enumerated() {
+                let point = NSPoint(x: p.0, y: p.1)
+                if index == 0 { shape.move(to: point) } else { shape.line(to: point) }
+            }
+            if closed { shape.close() }
+            return shape
@@ -47,2 +92,3 @@ enum AchievementBadgeArtwork {
-        private func stroke(_ path: NSBezierPath, _ color: NSColor, width: CGFloat = 1.5) {
-            tone(color).setStroke(); path.lineWidth = width; path.lineCapStyle = .round; path.lineJoinStyle = .round; path.stroke()
+        func polygon(_ hex: Int, _ points: Point...) {
+            color(hex).setFill()
+            path(points).fill()
@@ -51,2 +97,6 @@ enum AchievementBadgeArtwork {
-        private func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, _ color: NSColor, radius: CGFloat = 1.5) {
-            fill(NSBezierPath(roundedRect: NSRect(x: x, y: y, width: width, height: height), xRadius: radius, yRadius: radius), color)
+        func line(_ hex: Int, _ width: CGFloat, _ points: Point...) {
+            let shape = path(points, closed: false)
+            shape.lineWidth = width
+            shape.lineJoinStyle = .round
+            color(hex).setStroke()
+            shape.stroke()
@@ -55,2 +105,11 @@ enum AchievementBadgeArtwork {
-        private func circle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ color: NSColor) {
-            fill(NSBezierPath(ovalIn: NSRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)), color)
+        /// 深色分隔线只画在形状外侧，细小的高光和嵌件不会被描边吃掉。
+        func paint(_ shape: NSBezierPath, _ metal: Enamel, edge: CGFloat = 2, across: Bool = false) {
+            if edge > 0 {
+                shape.lineWidth = edge * 2
+                shape.lineJoinStyle = .round
+                color(ink).setStroke()
+                shape.stroke()
+            }
+            let stops = across ? [metal.shade, metal.light, metal.face, metal.shade, metal.light]
+                               : [metal.light, metal.face, metal.shade]
+            NSGradient(colors: stops.map(color))?.draw(in: shape, angle: across ? 8 : 72)
@@ -59,3 +118,2 @@ enum AchievementBadgeArtwork {
-        private func polygon(_ points: [NSPoint]) -> NSBezierPath {
-            let path = NSBezierPath(); path.move(to: points[0])
-            points.dropFirst().forEach { path.line(to: $0) }; path.close(); return path
+        func plate(_ metal: Enamel, _ points: Point..., edge: CGFloat = 2) {
+            paint(path(points), metal, edge: edge)
@@ -64,7 +122,3 @@ enum AchievementBadgeArtwork {
-        private func star(_ x: CGFloat, _ y: CGFloat, radius: CGFloat, color: NSColor) {
-            let points = (0..<10).map { index -> NSPoint in
-                let angle = CGFloat(index) * .pi / 5 - .pi / 2
-                let length = index.isMultiple(of: 2) ? radius : radius * 0.46
-                return NSPoint(x: x + cos(angle) * length, y: y + sin(angle) * length)
-            }
-            fill(polygon(points), color)
+        func disc(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ metal: Enamel, edge: CGFloat = 2) {
+            let bounds = NSRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
+            paint(NSBezierPath(ovalIn: bounds), metal, edge: edge)
@@ -73,2 +127 @@ enum AchievementBadgeArtwork {
-        func draw(_ definition: AchievementDefinition) {
-            // 去掉外围装饰后将主体略微放大，保留适当留白，避免标签中的图案显得过小。
+        func positioned(_ x: CGFloat, _ y: CGFloat, angle: CGFloat = 0, scale: CGFloat = 1, _ body: () -> Void) {
@@ -78,3 +131,3 @@ enum AchievementBadgeArtwork {
-            transform.translateX(by: 24, yBy: 24)
-            transform.scale(by: 1.12)
-            transform.translateX(by: -24, yBy: -24)
+            transform.translateX(by: x, yBy: y)
+            transform.rotate(byDegrees: angle)
+            transform.scale(by: scale)
@@ -81,0 +135,2 @@ enum AchievementBadgeArtwork {
+            body()
+        }
@@ -83,25 +138,3 @@ enum AchievementBadgeArtwork {
-            if case .pieceCleared(let kind, let count) = definition.goal {
-                piece(kind, count: count)
-            } else {
-                switch definition.id {
-                case 1: joystick()
-                case 2: rhythm()
-                case 3: flag(checkered: false)
-                case 4: fingertipSpark()
-                case 5: line(count: 4)
-                case 6: line(count: 5)
-                case 7: cascade(count: 2)
-                case 8: cascade(count: 3)
-                case 9: steppingTrail()
-                case 10: trophy()
-                case 11: flame()
-                case 12: crown()
-                case 13: flag(checkered: true)
-                case 14: speed()
-                case 15: rocket()
-                case 16: clock()
-                case 17: collection(level: 1)
-                case 18: collection(level: 2)
-                case 19: collection(level: 3)
-                default: challengePasses()
-                }
+        func glint(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ hex: Int = 0xFFFFFF) {
+            positioned(x, y, scale: size / 10) {
+                polygon(hex, (0, -10), (2, -2), (8, 0), (2, 2), (0, 10), (-2, 2), (-8, 0), (-2, -2))
@@ -111,5 +144,8 @@ enum AchievementBadgeArtwork {
-        private func joystick() {
-            rect(11, 29, 26, 7, blue, radius: 3)
-            rect(22.5, 18, 3, 12, ink)
-            circle(24, 16, 6, coral); circle(22.5, 14, 1.5, .white.withAlphaComponent(0.6))
-            rect(15, 30.5, 5, 2, gold); rect(28, 30.5, 5, 2, teal)
+        func star(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ metal: Enamel = .gold) {
+            positioned(x, y, scale: size / 20) {
+                plate(metal, (0, -20), (6, -7), (20, -5), (10, 5), (12, 19), (0, 12), (-12, 19), (-10, 5), (-20, -5), (-6, -7))
+                polygon(metal.light, (0, -20), (0, 1), (-12, 19), (-10, 5), (-20, -5), (-6, -7))
+                polygon(metal.face, (-20, -5), (0, 1), (-10, 5))
+                polygon(metal.shade, (0, 1), (20, -5), (10, 5), (12, 19))
+                line(white, 1.7, (-16, -5), (-5, -7), (-1, -16))
+            }
@@ -118,4 +154,10 @@ enum AchievementBadgeArtwork {
-        private func rhythm() {
-            for (x, y, color) in [(CGFloat(13), CGFloat(23), blue), (CGFloat(21), CGFloat(14), base), (CGFloat(29), CGFloat(19), coral)] {
-                rect(x, y, 6, 33 - y, color, radius: 2)
-                rect(x + 1, y + 1, 4, 1.5, .white.withAlphaComponent(0.65), radius: 0.5)
+        /// 斜切的方块用侧壁、上沿反光和斜向折射区分体积，尺寸由外轮廓控制。
+        func block(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ metal: Enamel) {
+            positioned(x, y, scale: size / 24) {
+                plate(metal, (4, 0), (20, 0), (24, 4), (24, 20), (20, 24), (4, 24), (0, 20), (0, 4), edge: 1.3)
+                // 压暗锁定态的切边，避免相邻的银灰方块在小尺寸下连成一片。
+                polygon(muted ? 0x30374C : metal.shade, (0, 19), (5, 16), (18, 16), (24, 4), (24, 20), (20, 24), (4, 24))
+                polygon(metal.light, (0, 4), (4, 0), (20, 0), (16, 4), (5, 5), (0, 18))
+                plate(metal, (5, 4), (19, 4), (19, 16), (16, 19), (4, 19), (4, 6), edge: 0)
+                polygon(white, (3, 5), (5, 2), (15, 2), (6, 4), (3, 10))
+                line(metal.face, 1.5, (7, 22), (19, 22), (22, 19))
@@ -123,2 +164,0 @@ enum AchievementBadgeArtwork {
-            star(35, 12, radius: 3.1, color: gold)
-            for x: CGFloat in [16, 24, 32] { circle(x, 36, 1.4, base) }
@@ -125,0 +166,2 @@ enum AchievementBadgeArtwork {
+    }
+}
@@ -127,10 +169,28 @@ enum AchievementBadgeArtwork {
-        private func flag(checkered: Bool) {
-            let pole = NSBezierPath(); pole.move(to: NSPoint(x: 15, y: 11)); pole.line(to: NSPoint(x: 15, y: 35)); stroke(pole, ink, width: 2)
-            let cloth = polygon([NSPoint(x: 16, y: 12), NSPoint(x: 35, y: 13), NSPoint(x: 32, y: 24), NSPoint(x: 16, y: 23)])
-            fill(cloth, checkered ? .white : teal)
-            if checkered {
-                NSGraphicsContext.saveGraphicsState(); cloth.addClip()
-                for row in 0..<3 { for column in 0..<5 where (row + column).isMultiple(of: 2) { rect(16 + CGFloat(column) * 4, 12 + CGFloat(row) * 4, 4, 4, ink, radius: 0) } }
-                NSGraphicsContext.restoreGraphicsState()
-            } else { star(25, 18, radius: 3, color: gold) }
-            rect(11, 34, 10, 3, gold)
+// MARK: - 入门与技巧
+
+private extension AchievementBadgeArtwork.Painter {
+    func joystick() {
+        // 街机台面与底座错开一层，球头向左压杆。
+        plate(.night, (8, 61), (88, 61), (88, 75), (80, 84), (16, 84), (8, 75))
+        plate(.ice, (19, 45), (77, 45), (88, 62), (81, 69), (15, 69), (8, 62))
+        polygon(0x2451C4, (9, 61), (87, 61), (80, 68), (16, 68))
+        line(white, 2, (13, 59), (21, 47), (70, 47))
+        plate(.night, (23, 57), (29, 49), (50, 49), (56, 57), (52, 61), (27, 61))
+        plate(.steel, (27, 32), (37, 29), (46, 53), (36, 56))
+        disc(28, 26, 18, .ruby)
+        polygon(0xFFB090, (14, 28), (15, 19), (23, 12), (34, 13), (23, 17))
+        polygon(0xC40944, (22, 40), (36, 35), (44, 23), (42, 34), (35, 41))
+        glint(21, 19, 7)
+        plate(.gold, (59, 50), (73, 50), (77, 56), (74, 59), (58, 59), (56, 56))
+        line(0x78FAFF, 3, (21, 76), (42, 76))
+        for x: CGFloat in [62, 70] { line(0xFCD653, 3, (x, 78), (x + 3, 73)) }
+        glint(67, 24, 12, 0xFFE254)
+    }
+
+    func rhythm() {
+        // 交错的频谱柱围绕白色脉冲展开。
+        let bars: [(CGFloat, CGFloat, Enamel)] = [(8, 36, .ice), (25, 20, .violet), (42, 8, .ruby), (59, 26, .violet), (76, 35, .ice)]
+        for (x, top, metal) in bars {
+            let bottom = 96 - top
+            plate(metal, (x, top + 6), (x + 12, top), (x + 12, bottom - 6), (x, bottom))
+            polygon(metal.light, (x, top + 6), (x + 12, top), (x + 3, top + 11), (x, bottom - 7))
@@ -137,0 +198,4 @@ enum AchievementBadgeArtwork {
+        line(ink, 10, (6, 53), (29, 53), (40, 36), (51, 65), (63, 46), (70, 53), (90, 53))
+        line(white, 5, (6, 53), (29, 53), (40, 36), (51, 65), (63, 46), (70, 53), (90, 53))
+        glint(72, 17, 9, 0xFFEB80)
+    }
@@ -139,20 +203,20 @@ enum AchievementBadgeArtwork {
-        private func fingertipSpark() {
-            // 指尖触碰方块，短促的金色火花强调“首次交换触发消除”。
-            rect(27, 12, 10, 10, blue, radius: 2)
-            rect(28.5, 13.5, 7, 1.3, .white.withAlphaComponent(0.65), radius: 0.5)
-            let hand = NSBezierPath()
-            hand.move(to: NSPoint(x: 18, y: 35)); hand.line(to: NSPoint(x: 12, y: 26))
-            hand.curve(to: NSPoint(x: 16, y: 23), controlPoint1: NSPoint(x: 9, y: 22), controlPoint2: NSPoint(x: 13, y: 20))
-            hand.line(to: NSPoint(x: 19, y: 26)); hand.line(to: NSPoint(x: 19, y: 16))
-            hand.curve(to: NSPoint(x: 24, y: 16), controlPoint1: NSPoint(x: 19, y: 12), controlPoint2: NSPoint(x: 24, y: 12))
-            hand.line(to: NSPoint(x: 24, y: 23))
-            hand.curve(to: NSPoint(x: 33, y: 25), controlPoint1: NSPoint(x: 27, y: 21), controlPoint2: NSPoint(x: 31, y: 21))
-            hand.line(to: NSPoint(x: 33, y: 31)); hand.line(to: NSPoint(x: 29, y: 36)); hand.close()
-            let peach = NSColor(calibratedRed: 1, green: 0.73, blue: 0.48, alpha: 1)
-            fill(hand, peach); stroke(hand, mix(peach, coral, 0.35), width: 0.65)
-            rect(17, 34, 14, 5.5, teal, radius: 1.5)
-            star(21.5, 9, radius: 4.8, color: gold)
-            let rays = NSBezierPath()
-            rays.move(to: NSPoint(x: 12, y: 13)); rays.line(to: NSPoint(x: 9, y: 11))
-            rays.move(to: NSPoint(x: 30, y: 7)); rays.line(to: NSPoint(x: 32, y: 5))
-            stroke(rays, coral, width: 1.7)
+    func flag(checkered: Bool) {
+        // 两段旗面用不同透视表现折叠，终点旗的格纹沿同一折线延伸。
+        plate(.gold, (12, 78), (36, 78), (45, 86), (7, 86))
+        plate(.steel, (18, 81), (13, 14), (20, 14), (26, 81))
+        disc(16, 13, 6, .gold)
+        let cloth = path([(21, 18), (51, 10), (58, 16), (88, 12), (78, 32), (87, 47), (55, 53), (48, 47), (24, 54)])
+        paint(cloth, checkered ? .steel : .mint)
+        NSGraphicsContext.saveGraphicsState()
+        cloth.addClip()
+        if checkered {
+            for row in 0..<3 {
+                for col in 0..<6 where (row + col).isMultiple(of: 2) {
+                    let x = CGFloat(col) * 11 + 21 + CGFloat(row)
+                    let y = 18 + CGFloat(row) * 12 - CGFloat(col) * 2.7 + (col >= 3 ? 7 : 0)
+                    polygon(0x14234B, (x, y), (x + 11, y - 2.7), (x + 12, y + 9.3), (x + 1, y + 12))
+                }
+            }
+        } else {
+            polygon(0x047D86, (53, 40), (86, 18), (78, 33), (90, 47), (55, 54))
+            star(38, 31, 13)
@@ -159,0 +224,6 @@ enum AchievementBadgeArtwork {
+        polygon(0x13537C, (51, 10), (58, 16), (55, 53), (48, 47))
+        line(white, 2, (22, 19), (50, 12), (58, 18), (83, 14))
+        NSGraphicsContext.restoreGraphicsState()
+        line(checkered ? 0xFFBD31 : 0x6BFFCB, 4, (43, 66), (70, 60))
+        line(0x6199EF, 3, (42, 74), (58, 70))
+    }
@@ -161,5 +231,29 @@ enum AchievementBadgeArtwork {
-        private func line(count: Int) {
-            let size: CGFloat = count == 4 ? 6.6 : 5.6
-            let start = 24 - CGFloat(count) * (size + 0.7) / 2
-            for index in 0..<count { rect(start + CGFloat(index) * (size + 0.7), 23, size, 9, [blue, teal, gold, coral, base][index]) }
-            star(24, 15, radius: count == 4 ? 4 : 6, color: gold)
+    func sparkTouch() {
+        // 触点的爆发形和手套的分节关节之间留出深色分界。
+        plate(.ruby, (8, 44), (19, 29), (9, 13), (30, 16), (40, 5), (47, 20), (69, 16), (57, 33), (67, 47), (44, 43), (27, 57), (25, 41))
+        glint(36, 29, 22, 0xFFDD4E)
+        glint(36, 29, 12)
+        plate(.steel, (48, 81), (21, 70), (18, 62), (23, 57), (39, 60), (29, 37), (31, 31), (38, 30), (55, 49), (59, 40), (67, 40), (80, 48), (85, 60), (80, 70), (63, 85))
+        polygon(0x6687BE, (20, 65), (44, 68), (52, 71), (76, 51), (84, 60), (59, 83), (47, 79))
+        line(white, 4, (33, 36), (37, 35), (53, 55))
+        line(0x38568F, 3, (54, 47), (60, 55))
+        line(0x38568F, 3, (63, 42), (69, 50))
+        plate(.ice, (54, 81), (79, 60), (89, 70), (65, 90))
+        line(white, 2, (59, 81), (79, 64))
+        glint(80, 23, 8, 0xFFDD51)
+    }
+
+    func resonance(count: Int) {
+        let metal: Enamel = count == 4 ? .ice : .violet
+        if count == 5 {
+            plate(.gold, (48, 9), (69, 9), (51, 39), (66, 39), (31, 87), (40, 55), (26, 55))
+            polygon(0xFFFC9F, (49, 11), (62, 11), (33, 49))
+        }
+        let pitch = 80 / CGFloat(count)
+        for i in 0..<count {
+            block(9 + CGFloat(i) * pitch, 49 - pitch / 2, pitch - 2, metal)
+        }
+        // 放射短线避开方块，横排仍能直接数出四格与五格。
+        for side: CGFloat in [-1, 1] {
+            line(metal.face, 4, (48 + side * 21, 32), (48 + side * 32, 22))
+            line(metal.light, 4, (48 + side * 21, 65), (48 + side * 32, 75))
@@ -166,0 +261,9 @@ enum AchievementBadgeArtwork {
+        if count == 4 {
+            star(48, 24, 14)
+            plate(.ice, (31, 65), (48, 72), (65, 65), (48, 83))
+        } else {
+            polygon(0xFFF4A2, (41, 58), (49, 58), (32, 84))
+            glint(65, 12, 9)
+            glint(34, 78, 8)
+        }
+    }
@@ -168,5 +271,25 @@ enum AchievementBadgeArtwork {
-        private func cascade(count: Int) {
-            // 只保留方块；按两行或三行的实际高度定位，使透明图案垂直居中。
-            let top = 24 - (CGFloat(count - 1) * 8 + 6) / 2
-            for row in 0..<count {
-                for column in 0..<3 { rect(11.75 + CGFloat(column) * 8 + CGFloat(row % 2) * 2, top + CGFloat(row) * 8, 6.5, 6, [blue, teal, gold][row]) }
+    func chain(triple: Bool) {
+        // 保留链环中间的空隙，再补画前一环穿过后一环的部分。
+        positioned(48, 48, angle: 43, scale: triple ? 0.81 : 1) {
+            let pitch: CGFloat = triple ? 31 : 34
+            let count = triple ? 3 : 2
+            let metals: [Enamel] = triple ? [.gold, .violet, .ice] : [.mint, .ice]
+            for i in 0..<count {
+                let y = CGFloat(i) * pitch - CGFloat(count - 1) * pitch / 2
+                positioned(i.isMultiple(of: 2) ? -5 : 5, y) {
+                    let ring = path([(-18, -15), (-8, -25), (8, -25), (18, -15), (18, 15), (8, 25), (-8, 25), (-18, 15)])
+                    ring.append(path([(-7, -11), (-3, -15), (3, -15), (7, -11), (7, 11), (3, 15), (-3, 15), (-7, 11)]))
+                    ring.windingRule = .evenOdd
+                    paint(ring, metals[i])
+                    line(white, 2.5, (-16, 4), (-16, -14), (-7, -23), (6, -23))
+                    if i > 0 {
+                        // 沿上一环靠内的一侧，跨过当前环的上沿后折回。
+                        let sign: CGFloat = i.isMultiple(of: 2) ? -1 : 1
+                        let x = sign * 2.5
+                        let y = 13 - pitch
+                        let end: Point = (-sign * 4, y + 6.5)
+                        line(ink, 15, (x, -pitch), (x, y), end)
+                        line(metals[i - 1].face, 11, (x, -pitch - 1), (x, y), end)
+                        line(metals[i - 1].light, 2, (x - 3, -pitch), (x - 3, y))
+                    }
+                }
@@ -174,0 +298,3 @@ enum AchievementBadgeArtwork {
+        glint(18, 21, 13, triple ? 0xFFCC58 : 0x9CFFED)
+        glint(78, 75, 9)
+    }
@@ -176,8 +302,8 @@ enum AchievementBadgeArtwork {
-        private func steppingTrail() {
-            // 只保留两枚脚印，并将它们组成的图案重新居中。
-            for (x, y, color) in [(CGFloat(17.75), CGFloat(26.75), blue), (CGFloat(30.75), CGFloat(17.75), teal)] {
-                NSGraphicsContext.saveGraphicsState()
-                let tilt = NSAffineTransform(); tilt.translateX(by: x, yBy: y); tilt.rotate(byDegrees: 22); tilt.concat()
-                fill(NSBezierPath(roundedRect: NSRect(x: -3.6, y: -7, width: 7.2, height: 11), xRadius: 3.6, yRadius: 3.6), color)
-                rect(-2.8, 6, 5.6, 4, color, radius: 1.5)
-                NSGraphicsContext.restoreGraphicsState()
+    func steps() {
+        let soles: [(CGFloat, CGFloat, Enamel)] = [(28, 59, .ice), (65, 34, .mint)]
+        for (x, y, metal) in soles {
+            positioned(x, y, angle: 22) {
+                plate(metal, (-14, -15), (-9, -24), (4, -27), (13, -20), (15, -6), (9, 6), (-10, 6))
+                polygon(metal.light, (-12, -14), (-8, -22), (4, -24), (9, -20), (-4, -18), (-10, -8))
+                line(ink, 3, (-12, -9), (0, -4), (14, -10))
+                plate(metal, (-10, 12), (9, 12), (10, 21), (5, 26), (-5, 26), (-10, 22))
@@ -185,0 +312,4 @@ enum AchievementBadgeArtwork {
+        glint(23, 18, 10, 0xFFDD54)
+        glint(72, 76, 7)
+    }
+}
@@ -187,7 +317 @@ enum AchievementBadgeArtwork {
-        private func trophy() {
-            let cup = NSBezierPath(); cup.move(to: NSPoint(x: 16, y: 12)); cup.line(to: NSPoint(x: 32, y: 12)); cup.line(to: NSPoint(x: 30, y: 24))
-            cup.curve(to: NSPoint(x: 18, y: 24), controlPoint1: NSPoint(x: 27, y: 30), controlPoint2: NSPoint(x: 21, y: 30)); cup.close()
-            let handles = NSBezierPath(); handles.appendOval(in: NSRect(x: 11, y: 13, width: 9, height: 11)); handles.appendOval(in: NSRect(x: 28, y: 13, width: 9, height: 11)); stroke(handles, gold, width: 2.3)
-            fill(cup, gold); rect(22, 26, 4, 7, gold); rect(16, 33, 16, 3, base)
-            star(24, 20, radius: 3.8, color: .white)
-        }
+// MARK: - 挑战模式
@@ -195,7 +319,7 @@ enum AchievementBadgeArtwork {
-        private func flame() {
-            let fire = NSBezierPath(); fire.move(to: NSPoint(x: 24, y: 8))
-            fire.curve(to: NSPoint(x: 31, y: 19), controlPoint1: NSPoint(x: 25, y: 15), controlPoint2: NSPoint(x: 30, y: 12))
-            fire.curve(to: NSPoint(x: 24, y: 36), controlPoint1: NSPoint(x: 43, y: 32), controlPoint2: NSPoint(x: 31, y: 37))
-            fire.curve(to: NSPoint(x: 16, y: 18), controlPoint1: NSPoint(x: 10, y: 38), controlPoint2: NSPoint(x: 10, y: 27))
-            fire.curve(to: NSPoint(x: 24, y: 8), controlPoint1: NSPoint(x: 15, y: 24), controlPoint2: NSPoint(x: 24, y: 18)); fire.close(); fill(fire, coral)
-            fill(polygon([NSPoint(x: 23, y: 20), NSPoint(x: 30, y: 30), NSPoint(x: 24, y: 35), NSPoint(x: 18, y: 30)]), gold)
+private extension AchievementBadgeArtwork.Painter {
+    func trophy() {
+        for side: CGFloat in [-1, 1] {
+            let x = 48 + 25 * side
+            line(ink, 12, (x, 23), (48 + 36 * side, 23), (48 + 34 * side, 38), (48 + 24 * side, 49), (48 + 14 * side, 49))
+            line(0xFFBD22, 7, (x, 23), (48 + 36 * side, 23), (48 + 34 * side, 38), (48 + 24 * side, 49), (48 + 14 * side, 49))
+            line(0xFFFFAC, 2, (x, 21), (48 + 37 * side, 21), (48 + 35 * side, 34))
@@ -202,0 +327,10 @@ enum AchievementBadgeArtwork {
+        paint(path([(42, 53), (54, 53), (55, 67), (66, 74), (30, 74), (41, 67)]), .gold, across: true)
+        paint(path([(21, 16), (75, 16), (69, 44), (58, 57), (48, 61), (38, 57), (27, 44)]), .gold, across: true)
+        polygon(0xFFF684, (25, 19), (33, 20), (38, 50), (30, 42))
+        plate(.gold, (19, 11), (77, 11), (75, 20), (21, 20))
+        line(white, 2, (23, 13), (53, 13))
+        plate(.night, (30, 72), (66, 72), (73, 84), (23, 84))
+        polygon(0xFFCF51, (35, 75), (61, 75), (63, 81), (33, 81))
+        star(48, 37, 14, .ruby)
+        glint(28, 17, 12)
+    }
@@ -204,5 +338,10 @@ enum AchievementBadgeArtwork {
-        private func crown() {
-            fill(polygon([NSPoint(x: 11, y: 17), NSPoint(x: 19, y: 23), NSPoint(x: 24, y: 11), NSPoint(x: 29, y: 23), NSPoint(x: 37, y: 17), NSPoint(x: 33, y: 33), NSPoint(x: 15, y: 33)]), gold)
-            rect(15, 32, 18, 4, base); circle(24, 27, 2.5, coral)
-            for x: CGFloat in [11, 24, 37] { circle(x, x == 24 ? 11 : 17, 1.8, gold) }
-        }
+    func flame() {
+        // 外焰向右卷，内焰逆向回折。三层明度在锁定状态也能分辨。
+        plate(.ruby, (47, 89), (26, 82), (12, 64), (11, 43), (22, 52), (24, 33), (43, 6), (46, 23), (59, 33), (66, 18), (81, 43), (84, 62), (70, 81))
+        polygon(0xFF8950, (12, 45), (22, 54), (26, 34), (42, 9), (34, 40), (23, 66))
+        polygon(0xD10C47, (48, 88), (71, 59), (76, 38), (83, 62), (69, 80))
+        plate(.gold, (46, 87), (30, 76), (24, 61), (35, 65), (41, 38), (52, 50), (60, 59), (66, 45), (72, 64), (62, 80), edge: 0)
+        polygon(0xFFFFBC, (47, 87), (36, 74), (47, 59), (48, 70), (58, 66), (56, 79))
+        glint(17, 22, 8, 0xFFBD36)
+        polygon(0xFF774D, (76, 13), (80, 5), (84, 15), (81, 21))
+    }
@@ -210,6 +349,16 @@ enum AchievementBadgeArtwork {
-        private func speed() {
-            for index in 0..<2 {
-                let x = CGFloat(index) * 11
-                fill(polygon([NSPoint(x: 15 + x, y: 13), NSPoint(x: 24 + x, y: 24), NSPoint(x: 15 + x, y: 35), NSPoint(x: 10 + x, y: 35), NSPoint(x: 19 + x, y: 24), NSPoint(x: 10 + x, y: 13)]), index == 0 ? teal : blue)
-            }
-        }
+    func crown() {
+        plate(.gold, (8, 26), (31, 43), (48, 10), (65, 43), (88, 26), (76, 69), (20, 69))
+        polygon(0xFFFBA5, (9, 28), (31, 44), (48, 12), (41, 51), (24, 59))
+        polygon(0xEC6511, (48, 12), (65, 44), (87, 28), (68, 57), (53, 53))
+        polygon(0xFFDD48, (22, 65), (29, 55), (67, 55), (74, 65))
+        line(white, 2.5, (16, 37), (31, 48), (46, 19))
+        plate(.gold, (19, 67), (77, 67), (80, 78), (16, 78))
+        line(0xFFFAB2, 3, (20, 70), (73, 70))
+        for x: CGFloat in [12, 48, 84] { disc(x, x == 48 ? 12 : 26, 6, .gold) }
+        plate(.ruby, (48, 34), (60, 51), (48, 66), (36, 51))
+        polygon(0xFFBFCC, (48, 36), (48, 51), (38, 51))
+        polygon(0xB10853, (48, 51), (59, 51), (48, 64))
+        for x: CGFloat in [28, 68] { disc(x, 57, 4, .ice, edge: 1) }
+        glint(43, 46, 7)
+        glint(72, 76, 9)
+    }
@@ -217,7 +366,29 @@ enum AchievementBadgeArtwork {
-        private func rocket() {
-            NSGraphicsContext.saveGraphicsState()
-            let tilt = NSAffineTransform(); tilt.translateX(by: 24, yBy: 23); tilt.rotate(byDegrees: 25); tilt.translateX(by: -24, yBy: -23); tilt.concat()
-            fill(polygon([NSPoint(x: 20, y: 31), NSPoint(x: 24, y: 40), NSPoint(x: 28, y: 31)]), gold)
-            fill(polygon([NSPoint(x: 18, y: 24), NSPoint(x: 13, y: 34), NSPoint(x: 21, y: 31), NSPoint(x: 27, y: 31), NSPoint(x: 35, y: 34), NSPoint(x: 30, y: 24)]), coral)
-            fill(NSBezierPath(ovalIn: NSRect(x: 18, y: 8, width: 12, height: 25)), .white); circle(24, 20, 4, blue)
-            NSGraphicsContext.restoreGraphicsState()
+    func bullseye() {
+        disc(42, 54, 35, .steel)
+        disc(42, 54, 30, .mint)
+        disc(42, 54, 23, .night)
+        disc(42, 54, 16, .mint, edge: 0)
+        disc(42, 54, 9, .night, edge: 0)
+        // 箭杆延伸到圆心，尾翼与表盘之间留出暗边。
+        plate(.gold, (42, 54), (51, 34), (54, 41), (68, 24), (72, 28), (56, 44), (63, 46))
+        plate(.ruby, (61, 31), (63, 17), (76, 6), (76, 19), (89, 20), (77, 33), (65, 35))
+        line(0xFFF3B2, 3, (46, 50), (79, 17))
+        glint(18, 34, 9)
+    }
+
+    func rocket() {
+        positioned(48, 48, angle: 41, scale: 0.90) {
+            plate(.ruby, (-12, -2), (-28, 14), (-30, 35), (-8, 24), (8, 24), (30, 35), (28, 14), (12, -2))
+            polygon(0xFFAB57, (-25, 14), (-17, 7), (-21, 22), (-28, 30))
+            plate(.gold, (-11, 25), (0, 54), (11, 25))
+            polygon(0xFFFFCA, (-5, 28), (0, 42), (5, 28))
+            paint(path([(0, -52), (12, -36), (18, -17), (17, 6), (11, 22), (-11, 22), (-17, 6), (-18, -17), (-12, -36)]), .steel)
+            polygon(0x5676BB, (12, -33), (18, -17), (16, 7), (11, 22), (0, 22), (10, 0))
+            polygon(white, (-16, -16), (-10, -30), (-5, -26), (-10, 11))
+            plate(.ruby, (0, -52), (12, -36), (15, -25), (-15, -25), (-12, -36))
+            polygon(0xFFA071, (0, -48), (-5, -30), (-11, -29))
+            disc(0, -6, 11, .night)
+            disc(0, -6, 7, .ice, edge: 0)
+            line(white, 2, (-5, -6), (-2, -11), (3, -11))
+            plate(.night, (-12, 18), (12, 18), (14, 26), (-14, 26))
+            line(0x7FFBFF, 3, (-8, 22), (8, 22))
@@ -224,0 +396,3 @@ enum AchievementBadgeArtwork {
+        glint(19, 24, 11, 0xFFDA48)
+        glint(73, 77, 8)
+    }
@@ -226,4 +400,11 @@ enum AchievementBadgeArtwork {
-        private func clock() {
-            rect(21, 8, 6, 4, base); circle(24, 24, 12, gold); circle(24, 24, 9.4, .white)
-            let hand = NSBezierPath(); hand.move(to: NSPoint(x: 24, y: 17)); hand.line(to: NSPoint(x: 24, y: 24)); hand.line(to: NSPoint(x: 29, y: 27)); stroke(hand, base, width: 2)
-            circle(24, 24, 1.7, coral)
+    func stopwatch() {
+        plate(.steel, (41, 11), (55, 11), (55, 25), (41, 25))
+        plate(.gold, (35, 6), (61, 6), (61, 15), (35, 15))
+        plate(.ruby, (67, 24), (75, 16), (85, 27), (78, 34))
+        disc(48, 54, 35, .ice)
+        disc(48, 54, 28, .night)
+        for index in 0..<12 {
+            positioned(48, 54, angle: CGFloat(index) * 30) {
+                let major = index.isMultiple(of: 3)
+                line(major ? white : 0x79C3FC, major ? 4 : 2, (0, -25), (0, major ? -18 : -21))
+            }
@@ -230,0 +412,6 @@ enum AchievementBadgeArtwork {
+        polygon(0xFFB226, (44, 54), (66, 34), (52, 58))
+        line(white, 4, (48, 54), (36, 47))
+        disc(48, 54, 5, .gold)
+        glint(21, 35, 10)
+    }
+}
@@ -232,17 +419,13 @@ enum AchievementBadgeArtwork {
-        private func collection(level: Int) {
-            let colors = [blue, teal, coral]
-            // 三档分别保留两、三、四层，随层数缩小单格，使整体尺寸和视觉面积接近。
-            let cell: CGFloat = [12, 8.5, 6.3][level - 1]
-            let gap: CGFloat = [1, 0.8, 0.7][level - 1]
-            let rows = level + 1
-            let extent = CGFloat(rows) * cell + CGFloat(rows - 1) * gap
-            let top = 24 - extent / 2
-            // 仅保留方块，横纵都以主体的实际边界居中。
-            let centerX: CGFloat = 24
-            for row in 0..<rows {
-                let count = row + 1
-                let width = CGFloat(count) * cell + CGFloat(count - 1) * gap
-                for column in 0..<count {
-                    rect(centerX - width / 2 + CGFloat(column) * (cell + gap), top + CGFloat(row) * (cell + gap),
-                         cell, cell, colors[row % 3])
-                }
+// MARK: - 累计成就
+
+private extension AchievementBadgeArtwork.Painter {
+    func stack(tier: Int) {
+        // 从三块到十块，塔尖保留单独的亮点，层数随累计量增长。
+        let rows = tier + 1
+        let pitch = 78 / CGFloat(rows)
+        let colors: [Enamel] = [.gold, .mint, .ice, .violet]
+        for row in 0..<rows {
+            let y = 10 + CGFloat(row) * pitch
+            let left = 48 - CGFloat(row + 1) * pitch / 2
+            for column in 0...row {
+                block(left + CGFloat(column) * pitch + 1, y, pitch - 2, colors[row])
@@ -250,0 +434,4 @@ enum AchievementBadgeArtwork {
+        glint(48 - pitch / 2 + 5, 13, 9)
+        if tier >= 2 { glint(76, 24, 10, 0xFFEB81) }
+        if tier == 3 { glint(16, 34, 8, 0x96F9FF) }
+    }
@@ -252,15 +439,5 @@ enum AchievementBadgeArtwork {
-        private func challengePasses() {
-            // 叠放的街机挑战票券表现多次参赛，不再把累计次数直接画成图标。
-            for (index, color) in [blue, teal, gold].enumerated() {
-                NSGraphicsContext.saveGraphicsState()
-                let tilt = NSAffineTransform(); tilt.translateX(by: 24, yBy: 24)
-                tilt.rotate(byDegrees: CGFloat(index - 1) * 13); tilt.translateX(by: -24, yBy: -24); tilt.concat()
-                let y = 11 + CGFloat(index) * 6
-                let ticket = NSBezierPath()
-                ticket.move(to: NSPoint(x: 12, y: y)); ticket.line(to: NSPoint(x: 36, y: y))
-                ticket.line(to: NSPoint(x: 36, y: y + 4))
-                ticket.curve(to: NSPoint(x: 36, y: y + 10), controlPoint1: NSPoint(x: 31, y: y + 4), controlPoint2: NSPoint(x: 31, y: y + 10))
-                ticket.line(to: NSPoint(x: 36, y: y + 14)); ticket.line(to: NSPoint(x: 12, y: y + 14))
-                ticket.line(to: NSPoint(x: 12, y: y + 10))
-                ticket.curve(to: NSPoint(x: 12, y: y + 4), controlPoint1: NSPoint(x: 17, y: y + 10), controlPoint2: NSPoint(x: 17, y: y + 4))
-                ticket.close(); fill(ticket, color)
+    func tickets() {
+        for (index, metal) in [Enamel.violet, .ice, .gold].enumerated() {
+            positioned(47, 35 + CGFloat(index) * 13, angle: CGFloat(index) * 15 - 20) {
+                plate(metal, (-35, -20), (35, -20), (35, -7), (29, 0), (35, 7), (35, 20), (-35, 20), (-35, 7), (-29, 0), (-35, -7))
+                line(metal.light, 2.5, (-31, -15), (31, -15))
@@ -268,2 +445,3 @@ enum AchievementBadgeArtwork {
-                    star(23, y + 7, radius: 4, color: coral)
-                    for dot in 0..<4 { circle(30, y + 2 + CGFloat(dot) * 3.3, 0.65, .white) }
+                    star(-8, 0, 15, .ruby)
+                    for y: CGFloat in [-18, -7, 4, 15] { line(0xA7411B, 3, (16, y), (16, y + 5)) }
+                    line(0xFFFAAC, 4, (24, -11), (24, 11))
@@ -271 +448,0 @@ enum AchievementBadgeArtwork {
-                NSGraphicsContext.restoreGraphicsState()
@@ -273,0 +451 @@ enum AchievementBadgeArtwork {
+    }
@@ -275,4 +453,29 @@ enum AchievementBadgeArtwork {
-        private func piece(_ kind: PieceKind, count: Int) {
-            for block in kind.blocks { rect(13 + CGFloat(block.x) * 7.5, 12 + CGFloat(1 - block.y) * 7.5, 7, 7, kind.color) }
-            let tier = count == 100 ? 1 : count == 1_000 ? 2 : 3
-            for index in 0..<tier { star(24 - CGFloat(tier - 1) * 4.4 + CGFloat(index) * 8.8, 35, radius: 3.1, color: gold) }
+    func piece(_ kind: PieceKind, tier: Int) {
+        let metal: Enamel
+        switch kind {
+        case .orangeRicky: metal = .gold
+        case .blueRicky: metal = .ice
+        case .clevelandZ: metal = .mint
+        case .rhodeIslandZ: metal = .ruby
+        }
+        // 直接读取棋盘坐标，以免镜像的方块与实际累计类型错配。
+        for cell in kind.blocks {
+            block(10 + CGFloat(cell.x) * 26, 9 + CGFloat(1 - cell.y) * 26, 24, metal)
+        }
+        // 等级由星数和翼展共同表达。金属翼在方块下方展开，不改动原有剪影。
+        for side: CGFloat in [-1, 1] {
+            func wing(_ x: CGFloat, _ y: CGFloat) -> Point { (48 + side * x, y) }
+            if tier == 1 {
+                plate(.steel, wing(12, 71), wing(28, 67), wing(21, 76), wing(12, 78))
+            } else if tier == 2 {
+                plate(.ice, wing(19, 71), wing(38, 63), wing(30, 76), wing(20, 80))
+                polygon(0x7EEAFF, wing(19, 81), wing(28, 78), wing(22, 85))
+            } else {
+                plate(.gold, wing(26, 70), wing(43, 60), wing(37, 74), wing(28, 78))
+                polygon(0xFFB320, wing(25, 81), wing(37, 76), wing(29, 86))
+            }
+        }
+        for index in 0..<tier {
+            let offset = (CGFloat(index) - CGFloat(tier - 1) / 2) * 20
+            let outer = abs(offset) > 10
+            star(48 + offset, outer ? 72 : 76, outer ? 9 : 12)
diff --git a/Sources/HomeDashboardView.swift b/Sources/HomeDashboardView.swift
index 384a1a4..a5ecaa1 100644
--- a/Sources/HomeDashboardView.swift
+++ b/Sources/HomeDashboardView.swift
@@ -366 +366 @@ final class HomeAchievementButton: HomeButton {
-        let scale = plate.height * 0.55 / max(ink.width, ink.height)
+        let scale = plate.height * 0.66 / max(ink.width, ink.height)
diff --git a/Tests/AchievementIconContactSheet.swift b/Tests/AchievementIconContactSheet.swift
index b9dab77..4e88fa9 100644
--- a/Tests/AchievementIconContactSheet.swift
+++ b/Tests/AchievementIconContactSheet.swift
@@ -4 +4 @@ import Cocoa
-/// 仅测试使用的静态图标总览，正式应用没有预览入口或预览页面。
+/// 仅测试使用。左侧放大检查切面，右侧按成就列表的真实尺寸检查锁定态。
@@ -8,2 +8,2 @@ final class AchievementIconContactSheet: NSView {
-    static let cell: CGFloat = 126
-    static let height: CGFloat = 8 * cell + 40
+    static let cell: CGFloat = 118
+    static let height: CGFloat = 8 * cell + 68
@@ -12,3 +12,8 @@ final class AchievementIconContactSheet: NSView {
-        HomeStyle.background.setFill(); bounds.fill()
-        HomeStyle.text("成就徽章 · 测试总览", in: NSRect(x: 16, y: 8, width: bounds.width - 32, height: 28), size: 18, weight: .bold)
-        let width = bounds.width / 4
+        typealias Style = HomeDashboardStyle
+        Style.navy.setFill()
+        bounds.fill()
+        Style.mark(in: NSRect(x: 27, y: 21, width: 10, height: 21))
+        Style.text("成就图鉴", in: NSRect(x: 46, y: 15, width: 200, height: 32), size: 21, weight: .bold)
+        Style.text("解锁  /  锁定", in: NSRect(x: bounds.maxX - 189, y: 22, width: 160, height: 20),
+                   size: 12, weight: .medium, color: Style.muted, alignment: .right)
+        let width = (bounds.width - 40) / 4
@@ -16,7 +21,13 @@ final class AchievementIconContactSheet: NSView {
-            let rect = NSRect(x: CGFloat(index % 4) * width, y: 40 + CGFloat(index / 4) * Self.cell, width: width, height: Self.cell)
-            AchievementIconCatalog.image(for: definition).draw(in: NSRect(x: rect.midX - 30, y: rect.minY + 8, width: 60, height: 60),
-                                                               from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
-            HomeStyle.text(AchievementText.string(definition.titleKey), in: NSRect(x: rect.minX + 4, y: rect.minY + 78, width: width - 8, height: 22),
-                           size: 13, weight: .semibold, alignment: .center)
-            HomeStyle.text(String(format: "%02d", definition.id), in: NSRect(x: rect.minX, y: rect.minY + 103, width: width, height: 18),
-                           size: 10, color: HomeStyle.secondary, alignment: .center)
+            let rect = NSRect(x: 20 + CGFloat(index % 4) * width, y: 56 + CGFloat(index / 4) * Self.cell,
+                              width: width, height: Self.cell)
+            Style.panel.setFill()
+            NSRect(x: rect.minX + 6, y: rect.minY, width: width - 12, height: 1).fill()
+            for muted in [false, true] {
+                let size: CGFloat = muted ? 30 : 76
+                let x = rect.midX + (muted ? 43 : -18)
+                let target = NSRect(x: x - size / 2, y: rect.minY + 45 - size / 2, width: size, height: size)
+                AchievementIconCatalog.image(for: definition, muted: muted).draw(
+                    in: target, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
+            }
+            let caption = NSRect(x: rect.minX + 3, y: rect.minY + 84, width: width - 6, height: 22)
+            Style.text(AchievementText.string(definition.titleKey), in: caption, size: 13, weight: .semibold, alignment: .center)
diff --git a/Tests/GameIconPresentationTests.swift b/Tests/GameIconPresentationTests.swift
index 5ac5dce..bf5233e 100644
--- a/Tests/GameIconPresentationTests.swift
+++ b/Tests/GameIconPresentationTests.swift
@@ -70,0 +71,48 @@ final class GameIconPresentationTests: AchievementTestCase {
+    func testSmallBadgesKeepSilhouettesContrastAndDistinctLockedTiers() throws {
+        _ = NSApplication.shared
+        var lockedImages = Set<Data>()
+        for definition in AchievementDefinition.all {
+            let label = "成就 \(definition.id)"
+            func render(muted: Bool) throws -> NSBitmapImageRep {
+                let icon = AchievementIconCatalog.image(for: definition, muted: muted)
+                let small = NSImage(size: NSSize(width: 24, height: 24), flipped: true) { bounds in
+                    icon.draw(in: bounds, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
+                    return true
+                }
+                return try bitmap(small)
+            }
+            let locked = try render(muted: true)
+            let unlocked = try render(muted: false)
+            let ink = inkBounds(locked)
+            XCTAssertEqual(ink, inkBounds(unlocked), label)
+            XCTAssertGreaterThanOrEqual(ink.width, CGFloat(locked.pixelsWide) * 0.65, label)
+            XCTAssertGreaterThanOrEqual(ink.height, CGFloat(locked.pixelsHigh) * 0.65, label)
+            XCTAssertGreaterThan(ink.minX, 0, label)
+            XCTAssertGreaterThan(ink.minY, 0, label)
+            XCTAssertLessThan(ink.maxX, CGFloat(locked.pixelsWide), label)
+            XCTAssertLessThan(ink.maxY, CGFloat(locked.pixelsHigh), label)
+
+            // 仅比较不透明主体，排除边缘抗锯齿产生的颜色舍入误差。
+            var grayRange: CGFloat = 0
+            var highlights = 0, shadows = 0, saturated = 0
+            for y in 0..<locked.pixelsHigh {
+                for x in 0..<locked.pixelsWide {
+                    guard let gray = locked.colorAt(x: x, y: y)?.usingColorSpace(.sRGB),
+                          gray.alphaComponent > 0.9,
+                          let rgb = unlocked.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { continue }
+                    grayRange = max(grayRange, abs(gray.redComponent - gray.greenComponent), abs(gray.blueComponent - gray.greenComponent))
+                    if gray.greenComponent > 0.63 { highlights += 1 }
+                    if gray.greenComponent < 0.40 { shadows += 1 }
+                    let channels = [rgb.redComponent, rgb.greenComponent, rgb.blueComponent]
+                    if (channels.max() ?? 0) - (channels.min() ?? 0) > 0.35 { saturated += 1 }
+                }
+            }
+            XCTAssertLessThan(grayRange, 0.025, label)
+            XCTAssertGreaterThan(highlights, 5, label)
+            XCTAssertGreaterThan(shadows, 5, label)
+            XCTAssertGreaterThan(saturated, 10, label)
+            lockedImages.insert(try XCTUnwrap(locked.representation(using: .png, properties: [:])))
+        }
+        XCTAssertEqual(lockedImages.count, AchievementDefinition.all.count, "锁定后仍应能区分各枚成就")
+    }
+
```
