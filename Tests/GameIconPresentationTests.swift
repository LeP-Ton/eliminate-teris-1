import Cocoa
import XCTest
@testable import EliminateTeris1

final class GameIconPresentationTests: AchievementTestCase {
    private func descendants(_ view: NSView) -> [NSView] { [view] + view.subviews.flatMap(descendants) }

    private func bitmap(_ image: NSImage) throws -> NSBitmapImageRep {
        try XCTUnwrap(NSBitmapImageRep(data: XCTUnwrap(image.tiffRepresentation)))
    }

    private func inkBounds(_ bitmap: NSBitmapImageRep) -> NSRect {
        var minX = bitmap.pixelsWide, minY = bitmap.pixelsHigh, maxX = -1, maxY = -1
        for y in 0..<bitmap.pixelsHigh {
            for x in 0..<bitmap.pixelsWide where (bitmap.colorAt(x: x, y: y)?.alphaComponent ?? 0) > 0.2 {
                minX = min(minX, x); maxX = max(maxX, x); minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        guard maxX >= minX else { return .zero }
        return NSRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1)
    }

    func testSystemSymbolsKeepTheirInkAspectRatio() throws {
        _ = NSApplication.shared
        for name in ["infinity", "music.note", "hand.tap", "flag"] {
            let original = try XCTUnwrap(NSImage(systemSymbolName: name, accessibilityDescription: nil))
                .withSymbolConfiguration(.init(pointSize: 32, weight: .regular))!
            // 先放大参考矢量再测量，避免原始十几像素的字形取整放大比例误差。
            let reference = NSImage(size: NSSize(width: original.size.width * 4, height: original.size.height * 4), flipped: true) { rect in
                original.draw(in: rect)
                return true
            }
            let baseline = inkBounds(try bitmap(reference))
            for size in [NSSize(width: 64, height: 64), NSSize(width: 100, height: 40)] {
                let rendered = NSImage(size: size, flipped: true) { bounds in
                    HomeStyle.symbol(name, in: bounds)
                    return true
                }
                let ink = inkBounds(try bitmap(rendered))
                XCTAssertGreaterThan(ink.width, 0)
                XCTAssertEqual(ink.width / ink.height, baseline.width / baseline.height, accuracy: 0.15, name)
            }
        }
    }

    func testEveryModeAndAchievementRendersIncludingLocalTrophyAndAllTiers() throws {
        for mode in HomeGameMode.allCases {
            let image = NSImage(size: NSSize(width: 48, height: 48), flipped: true) { bounds in
                HomeStyle.symbol(mode.symbol, in: bounds.insetBy(dx: 3, dy: 3))
                return true
            }
            XCTAssertGreaterThan(inkBounds(try bitmap(image)).width, 16, mode.key)
        }
        for definition in AchievementDefinition.all {
            for muted in [false, true] {
                let ink = inkBounds(try bitmap(AchievementIconCatalog.image(for: definition, muted: muted)))
                XCTAssertGreaterThan(ink.width, 10, "成就 \(definition.id) 不应显示空图标")
                XCTAssertGreaterThan(ink.height, 10)
            }
        }
        let fullSet = try AchievementDefinition.all.map { try XCTUnwrap(AchievementIconCatalog.image(for: $0).tiffRepresentation) }
        XCTAssertEqual(Set(fullSet).count, 32, "全部徽章应具有各自的身份或等级")
        for first in [21, 24, 27, 30] {
            let data = try (first...first + 2).map { id in
                try XCTUnwrap(AchievementIconCatalog.image(for: AchievementDefinition.all[id - 1]).tiffRepresentation)
            }
            XCTAssertEqual(Set(data).count, 3, "同一类型的百、千、万图标应可区分")
        }
    }

    func testSmallBadgesKeepSilhouettesContrastAndDistinctLockedTiers() throws {
        _ = NSApplication.shared
        var lockedImages = Set<Data>()
        for definition in AchievementDefinition.all {
            let label = "成就 \(definition.id)"
            func render(muted: Bool) throws -> NSBitmapImageRep {
                let icon = AchievementIconCatalog.image(for: definition, muted: muted)
                let small = NSImage(size: NSSize(width: 24, height: 24), flipped: true) { bounds in
                    icon.draw(in: bounds, from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
                    return true
                }
                return try bitmap(small)
            }
            let locked = try render(muted: true)
            let unlocked = try render(muted: false)
            let ink = inkBounds(locked)
            XCTAssertEqual(ink, inkBounds(unlocked), label)
            XCTAssertGreaterThanOrEqual(ink.width, CGFloat(locked.pixelsWide) * 0.65, label)
            XCTAssertGreaterThanOrEqual(ink.height, CGFloat(locked.pixelsHigh) * 0.65, label)
            XCTAssertGreaterThan(ink.minX, 0, label)
            XCTAssertGreaterThan(ink.minY, 0, label)
            XCTAssertLessThan(ink.maxX, CGFloat(locked.pixelsWide), label)
            XCTAssertLessThan(ink.maxY, CGFloat(locked.pixelsHigh), label)

            // 仅比较不透明主体，排除边缘抗锯齿产生的颜色舍入误差。
            var grayRange: CGFloat = 0
            var highlights = 0, shadows = 0, saturated = 0
            for y in 0..<locked.pixelsHigh {
                for x in 0..<locked.pixelsWide {
                    guard let gray = locked.colorAt(x: x, y: y)?.usingColorSpace(.sRGB),
                          gray.alphaComponent > 0.9,
                          let rgb = unlocked.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { continue }
                    grayRange = max(grayRange, abs(gray.redComponent - gray.greenComponent), abs(gray.blueComponent - gray.greenComponent))
                    if gray.greenComponent > 0.63 { highlights += 1 }
                    if gray.greenComponent < 0.40 { shadows += 1 }
                    let channels = [rgb.redComponent, rgb.greenComponent, rgb.blueComponent]
                    if (channels.max() ?? 0) - (channels.min() ?? 0) > 0.35 { saturated += 1 }
                }
            }
            XCTAssertLessThan(grayRange, 0.025, label)
            XCTAssertGreaterThan(highlights, 5, label)
            XCTAssertGreaterThan(shadows, 5, label)
            XCTAssertGreaterThan(saturated, 10, label)
            lockedImages.insert(try XCTUnwrap(locked.representation(using: .png, properties: [:])))
        }
        XCTAssertEqual(lockedImages.count, AchievementDefinition.all.count, "锁定后仍应能区分各枚成就")
    }

    func testHomeBadgesChangeFromGrayscaleToColorWhenUnlocked() throws {
        _ = NSApplication.shared
        let original = Localizer.shared.language
        defer { Localizer.shared.setLanguage(original) }
        Localizer.shared.setLanguage(.chineseSimplified)
        let path = HomeAchievementPathView(frame: NSRect(x: 0, y: 0, width: 1120, height: 140))
        // 两次刷新保持前五枚成就的顺序，检查已有按钮能否随解锁切换配色。
        for unlocked in [[], [1, 2, 3, 4, 5]] {
            defaults.set(["version": 1, "unlocked": unlocked, "metrics": [:]], forKey: AchievementsManager.storageKey)
            path.refresh(manager: AchievementsManager(defaults: defaults))
            path.layoutSubtreeIfNeeded()
            let badges = path.subviews.compactMap { $0 as? HomeAchievementButton }.filter { !$0.isHidden }
            XCTAssertEqual(badges.count, 5)
            for badge in badges {
                let pixels = try XCTUnwrap(badge.bitmapImageRepForCachingDisplay(in: badge.bounds))
                badge.cacheDisplay(in: badge.bounds, to: pixels)
                // 只统计左上前层，右侧绿色对勾不能被视为彩色图案。
                let plate = badge.iconPlateRect
                let scale = CGFloat(pixels.pixelsWide) / badge.bounds.width
                var colorfulPixels = 0
                for y in 0..<pixels.pixelsHigh {
                    for x in Int(plate.minX * scale)..<Int(plate.maxX * scale) {
                        guard let color = pixels.colorAt(x: x, y: y)?.usingColorSpace(.sRGB), color.alphaComponent > 0.5 else { continue }
                        let channels = [color.redComponent, color.greenComponent, color.blueComponent]
                        if (channels.max() ?? 0) - (channels.min() ?? 0) > 0.35 { colorfulPixels += 1 }
                    }
                }
                let name = badge.accessibilityLabel() ?? "成就"
                // 对勾下折点应为绿色，上方留空。圆形实底会把两处同时填满。
                let center = badge.statusCenter
                func isGreen(_ offsetY: CGFloat) throws -> Bool {
                    let x = Int((center.x - 2.4) * scale)
                    let y = Int((center.y + offsetY) * CGFloat(pixels.pixelsHigh) / badge.bounds.height)
                    let color = try XCTUnwrap(pixels.colorAt(x: x, y: y)?.usingColorSpace(.sRGB))
                    return color.greenComponent - color.redComponent > 0.3
                }
                XCTAssertFalse(try isGreen(-4), name)
                XCTAssertEqual(try isGreen(3.5), !unlocked.isEmpty, name)
                if unlocked.isEmpty {
                    XCTAssertEqual(colorfulPixels, 0, "\(name) 未解锁时应显示灰度图案")
                } else {
                    XCTAssertGreaterThan(colorfulPixels, 10, "\(name) 解锁后应显示彩色图案")
                }
            }
        }
    }

    func testProductionPanelHasNoIconPreviewEntryAndDoesNotChangeProgress() throws {
        _ = NSApplication.shared
        let original = Localizer.shared.language
        defer { Localizer.shared.setLanguage(original) }
        Localizer.shared.setLanguage(.chineseSimplified)
        let saved = defaults.object(forKey: AchievementsManager.storageKey) as? NSDictionary
        let controller = AchievementsWindowController(manager: manager)
        defer { controller.close() }
        controller.refresh()
        let content = try XCTUnwrap(controller.window?.contentView)
        content.layoutSubtreeIfNeeded()
        XCTAssertFalse(descendants(content).compactMap { $0 as? NSButton }.contains { $0.title.contains("图标预览") })
        XCTAssertFalse(controller.responds(to: NSSelectorFromString("showIconPreview")))
        XCTAssertEqual(descendants(content).filter { $0 is NSProgressIndicator }.count, 32)
        XCTAssertEqual(manager.unlockedIDs(), [])
        XCTAssertEqual(defaults.object(forKey: AchievementsManager.storageKey) as? NSDictionary, saved)
    }

    func testTestOnlyContactSheetExportsEveryBadgeWithoutUnlocking() throws {
        _ = NSApplication.shared
        let original = Localizer.shared.language
        defer { Localizer.shared.setLanguage(original) }
        let saved = defaults.object(forKey: AchievementsManager.storageKey) as? NSDictionary
        for language in AppLanguage.allCases {
            Localizer.shared.setLanguage(language)
            let sheet = AchievementIconContactSheet(frame: NSRect(x: 0, y: 0, width: AchievementIconContactSheet.width, height: AchievementIconContactSheet.height))
            let bitmap = try XCTUnwrap(sheet.bitmapImageRepForCachingDisplay(in: sheet.bounds))
            sheet.cacheDisplay(in: sheet.bounds, to: bitmap)
            if language == .chineseSimplified {
                let png = try XCTUnwrap(bitmap.representation(using: .png, properties: [:]))
                try png.write(to: FileManager.default.temporaryDirectory.appendingPathComponent("eliminate-all-achievement-icons.png"))
            }
        }
        XCTAssertEqual(manager.unlockedIDs(), [])
        XCTAssertEqual(defaults.object(forKey: AchievementsManager.storageKey) as? NSDictionary, saved)
    }

    func testRedesignedBadgesRenderAndRemainClickableInHomeLabels() throws {
        _ = NSApplication.shared
        let original = Localizer.shared.language
        defer { Localizer.shared.setLanguage(original) }
        Localizer.shared.setLanguage(.chineseSimplified)
        let domain = "badge-label-preview.\(UUID().uuidString)"
        let fixture = try XCTUnwrap(UserDefaults(suiteName: domain))
        defer { fixture.removePersistentDomain(forName: domain) }
        fixture.set(["version": 1, "unlocked": [17, 18, 19], "metrics": [:]], forKey: AchievementsManager.storageKey)
        let progress = AchievementsManager(defaults: fixture)
        let home = HomeDashboardView(frame: NSRect(x: 0, y: 0, width: 1180, height: 800))
        home.refresh(snapshot: GameSnapshot(mode: .free, elapsedTime: 0, remainingTime: nil,
                                           remainingSwaps: nil, isRunning: false, isFinished: false), mode: .free, manager: progress)
        home.layoutSubtreeIfNeeded()
        let badges = home.achievementPath.subviews.compactMap { $0 as? HomeButton }.filter { !$0.isHidden && $0.toolTip != nil }
        var selected: Int?
        home.onAchievement = { selected = $0 }
        for id in [17, 18, 19] {
            let description = AchievementText.string(AchievementDefinition.all[id - 1].descriptionKey)
            let button = try XCTUnwrap(badges.first { $0.toolTip?.contains(description) == true })
            button.performClick(nil)
            XCTAssertEqual(selected, id)
        }
        let rect = try XCTUnwrap(badges.map(\.frame).reduce(nil as NSRect?) { $0?.union($1) ?? $1 })
        let strip = home.achievementPath.convert(rect, to: home)
        let bitmap = try XCTUnwrap(home.bitmapImageRepForCachingDisplay(in: strip))
        home.cacheDisplay(in: strip, to: bitmap)
        try XCTUnwrap(bitmap.representation(using: .png, properties: [:])).write(to: FileManager.default.temporaryDirectory.appendingPathComponent("eliminate-game-badge-labels.png"))
    }

    func testHomeBadgePlatesTitlesAndStatusAcrossWindowWidths() throws {
        _ = NSApplication.shared
        let original = Localizer.shared.language
        defer { Localizer.shared.setLanguage(original) }
        let snapshot = GameSnapshot(mode: .free, elapsedTime: 0, remainingTime: nil,
                                    remainingSwaps: nil, isRunning: false, isFinished: false)
        for unlocked in [[], [1, 2, 3, 4, 5]] {
            defaults.set(["version": 1, "unlocked": unlocked, "metrics": [:]], forKey: AchievementsManager.storageKey)
            let progress = AchievementsManager(defaults: defaults)
            let home = HomeDashboardView(frame: .zero)
            for language in AppLanguage.allCases {
                Localizer.shared.setLanguage(language)
                for width: CGFloat in [960, 1440, 1920, 2560, 1180] {
                    home.setFrameSize(NSSize(width: width, height: width > 1440 ? 1080 : 800))
                    home.refresh(snapshot: snapshot, mode: .free, manager: progress)
                    home.layoutSubtreeIfNeeded()
                    let badges = home.achievementPath.subviews.compactMap { $0 as? HomeAchievementButton }.filter { !$0.isHidden }
                    XCTAssertGreaterThanOrEqual(badges.count, 5)
                    for badge in badges {
                        let name = badge.accessibilityLabel() ?? "成就"
                        let context = "\(language.rawValue) / \(width) / \(name)"
                        let definition = try XCTUnwrap(badge.definition)
                        XCTAssertTrue(badge.toolTip?.hasPrefix(AchievementText.string(definition.titleKey)) == true, context)
                        let plate = badge.iconPlateRect
                        let face = badge.faceRect
                        XCTAssertTrue(badge.bounds.contains(plate), context)
                        XCTAssertGreaterThan(face.minY - plate.minY, 5, context)
                        XCTAssertLessThan(plate.maxY, face.maxY, context)
                        let top = NSPoint(x: plate.midX, y: plate.minY + 3)
                        XCTAssertTrue(home.achievementPath.hitTest(badge.convert(top, to: home)) === badge, context)

                        let pixels = try XCTUnwrap(badge.bitmapImageRepForCachingDisplay(in: badge.bounds))
                        badge.cacheDisplay(in: badge.bounds, to: pixels)
                        let scale = CGFloat(pixels.pixelsWide) / badge.bounds.width
                        let verticalScale = CGFloat(pixels.pixelsHigh) / badge.bounds.height
                        let raisedPixel = try XCTUnwrap(pixels.colorAt(x: Int(top.x * scale), y: Int(top.y * verticalScale)))
                        XCTAssertGreaterThan(raisedPixel.alphaComponent, 0.7, context)

                        // 分开测量前层图案、居中标题和右侧状态的实际像素轮廓。
                        var icon = NSRect.null, title = NSRect.null, status = NSRect.null
                        let statusX = badge.statusCenter.x
                        for y in stride(from: Int(6 * verticalScale), to: pixels.pixelsHigh - Int(4 * verticalScale), by: 2) {
                            for x in stride(from: Int(8 * scale), to: pixels.pixelsWide - Int(8 * scale), by: 2) {
                                guard let color = pixels.colorAt(x: x, y: y)?.usingColorSpace(.sRGB),
                                      color.alphaComponent > 0.5,
                                      max(color.redComponent, color.greenComponent, color.blueComponent) > 0.60 else { continue }
                                let point = NSRect(x: CGFloat(x) / scale, y: CGFloat(y) / verticalScale,
                                                   width: 1 / scale, height: 1 / verticalScale)
                                if point.midX < plate.maxX - 4 {
                                    icon = icon.union(point)
                                } else if point.midX > statusX - 12 {
                                    status = status.union(point)
                                } else {
                                    title = title.union(point)
                                }
                            }
                        }
                        XCTAssertFalse(icon.isNull || title.isNull || status.isNull, context)
                        XCTAssertEqual(icon.midX, plate.midX, accuracy: 4, context)
                        XCTAssertEqual(icon.midY, plate.midY, accuracy: 4, context)
                        XCTAssertEqual(title.midX, face.midX + 6, accuracy: 3, context)
                        XCTAssertEqual(title.midY, face.midY, accuracy: 3, context)
                        XCTAssertEqual(status.midX, badge.bounds.maxX - min(37, badge.bounds.width * 0.19), accuracy: 2, context)
                        XCTAssertEqual(status.midY, face.midY, accuracy: 2, context)
                        XCTAssertGreaterThan(title.minX - icon.maxX, 4, context)
                        XCTAssertGreaterThan(status.minX - title.maxX, 4, context)
                    }
                    if language == .chineseSimplified, width == 1920, !unlocked.isEmpty {
                        let rect = try XCTUnwrap(badges.map(\.frame).reduce(nil as NSRect?) { $0?.union($1) ?? $1 })
                        let strip = home.achievementPath.convert(rect, to: home)
                        let image = try XCTUnwrap(home.bitmapImageRepForCachingDisplay(in: strip))
                        home.cacheDisplay(in: strip, to: image)
                        try XCTUnwrap(image.representation(using: .png, properties: [:])).write(to: FileManager.default.temporaryDirectory.appendingPathComponent("eliminate-fullscreen-badge-labels.png"))
                    }
                }
            }
        }
    }
}
