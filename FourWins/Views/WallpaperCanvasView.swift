import SwiftUI
import UIKit

/// Fixed 393x852 logical coordinate canvas used identically for BOTH:
/// 1) Live preview in LockScreenStudioView (scaled cleanly)
/// 2) 1179x2556 (@3x) crisp PNG export via ImageRenderer & Apple Shortcuts AppIntent
struct WallpaperCanvasView: View {
    let state: AppState
    let customBackdrop: UIImage?
    let isExport: Bool

    private let canvasW: CGFloat = 393
    private let canvasH: CGFloat = 852

    private var config: WallpaperConfig { state.wallpaperConfig }
    private var lang: AppLanguage { state.language }
    private var coreWins: [WinItem] { Array(state.wins.prefix(4)) }

    var body: some View {
        ZStack(alignment: .top) {
            backdropLayer

            Color.black.opacity(config.backgroundDimmer)

            // Dashboard stack positioned below the iOS Lock Screen clock safe zone
            VStack(spacing: 11) {
                switch config.preset {
                case .yearProgress:
                    yearProgressPreset
                case .dotHeatmap:
                    dotHeatmapPreset
                case .focusCalendar:
                    focusCalendarPreset
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, canvasH * config.safeZoneTopPercent)
        }
        .frame(width: canvasW, height: canvasH, alignment: .top)
        .clipped()
    }

    @ViewBuilder
    private var backdropLayer: some View {
        switch config.backdrop {
        case .customPhoto:
            if let img = customBackdrop {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(width: canvasW, height: canvasH)
                    .clipped()
            } else {
                deepMountainBackdrop
            }
        case .deepMountain:
            deepMountainBackdrop
        case .obsidianMesh:
            ZStack {
                Color(hex: "#08080D")
                RadialGradient(
                    colors: [Color(hex: "#6D28D9").opacity(0.42), .clear],
                    center: UnitPoint(x: 0.2, y: 0.22),
                    startRadius: 10,
                    endRadius: 300
                )
                RadialGradient(
                    colors: [Color(hex: "#059669").opacity(0.32), .clear],
                    center: UnitPoint(x: 0.85, y: 0.72),
                    startRadius: 10,
                    endRadius: 320
                )
            }
        case .midnightOcean:
            LinearGradient(
                colors: [Color(hex: "#06111D"), Color(hex: "#0B2438"), Color(hex: "#07131E")],
                startPoint: .top,
                endPoint: .bottom
            )
        case .pureOLED:
            Color(hex: "#050507")
        }
    }

    private var deepMountainBackdrop: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#090D16"), Color(hex: "#121B2B"), Color(hex: "#0A0E17")],
                startPoint: .top,
                endPoint: .bottom
            )

            // Subtle night sky glow
            RadialGradient(
                colors: [Color(hex: "#3B82F6").opacity(0.18), .clear],
                center: UnitPoint(x: 0.5, y: 0.28),
                startRadius: 10,
                endRadius: 280
            )

            // Minimalist dark mountain silhouette at bottom
            VStack {
                Spacer()
                MountainSilhouette()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#1A2438"), Color(hex: "#07090F")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: 220)
            }
        }
    }

    // MARK: - Preset 1: 4 Wins + Year Progress
    private var yearProgressPreset: some View {
        VStack(spacing: 11) {
            if config.showYearProgress {
                yearProgressCard
            }
            fourWinsCard
            if config.showDailyIntention {
                intentionCard
            }
        }
    }

    // MARK: - Preset 2: 4 Wins + Unified Dot Heatmap
    private var dotHeatmapPreset: some View {
        VStack(spacing: 11) {
            fourWinsCard
            unifiedHeatmapCard
            if config.showDailyIntention {
                intentionCard
            }
        }
    }

    // MARK: - Preset 3: Minimalist Focus & Calendar
    private var focusCalendarPreset: some View {
        VStack(spacing: 11) {
            if config.showDailyIntention {
                intentionCard
            }
            focusCalendarCard
        }
    }

    // MARK: - Cards

    private var yearProgressCard: some View {
        let stats = WinsStore.yearProgressStats()
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(stats.year)")
                    .font(.system(size: 16, weight: .bold).monospacedDigit())
                    .foregroundStyle(.white)
                Spacer()
                Text("\(stats.percent)%")
                    .font(.system(size: 16, weight: .bold).monospacedDigit())
                    .foregroundStyle(.white.opacity(0.9))
            }

            HStack(spacing: 6) {
                ForEach(1...12, id: \.self) { month in
                    VStack(spacing: 4) {
                        ZStack(alignment: .bottom) {
                            Capsule()
                                .fill(Color.white.opacity(0.14))
                                .frame(height: 36)

                            if month < stats.currentMonth {
                                Capsule()
                                    .fill(Color.white.opacity(0.88))
                                    .frame(height: 36)
                            } else if month == stats.currentMonth {
                                Capsule()
                                    .fill(accentOrMono(Color(hex: "#A78BFA")))
                                    .frame(height: max(8, 36 * stats.monthFraction))
                            }
                        }
                        Text("\(month)")
                            .font(.system(size: 8, weight: .semibold).monospacedDigit())
                            .foregroundStyle(.white.opacity(month == stats.currentMonth ? 0.95 : 0.4))
                    }
                }
            }

            HStack {
                Text(lang == .vi ? "\(stats.percent)% năm đã trôi qua" : "\(stats.percent)% of year elapsed")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.white.opacity(0.55))
                Spacer()
                Text(lang == .vi ? "còn \(stats.daysLeft) ngày" : "\(stats.daysLeft) days left")
                    .font(.system(size: 10, weight: .semibold).monospacedDigit())
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
        .padding(14)
        .background(cardFill, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.12), lineWidth: 1))
    }

    private var fourWinsCard: some View {
        let todayKey = DateKey.todayString()
        let doneCount = completedCount(on: todayKey)

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(lang == .vi ? "4 CHIẾN THẮNG HÔM NAY" : "4 DAILY WINS")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.0)
                    .foregroundStyle(.white.opacity(0.6))
                Spacer()
                Text("\(doneCount)/\(coreWins.count)")
                    .font(.system(size: 11, weight: .bold).monospacedDigit())
                    .foregroundStyle(doneCount == coreWins.count ? accentOrMono(Color(hex: "#34D399")) : .white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.white.opacity(0.1), in: Capsule())
            }

            if config.cardsLayout == .twoByTwo {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                    ForEach(coreWins) { win in
                        winGridCell(win: win, dateKey: todayKey)
                    }
                }
            } else {
                VStack(spacing: 8) {
                    ForEach(coreWins) { win in
                        winRowCell(win: win, dateKey: todayKey)
                    }
                }
            }
        }
        .padding(14)
        .background(cardFill, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.12), lineWidth: 1))
    }

    private func winRowCell(win: WinItem, dateKey: String) -> some View {
        let done = isCompleted(win: win, on: dateKey)
        let color = accentOrMono(win.accentColor)

        return HStack(spacing: 10) {
            Image(systemName: win.iconName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 26, height: 26)
                .background(color.opacity(0.18), in: RoundedRectangle(cornerRadius: 7, style: .continuous))

            VStack(alignment: .leading, spacing: 1) {
                Text(win.displayTitle(lang))
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(done ? 0.95 : 0.85))
                    .lineLimit(1)
                if config.showSubtitles {
                    Text(win.displaySubtitle(lang))
                        .font(.system(size: 10))
                        .foregroundStyle(.white.opacity(0.55))
                        .lineLimit(1)
                }
            }

            Spacer(minLength: 4)

            Image(systemName: done ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(done ? color : .white.opacity(0.3))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(Color.white.opacity(done ? 0.08 : 0.04), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func winGridCell(win: WinItem, dateKey: String) -> some View {
        let done = isCompleted(win: win, on: dateKey)
        let color = accentOrMono(win.accentColor)

        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: win.iconName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(color)
                Spacer()
                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(done ? color : .white.opacity(0.3))
            }

            Text(win.shortPillarLabel(lang))
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.white)
                .lineLimit(1)

            if config.showSubtitles {
                Text(win.displaySubtitle(lang))
                    .font(.system(size: 9.5))
                    .foregroundStyle(.white.opacity(0.58))
                    .lineLimit(2)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            done ? color.opacity(0.16) : Color.white.opacity(0.05),
            in: RoundedRectangle(cornerRadius: 14, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(done ? color.opacity(0.45) : Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private var unifiedHeatmapCard: some View {
        let today = Date()
        let cal = Calendar.current
        let todayRow = (cal.component(.weekday, from: today) + 5) % 7
        let cols = 16
        let mainColor = accentOrMono(Color(hex: "#34D399"))

        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(lang == .vi ? "NHỊP KỶ LUẬT 16 TUẦN" : "16-WEEK DISCIPLINE HEATMAP")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.8)
                    .foregroundStyle(.white.opacity(0.58))
                Spacer()
                Text("0/4 → 4/4")
                    .font(.system(size: 9.5, weight: .semibold).monospacedDigit())
                    .foregroundStyle(.white.opacity(0.5))
            }

            HStack(spacing: 4) {
                ForEach(0..<cols, id: \.self) { col in
                    VStack(spacing: 4) {
                        ForEach(0..<7, id: \.self) { row in
                            let daysBack = ((cols - 1) - col) * 7 + (todayRow - row)
                            if daysBack < 0 {
                                Color.clear.frame(width: 15, height: 15)
                            } else {
                                let key = DateKey.string(from: DateKey.daysAgo(daysBack, from: today))
                                let count = completedCount(on: key)
                                let fill: Color = {
                                    switch count {
                                    case 0: return Color.white.opacity(0.09)
                                    case 1: return mainColor.opacity(0.28)
                                    case 2: return mainColor.opacity(0.50)
                                    case 3: return mainColor.opacity(0.74)
                                    default: return mainColor
                                    }
                                }()

                                RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                                    .fill(fill)
                                    .frame(width: 15, height: 15)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                                            .stroke(daysBack == 0 ? Color.white : Color.clear, lineWidth: 1.2)
                                    )
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(14)
        .background(cardFill, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color.white.opacity(0.12), lineWidth: 1))
    }

    private var focusCalendarCard: some View {
        let today = Date()
        let todayKey = DateKey.todayString()
        let cal = Calendar.current
        let monthStart = cal.date(from: cal.dateComponents([.year, .month], from: today)) ?? today
        let daysInMonth = cal.range(of: .day, in: .month, for: monthStart)?.count ?? 30
        let firstWeekday = (cal.component(.weekday, from: monthStart) + 5) % 7
        let headers = lang == .vi ? ["T2", "T3", "T4", "T5", "T6", "T7", "CN"] : ["M", "T", "W", "T", "F", "S", "S"]

        return VStack(spacing: 12) {
            // 4 Pillar status chips
            HStack(spacing: 6) {
                ForEach(coreWins) { win in
                    let done = isCompleted(win: win, on: todayKey)
                    let color = accentOrMono(win.accentColor)
                    VStack(spacing: 4) {
                        Image(systemName: done ? "checkmark" : win.iconName)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(done ? Color(hex: "#09090B") : color)
                        Text(win.shortPillarLabel(lang))
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundStyle(done ? Color(hex: "#09090B") : .white.opacity(0.85))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        done ? color : Color.white.opacity(0.07),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                    )
                }
            }

            // Weekday header + mini month circles
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 6) {
                ForEach(headers, id: \.self) { h in
                    Text(h)
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white.opacity(0.45))
                }

                ForEach(0..<firstWeekday, id: \.self) { _ in
                    Color.clear.frame(height: 24)
                }

                ForEach(1...daysInMonth, id: \.self) { day in
                    let date = cal.date(byAdding: .day, value: day - 1, to: monthStart) ?? monthStart
                    let key = DateKey.string(from: date)
                    let count = completedCount(on: key)
                    let isToday = cal.isDateInToday(date)

                    let circleColor: Color = {
                        if count >= 4 { return accentOrMono(Color(hex: "#34D399")) }
                        if count >= 2 { return accentOrMono(Color(hex: "#A78BFA")).opacity(0.75) }
                        if count == 1 { return Color.white.opacity(0.18) }
                        return Color.clear
                    }()

                    Text("\(day)")
                        .font(.system(size: 10.5, weight: (count >= 2 || isToday) ? .bold : .medium).monospacedDigit())
                        .foregroundStyle(count >= 4 ? Color(hex: "#09090B") : .white.opacity(date > today ? 0.3 : 0.9))
                        .frame(width: 24, height: 24)
                        .background(circleColor, in: Circle())
                        .overlay(
                            Circle()
                                .stroke(isToday ? Color.white : Color.clear, lineWidth: 1.4)
                        )
                }
            }
        }
        .padding(14)
        .background(cardFill, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color.white.opacity(0.13), lineWidth: 1))
    }

    private var intentionCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(lang == .vi ? "TIÊU ĐIỂM HÔM NAY" : "DAILY INTENTION")
                .font(.system(size: 9.5, weight: .bold))
                .tracking(1.0)
                .foregroundStyle(accentOrMono(Color(hex: "#A78BFA")))
            Text(state.morningIntention)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white.opacity(0.95))
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(cardFill, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.12), lineWidth: 1))
    }

    // MARK: - Helpers

    private var cardFill: Color {
        Color(hex: "#101116").opacity(config.cardOpacity)
    }

    private func accentOrMono(_ color: Color) -> Color {
        config.colorMode == .pillarAccents ? color : Color.white.opacity(0.9)
    }

    private func isCompleted(win: WinItem, on dateKey: String) -> Bool {
        let val = state.entries[dateKey]?[win.id] ?? 0
        return val >= win.targetValue
    }

    private func completedCount(on dateKey: String) -> Int {
        coreWins.filter { isCompleted(win: $0, on: dateKey) }.count
    }
}

struct MountainSilhouette: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: rect.height))
        p.addLine(to: CGPoint(x: 0, y: rect.height * 0.58))
        p.addLine(to: CGPoint(x: rect.width * 0.24, y: rect.height * 0.26))
        p.addLine(to: CGPoint(x: rect.width * 0.44, y: rect.height * 0.46))
        p.addLine(to: CGPoint(x: rect.width * 0.72, y: rect.height * 0.14))
        p.addLine(to: CGPoint(x: rect.width, y: rect.height * 0.48))
        p.addLine(to: CGPoint(x: rect.width, y: rect.height))
        p.closeSubpath()
        return p
    }
}
