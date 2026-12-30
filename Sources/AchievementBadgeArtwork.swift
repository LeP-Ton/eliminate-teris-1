import Cocoa

/// 成就图案以 96 单位的透明画布设计，目录对外仍提供 48 点矢量图。
enum AchievementBadgeArtwork {
    static func accent(for definition: AchievementDefinition) -> NSColor {
        if case .pieceCleared(let kind, _) = definition.goal { return kind.color }
        switch definition.id {
        case 1, 10, 12, 17, 20: return NSColor(calibratedRed: 0.91, green: 0.57, blue: 0.12, alpha: 1)
        case 2, 6, 8, 19: return NSColor(calibratedRed: 0.55, green: 0.39, blue: 0.83, alpha: 1)
        case 3, 7, 9, 14: return NSColor(calibratedRed: 0.12, green: 0.62, blue: 0.46, alpha: 1)
        case 4, 11, 15: return NSColor(calibratedRed: 0.93, green: 0.35, blue: 0.28, alpha: 1)
        default: return NSColor(calibratedRed: 0.19, green: 0.50, blue: 0.84, alpha: 1)
        }
    }

    static func draw(_ definition: AchievementDefinition, muted: Bool) {
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSGraphicsContext.current?.cgContext.scaleBy(x: 0.5, y: 0.5)
        Painter(muted: muted).draw(definition)
    }

    /// 同一材质从受光棱、主色面到暗侧共用一组色阶。暗面偏冷，避免缩小后呈脏褐色。
    fileprivate struct Enamel {
        let light: Int
        let face: Int
        let shade: Int
        static let gold = Enamel(light: 0xFFF9A4, face: 0xFFBC20, shade: 0xE45509)
        static let ruby = Enamel(light: 0xFFA77A, face: 0xFF364B, shade: 0xA30851)
        static let ice = Enamel(light: 0xD2FFFF, face: 0x40DEFF, shade: 0x1460EB)
        static let mint = Enamel(light: 0xDCFF91, face: 0x22F8AD, shade: 0x008590)
        static let violet = Enamel(light: 0xFFBCFF, face: 0xBD5BFF, shade: 0x5121DC)
        static let steel = Enamel(light: 0xFFFFFF, face: 0xBFE9FF, shade: 0x5373AF)
        static let night = Enamel(light: 0x5073AD, face: 0x233D72, shade: 0x101638)
    }

    fileprivate struct Painter {
        typealias Point = (CGFloat, CGFloat)
        typealias Enamel = AchievementBadgeArtwork.Enamel
        let muted: Bool
        let ink = 0x0A102A
        let white = 0xFFFFFF

        func draw(_ definition: AchievementDefinition) {
            if case .pieceCleared(let kind, let count) = definition.goal {
                piece(kind, tier: count == 100 ? 1 : count == 1_000 ? 2 : 3)
                return
            }
            switch definition.id {
            case 1: joystick()
            case 2: rhythm()
            case 3: flag(checkered: false)
            case 4: sparkTouch()
            case 5: fourInHarmony()
            case 6: fiveInResonance()
            case 7, 8: chain(triple: definition.id == 8)
            case 9: clearStreak()
            case 10: trophy()
            case 11: flame()
            case 12: crown()
            case 13: flag(checkered: true)
            case 14: bullseye()
            case 15: rocket()
            case 16: stopwatch()
            case 17...19: stack(tier: definition.id - 16)
            case 20: tickets()
            default: break
            }
        }

        // 灰度在各个渐变停靠点上转换，保留高光和暗部的对比，两个状态完全共用轮廓。
        func color(_ hex: Int) -> NSColor {
            let r = CGFloat(hex >> 16) / 255
            let g = CGFloat((hex >> 8) & 255) / 255
            let b = CGFloat(hex & 255) / 255
            if muted {
                let value = 0.10 + 0.78 * (0.26 * r + 0.61 * g + 0.13 * b)
                return NSColor(srgbRed: value, green: value, blue: value, alpha: 1)
            }
            return NSColor(srgbRed: r, green: g, blue: b, alpha: 1)
        }

        func path(_ points: [Point], closed: Bool = true) -> NSBezierPath {
            let shape = NSBezierPath()
            for (index, p) in points.enumerated() {
                let point = NSPoint(x: p.0, y: p.1)
                if index == 0 { shape.move(to: point) } else { shape.line(to: point) }
            }
            if closed { shape.close() }
            return shape
        }

        func polygon(_ hex: Int, _ points: Point...) {
            color(hex).setFill()
            path(points).fill()
        }

        func line(_ hex: Int, _ width: CGFloat, _ points: Point...) {
            let shape = path(points, closed: false)
            shape.lineWidth = width
            shape.lineJoinStyle = .round
            color(hex).setStroke()
            shape.stroke()
        }

        /// 深色分隔线只画在形状外侧，细小的高光和嵌件不会被描边吃掉。
        func paint(_ shape: NSBezierPath, _ metal: Enamel, edge: CGFloat = 2, across: Bool = false) {
            if edge > 0 {
                shape.lineWidth = edge * 2
                shape.lineJoinStyle = .round
                color(ink).setStroke()
                shape.stroke()
            }
            let stops = across ? [metal.shade, metal.light, metal.face, metal.shade, metal.light]
                               : [metal.light, metal.face, metal.shade]
            NSGradient(colors: stops.map(color))?.draw(in: shape, angle: across ? 8 : 72)
        }

        func plate(_ metal: Enamel, _ points: Point..., edge: CGFloat = 2) {
            paint(path(points), metal, edge: edge)
        }

        func disc(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ metal: Enamel, edge: CGFloat = 2) {
            let bounds = NSRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
            paint(NSBezierPath(ovalIn: bounds), metal, edge: edge)
        }

        func positioned(_ x: CGFloat, _ y: CGFloat, angle: CGFloat = 0, scale: CGFloat = 1, _ body: () -> Void) {
            NSGraphicsContext.saveGraphicsState()
            defer { NSGraphicsContext.restoreGraphicsState() }
            let transform = NSAffineTransform()
            transform.translateX(by: x, yBy: y)
            transform.rotate(byDegrees: angle)
            transform.scale(by: scale)
            transform.concat()
            body()
        }

        func glint(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ hex: Int = 0xFFFFFF) {
            positioned(x, y, scale: size / 10) {
                polygon(hex, (0, -10), (2, -2), (8, 0), (2, 2), (0, 10), (-2, 2), (-8, 0), (-2, -2))
            }
        }

        func star(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ metal: Enamel = .gold) {
            positioned(x, y, scale: size / 20) {
                plate(metal, (0, -20), (6, -7), (20, -5), (10, 5), (12, 19), (0, 12), (-12, 19), (-10, 5), (-20, -5), (-6, -7))
                polygon(metal.light, (0, -20), (0, 1), (-12, 19), (-10, 5), (-20, -5), (-6, -7))
                polygon(metal.face, (-20, -5), (0, 1), (-10, 5))
                polygon(metal.shade, (0, 1), (20, -5), (10, 5), (12, 19))
                line(white, 1.7, (-16, -5), (-5, -7), (-1, -16))
            }
        }

        /// 斜切的方块用侧壁、上沿反光和斜向折射区分体积，尺寸由外轮廓控制。
        func block(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat, _ metal: Enamel) {
            positioned(x, y, scale: size / 24) {
                plate(metal, (4, 0), (20, 0), (24, 4), (24, 20), (20, 24), (4, 24), (0, 20), (0, 4), edge: 1.3)
                // 压暗锁定态的切边，避免相邻的银灰方块在小尺寸下连成一片。
                polygon(muted ? 0x30374C : metal.shade, (0, 19), (5, 16), (18, 16), (24, 4), (24, 20), (20, 24), (4, 24))
                polygon(metal.light, (0, 4), (4, 0), (20, 0), (16, 4), (5, 5), (0, 18))
                plate(metal, (5, 4), (19, 4), (19, 16), (16, 19), (4, 19), (4, 6), edge: 0)
                polygon(white, (3, 5), (5, 2), (15, 2), (6, 4), (3, 10))
                line(metal.face, 1.5, (7, 22), (19, 22), (22, 19))
            }
        }
    }
}

// MARK: - 入门与技巧

private extension AchievementBadgeArtwork.Painter {
    func joystick() {
        // 街机台面与底座错开一层，球头向左压杆。
        plate(.night, (8, 61), (88, 61), (88, 75), (80, 84), (16, 84), (8, 75))
        plate(.ice, (19, 45), (77, 45), (88, 62), (81, 69), (15, 69), (8, 62))
        polygon(0x2451C4, (9, 61), (87, 61), (80, 68), (16, 68))
        line(white, 2, (13, 59), (21, 47), (70, 47))
        plate(.night, (23, 57), (29, 49), (50, 49), (56, 57), (52, 61), (27, 61))
        plate(.steel, (27, 32), (37, 29), (46, 53), (36, 56))
        disc(28, 26, 18, .ruby)
        polygon(0xFFB090, (14, 28), (15, 19), (23, 12), (34, 13), (23, 17))
        polygon(0xC40944, (22, 40), (36, 35), (44, 23), (42, 34), (35, 41))
        glint(21, 19, 7)
        plate(.gold, (59, 50), (73, 50), (77, 56), (74, 59), (58, 59), (56, 56))
        line(0x78FAFF, 3, (21, 76), (42, 76))
        for x: CGFloat in [62, 70] { line(0xFCD653, 3, (x, 78), (x + 3, 73)) }
        glint(67, 24, 12, 0xFFE254)
    }

    func rhythm() {
        // 交错的频谱柱围绕白色脉冲展开。
        let bars: [(CGFloat, CGFloat, Enamel)] = [(8, 36, .ice), (25, 20, .violet), (42, 8, .ruby), (59, 26, .violet), (76, 35, .ice)]
        for (x, top, metal) in bars {
            let bottom = 96 - top
            plate(metal, (x, top + 6), (x + 12, top), (x + 12, bottom - 6), (x, bottom))
            polygon(metal.light, (x, top + 6), (x + 12, top), (x + 3, top + 11), (x, bottom - 7))
        }
        line(ink, 10, (6, 53), (29, 53), (40, 36), (51, 65), (63, 46), (70, 53), (90, 53))
        line(white, 5, (6, 53), (29, 53), (40, 36), (51, 65), (63, 46), (70, 53), (90, 53))
        glint(72, 17, 9, 0xFFEB80)
    }

    func flag(checkered: Bool) {
        // 两段旗面用不同透视表现折叠，终点旗的格纹沿同一折线延伸。
        plate(.gold, (12, 78), (36, 78), (45, 86), (7, 86))
        plate(.steel, (18, 81), (13, 14), (20, 14), (26, 81))
        disc(16, 13, 6, .gold)
        let cloth = path([(21, 18), (51, 10), (58, 16), (88, 12), (78, 32), (87, 47), (55, 53), (48, 47), (24, 54)])
        paint(cloth, checkered ? .steel : .mint)
        NSGraphicsContext.saveGraphicsState()
        cloth.addClip()
        if checkered {
            for row in 0..<3 {
                for col in 0..<6 where (row + col).isMultiple(of: 2) {
                    let x = CGFloat(col) * 11 + 21 + CGFloat(row)
                    let y = 18 + CGFloat(row) * 12 - CGFloat(col) * 2.7 + (col >= 3 ? 7 : 0)
                    polygon(0x14234B, (x, y), (x + 11, y - 2.7), (x + 12, y + 9.3), (x + 1, y + 12))
                }
            }
        } else {
            polygon(0x047D86, (53, 40), (86, 18), (78, 33), (90, 47), (55, 54))
            star(38, 31, 13)
        }
        polygon(0x13537C, (51, 10), (58, 16), (55, 53), (48, 47))
        line(white, 2, (22, 19), (50, 12), (58, 18), (83, 14))
        NSGraphicsContext.restoreGraphicsState()
        line(checkered ? 0xFFBD31 : 0x6BFFCB, 4, (43, 66), (70, 60))
        line(0x6199EF, 3, (42, 74), (58, 70))
    }

    func sparkTouch() {
        // 触点的爆发形和手套的分节关节之间留出深色分界。
        plate(.ruby, (8, 44), (19, 29), (9, 13), (30, 16), (40, 5), (47, 20), (69, 16), (57, 33), (67, 47), (44, 43), (27, 57), (25, 41))
        glint(36, 29, 22, 0xFFDD4E)
        glint(36, 29, 12)
        plate(.steel, (48, 81), (21, 70), (18, 62), (23, 57), (39, 60), (29, 37), (31, 31), (38, 30), (55, 49), (59, 40), (67, 40), (80, 48), (85, 60), (80, 70), (63, 85))
        polygon(0x6687BE, (20, 65), (44, 68), (52, 71), (76, 51), (84, 60), (59, 83), (47, 79))
        line(white, 4, (33, 36), (37, 35), (53, 55))
        line(0x38568F, 3, (54, 47), (60, 55))
        line(0x38568F, 3, (63, 42), (69, 50))
        plate(.ice, (54, 81), (79, 60), (89, 70), (65, 90))
        line(white, 2, (59, 81), (79, 64))
        glint(80, 23, 8, 0xFFDD51)
    }

    func fourInHarmony() {
        // 斜向切开的冰晶组成数字 4，中央的三角形镂空在灰度小图中也要保持通透。
        let four = path([(49, 10), (73, 10), (64, 50), (80, 50), (76, 65),
                         (61, 65), (57, 83), (37, 83), (41, 65), (9, 65), (12, 50)])
        four.append(path([(30, 50), (45, 50), (50, 27)]))
        four.windingRule = .evenOdd
        paint(four, .ice, edge: 2.5)
        polygon(0x2173EC, (73, 10), (64, 50), (57, 56), (65, 17))
        polygon(0x1648B8, (80, 50), (76, 65), (61, 65), (57, 83),
                (37, 83), (45, 76), (49, 59), (72, 59))
        polygon(0x2374E9, (9, 65), (16, 58), (49, 59), (41, 65))
        polygon(0xB9FFFF, (12, 50), (49, 10), (73, 10), (64, 17), (51, 17), (16, 56))
        line(white, 2.5, (17, 48), (50, 13), (65, 13))
        line(white, 2, (33, 52), (47, 52), (52, 28))
        // 两侧错开的声波与斜笔同向，留出数字横笔的端点。
        plate(.gold, (10, 37), (14, 21), (33, 14), edge: 1)
        plate(.gold, (66, 81), (72, 70), (87, 68), edge: 1)
        glint(69, 15, 10)
    }

    func fiveInResonance() {
        // 金环分前后两段绘制，前弧从数字开口掠过，保留 5 的横笔和下半部轮廓。
        func orbit(front: Bool) {
            positioned(48, 46, angle: -27) {
                let rim = NSBezierPath(ovalIn: NSRect(x: -45, y: -16, width: 90, height: 32))
                rim.appendOval(in: NSRect(x: -41, y: -12, width: 82, height: 21))
                rim.windingRule = .evenOdd
                if front {
                    NSBezierPath(rect: NSRect(x: -48, y: 0, width: 96, height: 20)).addClip()
                } else {
                    // 仅保留背弧的两端，数字的内侧留空。
                    let ends = NSBezierPath(rect: NSRect(x: -48, y: -20, width: 22, height: 22))
                    ends.append(NSBezierPath(rect: NSRect(x: 26, y: -20, width: 22, height: 22)))
                    ends.addClip()
                }
                paint(rim, .gold, edge: 1)
            }
        }
        orbit(front: false)

        let five = path([(29, 10), (79, 10), (74, 26), (42, 26), (39, 37),
                         (62, 37), (75, 50), (70, 70), (55, 84), (22, 84),
                         (12, 73), (24, 60), (32, 68), (49, 68), (55, 62),
                         (57, 54), (52, 51), (17, 51)])
        paint(five, .violet, edge: 2.5)
        polygon(0xFFDCFF, (29, 10), (79, 10), (71, 16), (34, 16), (23, 44), (17, 51))
        polygon(0x6330DA, (79, 10), (74, 26), (42, 26), (39, 37), (32, 43), (37, 20), (70, 20))
        polygon(0xF48FFF, (17, 51), (32, 43), (39, 37), (62, 37), (59, 43), (33, 46))
        polygon(0x5721C4, (75, 50), (70, 70), (55, 84), (22, 84), (27, 77), (53, 77), (65, 66))
        line(white, 2.5, (31, 69), (50, 69), (57, 62))
        line(white, 2, (30, 21), (32, 13), (62, 13))

        orbit(front: true)
        glint(74, 46, 12, 0xFFF8A3)
        glint(74, 46, 7)
    }

    func chain(triple: Bool) {
        // 保留链环中间的空隙，再补画前一环穿过后一环的部分。
        positioned(48, 48, angle: 43, scale: triple ? 0.81 : 1) {
            let pitch: CGFloat = triple ? 31 : 34
            let count = triple ? 3 : 2
            let metals: [Enamel] = triple ? [.gold, .violet, .ice] : [.mint, .ice]
            for i in 0..<count {
                let y = CGFloat(i) * pitch - CGFloat(count - 1) * pitch / 2
                positioned(i.isMultiple(of: 2) ? -5 : 5, y) {
                    let ring = path([(-18, -15), (-8, -25), (8, -25), (18, -15), (18, 15), (8, 25), (-8, 25), (-18, 15)])
                    ring.append(path([(-7, -11), (-3, -15), (3, -15), (7, -11), (7, 11), (3, 15), (-3, 15), (-7, 11)]))
                    ring.windingRule = .evenOdd
                    paint(ring, metals[i])
                    line(white, 2.5, (-16, 4), (-16, -14), (-7, -23), (6, -23))
                    if i > 0 {
                        // 沿上一环靠内的一侧，跨过当前环的上沿后折回。
                        let sign: CGFloat = i.isMultiple(of: 2) ? -1 : 1
                        let x = sign * 2.5
                        let y = 13 - pitch
                        let end: Point = (-sign * 4, y + 6.5)
                        line(ink, 15, (x, -pitch), (x, y), end)
                        line(metals[i - 1].face, 11, (x, -pitch - 1), (x, y), end)
                        line(metals[i - 1].light, 2, (x - 3, -pitch), (x - 3, y))
                    }
                }
            }
        }
        glint(18, 21, 13, triple ? 0xFFCC58 : 0x9CFFED)
        glint(78, 75, 9)
    }

    func clearStreak() {
        // 五次连续有效交换对应五级台阶。各级踏面共用同一透视，立面加深以分清高差。
        plate(.night, (30, 86), (30, 80), (85, 36), (85, 60))
        polygon(0x215488, (31, 84), (83, 45), (83, 56))
        for level in 0..<5 {
            let x = 8 + CGFloat(level) * 11
            let y = 74 - CGFloat(level) * 10
            let material: Enamel = level < 2 ? .ice : .mint
            positioned(x, y) {
                plate(material, (0, 0), (22, 6), (22, 12), (0, 6), edge: 1.3)
                plate(.steel, (0, 0), (11, -4), (33, 2), (22, 6), edge: 1.3)
                polygon(material.light, (1, 0), (11, -4), (31, 2), (22, 5))
                line(white, 2, (1, 0), (22, 6))
            }
        }
        star(68, 17, 12)
        glint(34, 24, 10, 0x6DFFE6)
    }
}

// MARK: - 挑战模式

private extension AchievementBadgeArtwork.Painter {
    func trophy() {
        for side: CGFloat in [-1, 1] {
            let x = 48 + 25 * side
            line(ink, 12, (x, 23), (48 + 36 * side, 23), (48 + 34 * side, 38), (48 + 24 * side, 49), (48 + 14 * side, 49))
            line(0xFFBD22, 7, (x, 23), (48 + 36 * side, 23), (48 + 34 * side, 38), (48 + 24 * side, 49), (48 + 14 * side, 49))
            line(0xFFFFAC, 2, (x, 21), (48 + 37 * side, 21), (48 + 35 * side, 34))
        }
        paint(path([(42, 53), (54, 53), (55, 67), (66, 74), (30, 74), (41, 67)]), .gold, across: true)
        paint(path([(21, 16), (75, 16), (69, 44), (58, 57), (48, 61), (38, 57), (27, 44)]), .gold, across: true)
        polygon(0xFFF684, (25, 19), (33, 20), (38, 50), (30, 42))
        plate(.gold, (19, 11), (77, 11), (75, 20), (21, 20))
        line(white, 2, (23, 13), (53, 13))
        plate(.night, (30, 72), (66, 72), (73, 84), (23, 84))
        polygon(0xFFCF51, (35, 75), (61, 75), (63, 81), (33, 81))
        star(48, 37, 14, .ruby)
        glint(28, 17, 12)
    }

    func flame() {
        // 外焰向右卷，内焰逆向回折。三层明度在锁定状态也能分辨。
        plate(.ruby, (47, 89), (26, 82), (12, 64), (11, 43), (22, 52), (24, 33), (43, 6), (46, 23), (59, 33), (66, 18), (81, 43), (84, 62), (70, 81))
        polygon(0xFF8950, (12, 45), (22, 54), (26, 34), (42, 9), (34, 40), (23, 66))
        polygon(0xD10C47, (48, 88), (71, 59), (76, 38), (83, 62), (69, 80))
        plate(.gold, (46, 87), (30, 76), (24, 61), (35, 65), (41, 38), (52, 50), (60, 59), (66, 45), (72, 64), (62, 80), edge: 0)
        polygon(0xFFFFBC, (47, 87), (36, 74), (47, 59), (48, 70), (58, 66), (56, 79))
        glint(17, 22, 8, 0xFFBD36)
        polygon(0xFF774D, (76, 13), (80, 5), (84, 15), (81, 21))
    }

    func crown() {
        plate(.gold, (8, 26), (31, 43), (48, 10), (65, 43), (88, 26), (76, 69), (20, 69))
        polygon(0xFFFBA5, (9, 28), (31, 44), (48, 12), (41, 51), (24, 59))
        polygon(0xEC6511, (48, 12), (65, 44), (87, 28), (68, 57), (53, 53))
        polygon(0xFFDD48, (22, 65), (29, 55), (67, 55), (74, 65))
        line(white, 2.5, (16, 37), (31, 48), (46, 19))
        plate(.gold, (19, 67), (77, 67), (80, 78), (16, 78))
        line(0xFFFAB2, 3, (20, 70), (73, 70))
        for x: CGFloat in [12, 48, 84] { disc(x, x == 48 ? 12 : 26, 6, .gold) }
        plate(.ruby, (48, 34), (60, 51), (48, 66), (36, 51))
        polygon(0xFFBFCC, (48, 36), (48, 51), (38, 51))
        polygon(0xB10853, (48, 51), (59, 51), (48, 64))
        for x: CGFloat in [28, 68] { disc(x, 57, 4, .ice, edge: 1) }
        glint(43, 46, 7)
        glint(72, 76, 9)
    }

    func bullseye() {
        disc(42, 54, 35, .steel)
        disc(42, 54, 30, .mint)
        disc(42, 54, 23, .night)
        disc(42, 54, 16, .mint, edge: 0)
        disc(42, 54, 9, .night, edge: 0)
        // 箭杆延伸到圆心，尾翼与表盘之间留出暗边。
        plate(.gold, (42, 54), (51, 34), (54, 41), (68, 24), (72, 28), (56, 44), (63, 46))
        plate(.ruby, (61, 31), (63, 17), (76, 6), (76, 19), (89, 20), (77, 33), (65, 35))
        line(0xFFF3B2, 3, (46, 50), (79, 17))
        glint(18, 34, 9)
    }

    func rocket() {
        positioned(48, 48, angle: 41, scale: 0.90) {
            plate(.ruby, (-12, -2), (-28, 14), (-30, 35), (-8, 24), (8, 24), (30, 35), (28, 14), (12, -2))
            polygon(0xFFAB57, (-25, 14), (-17, 7), (-21, 22), (-28, 30))
            plate(.gold, (-11, 25), (0, 54), (11, 25))
            polygon(0xFFFFCA, (-5, 28), (0, 42), (5, 28))
            paint(path([(0, -52), (12, -36), (18, -17), (17, 6), (11, 22), (-11, 22), (-17, 6), (-18, -17), (-12, -36)]), .steel)
            polygon(0x5676BB, (12, -33), (18, -17), (16, 7), (11, 22), (0, 22), (10, 0))
            polygon(white, (-16, -16), (-10, -30), (-5, -26), (-10, 11))
            plate(.ruby, (0, -52), (12, -36), (15, -25), (-15, -25), (-12, -36))
            polygon(0xFFA071, (0, -48), (-5, -30), (-11, -29))
            disc(0, -6, 11, .night)
            disc(0, -6, 7, .ice, edge: 0)
            line(white, 2, (-5, -6), (-2, -11), (3, -11))
            plate(.night, (-12, 18), (12, 18), (14, 26), (-14, 26))
            line(0x7FFBFF, 3, (-8, 22), (8, 22))
        }
        glint(19, 24, 11, 0xFFDA48)
        glint(73, 77, 8)
    }

    func stopwatch() {
        plate(.steel, (41, 11), (55, 11), (55, 25), (41, 25))
        plate(.gold, (35, 6), (61, 6), (61, 15), (35, 15))
        plate(.ruby, (67, 24), (75, 16), (85, 27), (78, 34))
        disc(48, 54, 35, .ice)
        disc(48, 54, 28, .night)
        for index in 0..<12 {
            positioned(48, 54, angle: CGFloat(index) * 30) {
                let major = index.isMultiple(of: 3)
                line(major ? white : 0x79C3FC, major ? 4 : 2, (0, -25), (0, major ? -18 : -21))
            }
        }
        polygon(0xFFB226, (44, 54), (66, 34), (52, 58))
        line(white, 4, (48, 54), (36, 47))
        disc(48, 54, 5, .gold)
        glint(21, 35, 10)
    }
}

// MARK: - 累计成就

private extension AchievementBadgeArtwork.Painter {
    func stack(tier: Int) {
        // 从三块到十块，塔尖保留单独的亮点，层数随累计量增长。
        let rows = tier + 1
        let pitch = 78 / CGFloat(rows)
        let colors: [Enamel] = [.gold, .mint, .ice, .violet]
        for row in 0..<rows {
            let y = 10 + CGFloat(row) * pitch
            let left = 48 - CGFloat(row + 1) * pitch / 2
            for column in 0...row {
                block(left + CGFloat(column) * pitch + 1, y, pitch - 2, colors[row])
            }
        }
        glint(48 - pitch / 2 + 5, 13, 9)
        if tier >= 2 { glint(76, 24, 10, 0xFFEB81) }
        if tier == 3 { glint(16, 34, 8, 0x96F9FF) }
    }

    func tickets() {
        for (index, metal) in [Enamel.violet, .ice, .gold].enumerated() {
            positioned(47, 35 + CGFloat(index) * 13, angle: CGFloat(index) * 15 - 20) {
                plate(metal, (-35, -20), (35, -20), (35, -7), (29, 0), (35, 7), (35, 20), (-35, 20), (-35, 7), (-29, 0), (-35, -7))
                line(metal.light, 2.5, (-31, -15), (31, -15))
                if index == 2 {
                    star(-8, 0, 15, .ruby)
                    for y: CGFloat in [-18, -7, 4, 15] { line(0xA7411B, 3, (16, y), (16, y + 5)) }
                    line(0xFFFAAC, 4, (24, -11), (24, 11))
                }
            }
        }
    }

    func piece(_ kind: PieceKind, tier: Int) {
        let metal: Enamel
        switch kind {
        case .orangeRicky: metal = .gold
        case .blueRicky: metal = .ice
        case .clevelandZ: metal = .mint
        case .rhodeIslandZ: metal = .ruby
        }
        // 直接读取棋盘坐标，以免镜像的方块与实际累计类型错配。
        for cell in kind.blocks {
            block(10 + CGFloat(cell.x) * 26, 9 + CGFloat(1 - cell.y) * 26, 24, metal)
        }
        // 等级由星数和翼展共同表达。金属翼在方块下方展开，不改动原有剪影。
        for side: CGFloat in [-1, 1] {
            func wing(_ x: CGFloat, _ y: CGFloat) -> Point { (48 + side * x, y) }
            if tier == 1 {
                plate(.steel, wing(12, 71), wing(28, 67), wing(21, 76), wing(12, 78))
            } else if tier == 2 {
                plate(.ice, wing(19, 71), wing(38, 63), wing(30, 76), wing(20, 80))
                polygon(0x7EEAFF, wing(19, 81), wing(28, 78), wing(22, 85))
            } else {
                plate(.gold, wing(26, 70), wing(43, 60), wing(37, 74), wing(28, 78))
                polygon(0xFFB320, wing(25, 81), wing(37, 76), wing(29, 86))
            }
        }
        for index in 0..<tier {
            let offset = (CGFloat(index) - CGFloat(tier - 1) / 2) * 20
            let outer = abs(offset) > 10
            star(48 + offset, outer ? 72 : 76, outer ? 9 : 12)
        }
    }
}
