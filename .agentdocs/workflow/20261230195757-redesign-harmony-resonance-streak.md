# 四格齐鸣、五格共振与连消登顶

## 背景与目标
- 会话-16 起，基于 `experiment/icon-exploration` 的 `4cc57f5`，重画第 5、6、9 项技巧成就，消除「步步有解」与限步模式之间的歧义。

## 约束与原则
- 只调整三项图案和第 9 项的五种语言标题。保留编号、解锁条件、说明文本、存档和首页布局。
- 三项共用已有的原生矢量绘制、色阶和灰度处理，不引入位图或额外依赖。

## 阶段与进展
- [x] 「四格齐鸣」用冰蓝切面的 4 和金色碎片，保留中央镂空。
- [x] 「五格共振」用紫晶 5 和前后交叠的金环，调整环的厚度以保留笔画。
- [x] 第 9 项改为「连消登顶」，五级台阶逐级升向金星，代表连续五次交换都产生消除。同步英语、日语、韩语和俄语标题。

## 关键风险与测试用例
### TC-001 图案辨识与边缘
- 高优先级。运行 `swift test --filter GameIconPresentationTests`，检查 24 点画布边界、灰度对比、解锁着色和首页不同宽度下的居中位置。在临时预览中并排检查放大图、30 点彩色图与灰度图。已通过。

### TC-002 多语言与原有成就进度
- 高优先级。核对五个语言表中仅 `achievement.9.title` 变化，标题不含限步模式用语。检查连续消除可跨长间隔、无消除交换会中断连续记录的既有测试。新工作树中执行 `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer swift test`，112 项全部通过。

## 代码变更

```diff
diff --git a/Sources/AchievementBadgeArtwork.swift b/Sources/AchievementBadgeArtwork.swift
index 8b927e4..00a530c 100644
--- a/Sources/AchievementBadgeArtwork.swift
+++ b/Sources/AchievementBadgeArtwork.swift
@@ -54 +54,2 @@ enum AchievementBadgeArtwork {
-            case 5, 6: resonance(count: definition.id - 1)
+            case 5: fourInHarmony()
+            case 6: fiveInResonance()
@@ -56 +57 @@ enum AchievementBadgeArtwork {
-            case 9: steps()
+            case 9: clearStreak()
@@ -246,22 +247,37 @@ private extension AchievementBadgeArtwork.Painter {
-    func resonance(count: Int) {
-        let metal: Enamel = count == 4 ? .ice : .violet
-        if count == 5 {
-            plate(.gold, (48, 9), (69, 9), (51, 39), (66, 39), (31, 87), (40, 55), (26, 55))
-            polygon(0xFFFC9F, (49, 11), (62, 11), (33, 49))
-        }
-        let pitch = 80 / CGFloat(count)
-        for i in 0..<count {
-            block(9 + CGFloat(i) * pitch, 49 - pitch / 2, pitch - 2, metal)
-        }
-        // 放射短线避开方块，横排仍能直接数出四格与五格。
-        for side: CGFloat in [-1, 1] {
-            line(metal.face, 4, (48 + side * 21, 32), (48 + side * 32, 22))
-            line(metal.light, 4, (48 + side * 21, 65), (48 + side * 32, 75))
-        }
-        if count == 4 {
-            star(48, 24, 14)
-            plate(.ice, (31, 65), (48, 72), (65, 65), (48, 83))
-        } else {
-            polygon(0xFFF4A2, (41, 58), (49, 58), (32, 84))
-            glint(65, 12, 9)
-            glint(34, 78, 8)
+    func fourInHarmony() {
+        // 斜向切开的冰晶组成数字 4，中央的三角形镂空在灰度小图中也要保持通透。
+        let four = path([(49, 10), (73, 10), (64, 50), (80, 50), (76, 65),
+                         (61, 65), (57, 83), (37, 83), (41, 65), (9, 65), (12, 50)])
+        four.append(path([(30, 50), (45, 50), (50, 27)]))
+        four.windingRule = .evenOdd
+        paint(four, .ice, edge: 2.5)
+        polygon(0x2173EC, (73, 10), (64, 50), (57, 56), (65, 17))
+        polygon(0x1648B8, (80, 50), (76, 65), (61, 65), (57, 83),
+                (37, 83), (45, 76), (49, 59), (72, 59))
+        polygon(0x2374E9, (9, 65), (16, 58), (49, 59), (41, 65))
+        polygon(0xB9FFFF, (12, 50), (49, 10), (73, 10), (64, 17), (51, 17), (16, 56))
+        line(white, 2.5, (17, 48), (50, 13), (65, 13))
+        line(white, 2, (33, 52), (47, 52), (52, 28))
+        // 两侧错开的声波与斜笔同向，留出数字横笔的端点。
+        plate(.gold, (10, 37), (14, 21), (33, 14), edge: 1)
+        plate(.gold, (66, 81), (72, 70), (87, 68), edge: 1)
+        glint(69, 15, 10)
+    }
+
+    func fiveInResonance() {
+        // 金环分前后两段绘制，前弧从数字开口掠过，保留 5 的横笔和下半部轮廓。
+        func orbit(front: Bool) {
+            positioned(48, 46, angle: -27) {
+                let rim = NSBezierPath(ovalIn: NSRect(x: -45, y: -16, width: 90, height: 32))
+                rim.appendOval(in: NSRect(x: -41, y: -12, width: 82, height: 21))
+                rim.windingRule = .evenOdd
+                if front {
+                    NSBezierPath(rect: NSRect(x: -48, y: 0, width: 96, height: 20)).addClip()
+                } else {
+                    // 仅保留背弧的两端，数字的内侧留空。
+                    let ends = NSBezierPath(rect: NSRect(x: -48, y: -20, width: 22, height: 22))
+                    ends.append(NSBezierPath(rect: NSRect(x: 26, y: -20, width: 22, height: 22)))
+                    ends.addClip()
+                }
+                paint(rim, .gold, edge: 1)
+            }
@@ -268,0 +285,17 @@ private extension AchievementBadgeArtwork.Painter {
+        orbit(front: false)
+
+        let five = path([(29, 10), (79, 10), (74, 26), (42, 26), (39, 37),
+                         (62, 37), (75, 50), (70, 70), (55, 84), (22, 84),
+                         (12, 73), (24, 60), (32, 68), (49, 68), (55, 62),
+                         (57, 54), (52, 51), (17, 51)])
+        paint(five, .violet, edge: 2.5)
+        polygon(0xFFDCFF, (29, 10), (79, 10), (71, 16), (34, 16), (23, 44), (17, 51))
+        polygon(0x6330DA, (79, 10), (74, 26), (42, 26), (39, 37), (32, 43), (37, 20), (70, 20))
+        polygon(0xF48FFF, (17, 51), (32, 43), (39, 37), (62, 37), (59, 43), (33, 46))
+        polygon(0x5721C4, (75, 50), (70, 70), (55, 84), (22, 84), (27, 77), (53, 77), (65, 66))
+        line(white, 2.5, (31, 69), (50, 69), (57, 62))
+        line(white, 2, (30, 21), (32, 13), (62, 13))
+
+        orbit(front: true)
+        glint(74, 46, 12, 0xFFF8A3)
+        glint(74, 46, 7)
@@ -302,8 +335,13 @@ private extension AchievementBadgeArtwork.Painter {
-    func steps() {
-        let soles: [(CGFloat, CGFloat, Enamel)] = [(28, 59, .ice), (65, 34, .mint)]
-        for (x, y, metal) in soles {
-            positioned(x, y, angle: 22) {
-                plate(metal, (-14, -15), (-9, -24), (4, -27), (13, -20), (15, -6), (9, 6), (-10, 6))
-                polygon(metal.light, (-12, -14), (-8, -22), (4, -24), (9, -20), (-4, -18), (-10, -8))
-                line(ink, 3, (-12, -9), (0, -4), (14, -10))
-                plate(metal, (-10, 12), (9, 12), (10, 21), (5, 26), (-5, 26), (-10, 22))
+    func clearStreak() {
+        // 五次连续有效交换对应五级台阶。各级踏面共用同一透视，立面加深以分清高差。
+        plate(.night, (30, 86), (30, 80), (85, 36), (85, 60))
+        polygon(0x215488, (31, 84), (83, 45), (83, 56))
+        for level in 0..<5 {
+            let x = 8 + CGFloat(level) * 11
+            let y = 74 - CGFloat(level) * 10
+            let material: Enamel = level < 2 ? .ice : .mint
+            positioned(x, y) {
+                plate(material, (0, 0), (22, 6), (22, 12), (0, 6), edge: 1.3)
+                plate(.steel, (0, 0), (11, -4), (33, 2), (22, 6), edge: 1.3)
+                polygon(material.light, (1, 0), (11, -4), (31, 2), (22, 5))
+                line(white, 2, (1, 0), (22, 6))
@@ -312,2 +350,2 @@ private extension AchievementBadgeArtwork.Painter {
-        glint(23, 18, 10, 0xFFDD54)
-        glint(72, 76, 7)
+        star(68, 17, 12)
+        glint(34, 24, 10, 0x6DFFE6)
diff --git a/Sources/Resources/en.lproj/Localizable.strings b/Sources/Resources/en.lproj/Localizable.strings
index 623c324..739a1f0 100644
--- a/Sources/Resources/en.lproj/Localizable.strings
+++ b/Sources/Resources/en.lproj/Localizable.strings
@@ -102 +102 @@
-"achievement.9.title" = "Every Move Counts";
+"achievement.9.title" = "Clear Streak";
diff --git a/Sources/Resources/ja.lproj/Localizable.strings b/Sources/Resources/ja.lproj/Localizable.strings
index 0d0e99e..6d5302c 100644
--- a/Sources/Resources/ja.lproj/Localizable.strings
+++ b/Sources/Resources/ja.lproj/Localizable.strings
@@ -95 +95 @@
-"achievement.9.title" = "一手ずつ確実に";
+"achievement.9.title" = "連続消去の頂点";
diff --git a/Sources/Resources/ko.lproj/Localizable.strings b/Sources/Resources/ko.lproj/Localizable.strings
index 1434433..3eb68ed 100644
--- a/Sources/Resources/ko.lproj/Localizable.strings
+++ b/Sources/Resources/ko.lproj/Localizable.strings
@@ -95 +95 @@
-"achievement.9.title" = "한 수 한 수";
+"achievement.9.title" = "연속 제거의 정점";
diff --git a/Sources/Resources/ru.lproj/Localizable.strings b/Sources/Resources/ru.lproj/Localizable.strings
index 837a548..501d726 100644
--- a/Sources/Resources/ru.lproj/Localizable.strings
+++ b/Sources/Resources/ru.lproj/Localizable.strings
@@ -95 +95 @@
-"achievement.9.title" = "Каждый ход в цель";
+"achievement.9.title" = "Пик серии";
diff --git a/Sources/Resources/zh-Hans.lproj/Localizable.strings b/Sources/Resources/zh-Hans.lproj/Localizable.strings
index 48955cb..6b58ff2 100644
--- a/Sources/Resources/zh-Hans.lproj/Localizable.strings
+++ b/Sources/Resources/zh-Hans.lproj/Localizable.strings
@@ -102 +102 @@
-"achievement.9.title" = "步步有解";
+"achievement.9.title" = "连消登顶";
```
