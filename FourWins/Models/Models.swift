import SwiftUI

enum AppLanguage: String, Codable, CaseIterable {
    case en
    case vi
}

enum TrackingMode: String, Codable, CaseIterable, Identifiable {
    case yesNo
    case count
    case measure

    var id: String { rawValue }
}

enum WinPillar: String, Codable, CaseIterable {
    case mental
    case physical
    case spiritual
    case accountability
    case custom
}

struct WinItem: Identifiable, Codable, Equatable {
    var id: String
    var pillar: WinPillar
    var titleEN: String
    var titleVI: String
    var subtitleEN: String
    var subtitleVI: String
    var customTitle: String?
    var customSubtitle: String?
    var iconName: String
    var colorHex: String
    var trackingMode: TrackingMode
    var targetValue: Double
    var unit: String

    func displayTitle(_ lang: AppLanguage) -> String {
        if let custom = customTitle, !custom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return custom
        }
        return lang == .vi ? titleVI : titleEN
    }

    func displaySubtitle(_ lang: AppLanguage) -> String {
        if let custom = customSubtitle, !custom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return custom
        }
        return lang == .vi ? subtitleVI : subtitleEN
    }

    func shortPillarLabel(_ lang: AppLanguage) -> String {
        switch pillar {
        case .mental: return lang == .vi ? "Trí tuệ" : "Mental"
        case .physical: return lang == .vi ? "Thể chất" : "Physical"
        case .spiritual: return lang == .vi ? "Tinh thần" : "Spiritual"
        case .accountability: return lang == .vi ? "Trách nhiệm" : "Accountability"
        case .custom: return displayTitle(lang)
        }
    }

    var accentColor: Color {
        Color(hex: colorHex)
    }
}

struct DailyReflection: Codable, Equatable, Identifiable {
    var id: String { dateKey }
    var dateKey: String
    var intention: String
    var wentWell: String
    var gotInTheWay: String
    var rating: Int // 1...5
}

enum WallpaperPreset: String, Codable, CaseIterable, Identifiable {
    case yearProgress
    case dotHeatmap
    case focusCalendar

    var id: String { rawValue }

    func label(_ lang: AppLanguage) -> String {
        switch self {
        case .yearProgress:
            return lang == .vi ? "4 Wins + Tiến độ năm" : "4 Wins + Year Progress"
        case .dotHeatmap:
            return lang == .vi ? "4 Wins + Dot Heatmap" : "4 Wins + Dot Heatmap"
        case .focusCalendar:
            return lang == .vi ? "Tập trung & Lịch tháng" : "Minimalist Focus & Calendar"
        }
    }
}

enum BackdropStyle: String, Codable, CaseIterable, Identifiable {
    case deepMountain
    case obsidianMesh
    case midnightOcean
    case pureOLED
    case customPhoto

    var id: String { rawValue }

    func label(_ lang: AppLanguage) -> String {
        switch self {
        case .deepMountain: return lang == .vi ? "Núi đêm sâu" : "Deep Mountain"
        case .obsidianMesh: return lang == .vi ? "Obsidian Mesh" : "Obsidian Mesh"
        case .midnightOcean: return lang == .vi ? "Đại dương đêm" : "Midnight Ocean"
        case .pureOLED: return lang == .vi ? "OLED Tối giản" : "Pure OLED"
        case .customPhoto: return lang == .vi ? "Ảnh của bạn" : "Custom Photo"
        }
    }
}

enum WallpaperColorMode: String, Codable, CaseIterable, Identifiable {
    case pillarAccents
    case monochromeGlass

    var id: String { rawValue }
}

enum WallpaperCardsLayout: String, Codable, CaseIterable, Identifiable {
    case fourRows
    case twoByTwo

    var id: String { rawValue }
}

struct WallpaperConfig: Codable, Equatable {
    var preset: WallpaperPreset = .focusCalendar
    var backdrop: BackdropStyle = .deepMountain
    var cardOpacity: Double = 0.72
    var backgroundDimmer: Double = 0.30
    var safeZoneTopPercent: Double = 0.285
    var colorMode: WallpaperColorMode = .pillarAccents
    var cardsLayout: WallpaperCardsLayout = .fourRows
    var showYearProgress: Bool = true
    var showDailyIntention: Bool = true
    var showSubtitles: Bool = true
}

struct AppState: Codable {
    var language: AppLanguage
    var wins: [WinItem]
    var entries: [String: [String: Double]] // dateKey -> [winId: value]
    var reflections: [String: DailyReflection] // dateKey -> reflection
    var morningIntention: String
    var wallpaperConfig: WallpaperConfig
}

enum DateKey {
    private static let formatter: DateFormatter = {
        let df = DateFormatter()
        df.calendar = Calendar(identifier: .gregorian)
        df.locale = Locale(identifier: "en_US_POSIX")
        df.timeZone = .current
        df.dateFormat = "yyyy-MM-dd"
        return df
    }()

    static func string(from date: Date) -> String {
        formatter.string(from: date)
    }

    static func todayString() -> String {
        string(from: Date())
    }

    static func date(from key: String) -> Date? {
        formatter.date(from: key)
    }

    static func daysAgo(_ days: Int, from base: Date = Date()) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: base) ?? base
    }

    static func shortDayLabel(for date: Date, lang: AppLanguage) -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: lang == .vi ? "vi_VN" : "en_US")
        df.dateFormat = lang == .vi ? "EEE" : "EE"
        let raw = df.string(from: date)
        if lang == .vi {
            return raw.replacingOccurrences(of: "Th ", with: "T")
        }
        return String(raw.prefix(2))
    }

    static func headerDate(for date: Date, lang: AppLanguage) -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: lang == .vi ? "vi_VN" : "en_US")
        df.dateFormat = lang == .vi ? "EEE, dd 'thg' M" : "EEE, MMM d"
        return df.string(from: date)
    }

    static func lockScreenDate(for date: Date, lang: AppLanguage) -> String {
        let df = DateFormatter()
        df.locale = Locale(identifier: lang == .vi ? "vi_VN" : "en_US")
        df.dateFormat = lang == .vi ? "EEEE, d 'tháng' M" : "EEEE, MMMM d"
        return df.string(from: date)
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: UInt64
        switch cleaned.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (167, 139, 250)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255.0,
            green: Double(g) / 255.0,
            blue: Double(b) / 255.0,
            opacity: 1.0
        )
    }
}

enum Palette {
    static let oledBackground = Color(hex: "#09090B")
    static let cardSurface = Color(hex: "#141418")
    static let elevatedSurface = Color(hex: "#1B1B22")
    static let borderSubtle = Color.white.opacity(0.09)
    static let emptyDot = Color(hex: "#23232B")

    static let swatches: [String] = [
        "#A78BFA", "#818CF8", "#60A5FA", "#38BDF8",
        "#34D399", "#A3E635", "#FACC15", "#FBBF24",
        "#FB923C", "#F87171", "#F472B6", "#E879F9"
    ]

    static let icons: [String] = [
        "book.fill", "figure.run", "dumbbell.fill", "sparkles",
        "pencil.line", "brain.head.profile", "drop.fill", "moon.stars.fill",
        "flame.fill", "heart.fill", "target", "checkmark.seal.fill"
    ]
}

struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        self.state = seed
    }

    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

enum DefaultData {
    static func defaultWins() -> [WinItem] {
        [
            WinItem(
                id: "win-mental",
                pillar: .mental,
                titleEN: "Mental Win",
                titleVI: "Chiến thắng Trí tuệ",
                subtitleEN: "Read 20 pages of deep non-fiction",
                subtitleVI: "Đọc 20 trang sách sâu / học tập trung",
                customTitle: nil,
                customSubtitle: nil,
                iconName: "book.fill",
                colorHex: "#A78BFA",
                trackingMode: .yesNo,
                targetValue: 1,
                unit: ""
            ),
            WinItem(
                id: "win-physical",
                pillar: .physical,
                titleEN: "Physical Win",
                titleVI: "Chiến thắng Thể chất",
                subtitleEN: "45 min workout or 8,000 steps",
                subtitleVI: "Tập 45 phút hoặc đi bộ 8.000 bước",
                customTitle: nil,
                customSubtitle: nil,
                iconName: "dumbbell.fill",
                colorHex: "#A3E635",
                trackingMode: .count,
                targetValue: 4,
                unit: "sets"
            ),
            WinItem(
                id: "win-spiritual",
                pillar: .spiritual,
                titleEN: "Spiritual Win",
                titleVI: "Chiến thắng Tinh thần",
                subtitleEN: "10 min meditation & gratitude",
                subtitleVI: "10 phút thiền & viết biết ơn",
                customTitle: nil,
                customSubtitle: nil,
                iconName: "sparkles",
                colorHex: "#34D399",
                trackingMode: .yesNo,
                targetValue: 1,
                unit: ""
            ),
            WinItem(
                id: "win-accountability",
                pillar: .accountability,
                titleEN: "Accountability Win",
                titleVI: "Tổng kết Trách nhiệm",
                subtitleEN: "Honest evening review & tomorrow's plan",
                subtitleVI: "Nhìn lại trung thực cuối ngày & kế hoạch mai",
                customTitle: nil,
                customSubtitle: nil,
                iconName: "pencil.line",
                colorHex: "#FBBF24",
                trackingMode: .yesNo,
                targetValue: 1,
                unit: ""
            )
        ]
    }

    static func seededState(lang: AppLanguage = .vi) -> AppState {
        let wins = defaultWins()
        var entries: [String: [String: Double]] = [:]
        var rng = SeededGenerator(seed: 42026)

        let today = Date()
        for offset in 1...126 {
            let date = DateKey.daysAgo(offset, from: today)
            let key = DateKey.string(from: date)
            var dayMap: [String: Double] = [:]
            for win in wins {
                let roll = Double(rng.next() % 100) / 100.0
                if offset <= 3 {
                    // Recent streak looks encouraging
                    if roll < 0.82 {
                        dayMap[win.id] = win.targetValue
                    } else if win.trackingMode != .yesNo {
                        dayMap[win.id] = max(1, floor(win.targetValue * 0.5))
                    }
                } else {
                    if roll < 0.72 {
                        dayMap[win.id] = win.targetValue
                    } else if win.trackingMode != .yesNo && roll < 0.84 {
                        dayMap[win.id] = max(1, floor(win.targetValue * 0.5))
                    }
                }
            }
            entries[key] = dayMap
        }

        // Seed today with 2/4 done so user can immediately tap to complete 4/4
        let todayKey = DateKey.todayString()
        entries[todayKey] = [
            "win-mental": 1,
            "win-physical": 2,
            "win-spiritual": 1
        ]

        var reflections: [String: DailyReflection] = [:]
        let samples: [(Int, String, String, String, Int)] = [
            (1, "Hoàn thành khối deep work trước 11h30", "Đọc xong 25 trang sách và chạy đủ 5km dù trời hơi mưa.", "Lướt mạng 20 phút buổi chiều — mai để điện thoại ngoài phòng.", 4),
            (2, "Giữ nhịp kỷ luật nhẹ nhàng nhưng đều", "Thiền sáng rất tỉnh táo, hoàn thành trọn 4/4 Wins.", "Ngủ hơi trễ sau 23h30.", 5),
            (3, "Tập trung 1 việc khó nhất vào đầu ngày", "Giải quyết xong task khó tồn đọng từ tuần trước.", "Bỏ lỡ hiệp tập cuối vì họp kéo dài.", 4),
            (5, "Ưu tiên sức khỏe & giấc ngủ", "Đi bộ ngoài trời 40 phút giúp đầu óc thoáng hẳn.", "Chưa viết kế hoạch ngày hôm sau trước khi ngủ.", 3)
        ]

        for (daysBack, intention, well, blocker, rating) in samples {
            let key = DateKey.string(from: DateKey.daysAgo(daysBack, from: today))
            reflections[key] = DailyReflection(
                dateKey: key,
                intention: intention,
                wentWell: well,
                gotInTheWay: blocker,
                rating: rating
            )
        }

        return AppState(
            language: lang,
            wins: wins,
            entries: entries,
            reflections: reflections,
            morningIntention: lang == .vi
                ? "Hoàn thành việc quan trọng nhất trước buổi trưa"
                : "Finish my hardest deep work block before noon",
            wallpaperConfig: WallpaperConfig()
        )
    }

    static func emptyFreshState(lang: AppLanguage = .vi) -> AppState {
        AppState(
            language: lang,
            wins: defaultWins(),
            entries: [:],
            reflections: [:],
            morningIntention: lang == .vi
                ? "Bắt đầu ngày mới với 4 chiến thắng nhỏ"
                : "Win the day with 4 focused micro-wins",
            wallpaperConfig: WallpaperConfig()
        )
    }
}
