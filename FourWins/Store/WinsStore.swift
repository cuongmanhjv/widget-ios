import SwiftUI
import UIKit

@MainActor
enum Haptics {
    static func light() {
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()
    }

    static func medium() {
        let gen = UIImpactFeedbackGenerator(style: .medium)
        gen.impactOccurred()
    }

    static func perfectDay() {
        let gen = UINotificationFeedbackGenerator()
        gen.notificationOccurred(.success)
    }
}

@MainActor
final class WinsStore: ObservableObject {
    @Published var state: AppState {
        didSet { persist() }
    }
    @Published var customBackdropImage: UIImage?

    private static var stateFileURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("fourwins_state_v1.json")
    }

    private static var backdropFileURL: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("custom_backdrop.jpg")
    }

    init() {
        let loaded = Self.loadSnapshot()
        self.state = loaded.state
        self.customBackdropImage = loaded.backdrop
    }

    static func loadSnapshot() -> (state: AppState, backdrop: UIImage?) {
        let state: AppState
        if let data = try? Data(contentsOf: stateFileURL),
           let decoded = try? JSONDecoder().decode(AppState.self, from: data) {
            state = decoded
        } else {
            state = DefaultData.seededState(lang: .vi)
        }

        let backdrop: UIImage?
        if let imgData = try? Data(contentsOf: backdropFileURL) {
            backdrop = UIImage(data: imgData)
        } else {
            backdrop = nil
        }

        return (state, backdrop)
    }

    private func persist() {
        do {
            let data = try JSONEncoder().encode(state)
            try data.write(to: Self.stateFileURL, options: [.atomic])
        } catch {
            print("Failed to persist 4Wins state: \(error)")
        }
    }

    var lang: AppLanguage {
        get { state.language }
        set { state.language = newValue }
    }

    var coreWins: [WinItem] {
        Array(state.wins.prefix(4))
    }

    func value(for winId: String, on dateKey: String) -> Double {
        state.entries[dateKey]?[winId] ?? 0
    }

    func isCompleted(win: WinItem, on dateKey: String) -> Bool {
        value(for: win.id, on: dateKey) >= win.targetValue
    }

    func progressRatio(win: WinItem, on dateKey: String) -> Double {
        guard win.targetValue > 0 else { return 0 }
        return min(1.0, max(0.0, value(for: win.id, on: dateKey) / win.targetValue))
    }

    func completedCount(on dateKey: String) -> Int {
        coreWins.filter { isCompleted(win: $0, on: dateKey) }.count
    }

    var todayCompletedCount: Int {
        completedCount(on: DateKey.todayString())
    }

    var isTodayPerfect: Bool {
        !coreWins.isEmpty && todayCompletedCount == coreWins.count
    }

    func toggleOrIncrement(win: WinItem, on dateKey: String = DateKey.todayString()) {
        let wasPerfect = isTodayPerfect
        var dayEntries = state.entries[dateKey] ?? [:]
        let current = dayEntries[win.id] ?? 0

        if win.trackingMode == .yesNo {
            dayEntries[win.id] = current >= 1 ? 0 : 1
        } else {
            if current >= win.targetValue {
                dayEntries[win.id] = 0
            } else {
                dayEntries[win.id] = min(win.targetValue, current + 1)
            }
        }

        state.entries[dateKey] = dayEntries

        if dateKey == DateKey.todayString() && !wasPerfect && isTodayPerfect {
            Haptics.perfectDay()
        } else {
            Haptics.medium()
        }
    }

    func toggleBinary(win: WinItem, on dateKey: String) {
        var dayEntries = state.entries[dateKey] ?? [:]
        let current = dayEntries[win.id] ?? 0
        dayEntries[win.id] = current >= win.targetValue ? 0 : win.targetValue
        state.entries[dateKey] = dayEntries
        Haptics.light()
    }

    func currentStreak(for win: WinItem) -> Int {
        let today = Date()
        var streak = 0
        let todayKey = DateKey.string(from: today)
        let startOffset = isCompleted(win: win, on: todayKey) ? 0 : 1

        for offset in startOffset...365 {
            let key = DateKey.string(from: DateKey.daysAgo(offset, from: today))
            if isCompleted(win: win, on: key) {
                streak += 1
            } else {
                break
            }
        }
        return streak
    }

    func bestStreak(for win: WinItem) -> Int {
        let today = Date()
        var best = 0
        var running = 0
        for offset in stride(from: 180, through: 0, by: -1) {
            let key = DateKey.string(from: DateKey.daysAgo(offset, from: today))
            if isCompleted(win: win, on: key) {
                running += 1
                best = max(best, running)
            } else {
                running = 0
            }
        }
        return best
    }

    func saveTodayReflection(wentWell: String, gotInTheWay: String, rating: Int, markAccountabilityDone: Bool) {
        let todayKey = DateKey.todayString()
        state.reflections[todayKey] = DailyReflection(
            dateKey: todayKey,
            intention: state.morningIntention,
            wentWell: wentWell.trimmingCharacters(in: .whitespacesAndNewlines),
            gotInTheWay: gotInTheWay.trimmingCharacters(in: .whitespacesAndNewlines),
            rating: rating
        )
        if markAccountabilityDone, let accWin = state.wins.first(where: { $0.pillar == .accountability }) {
            var dayEntries = state.entries[todayKey] ?? [:]
            dayEntries[accWin.id] = accWin.targetValue
            state.entries[todayKey] = dayEntries
        }
        if isTodayPerfect {
            Haptics.perfectDay()
        } else {
            Haptics.medium()
        }
    }

    func updateWin(_ updated: WinItem) {
        if let idx = state.wins.firstIndex(where: { $0.id == updated.id }) {
            state.wins[idx] = updated
        }
    }

    func addCustomWin(_ item: WinItem) {
        guard state.wins.count < 6 else { return }
        state.wins.append(item)
    }

    func deleteCustomWin(_ id: String) {
        state.wins.removeAll { $0.id == id && $0.pillar == .custom }
    }

    func setCustomBackdrop(data: Data) {
        guard let uiImage = UIImage(data: data),
              let compressed = uiImage.jpegData(compressionQuality: 0.88) else { return }
        try? compressed.write(to: Self.backdropFileURL, options: [.atomic])
        self.customBackdropImage = UIImage(data: compressed)
        state.wallpaperConfig.backdrop = .customPhoto
    }

    func clearCustomBackdrop() {
        try? FileManager.default.removeItem(at: Self.backdropFileURL)
        self.customBackdropImage = nil
        if state.wallpaperConfig.backdrop == .customPhoto {
            state.wallpaperConfig.backdrop = .deepMountain
        }
    }

    func resetToFreshStart() {
        let currentLang = state.language
        state = DefaultData.emptyFreshState(lang: currentLang)
        Haptics.medium()
    }

    func reseedDemoData() {
        let currentLang = state.language
        state = DefaultData.seededState(lang: currentLang)
        Haptics.medium()
    }

    var sortedReflections: [DailyReflection] {
        state.reflections.values.sorted { $0.dateKey > $1.dateKey }
    }

    nonisolated static func yearProgressStats(for date: Date = Date()) -> (year: Int, percent: Int, daysLeft: Int, currentMonth: Int, monthFraction: Double) {
        let cal = Calendar.current
        let year = cal.component(.year, from: date)
        let dayOfYear = cal.ordinality(of: .day, in: .year, for: date) ?? 1
        let totalDays = cal.range(of: .day, in: .year, for: date)?.count ?? 365
        let percent = Int(round((Double(dayOfYear) / Double(totalDays)) * 100.0))
        let daysLeft = max(0, totalDays - dayOfYear)

        let month = cal.component(.month, from: date)
        let dayOfMonth = cal.component(.day, from: date)
        let daysInMonth = cal.range(of: .day, in: .month, for: date)?.count ?? 30
        let monthFraction = min(1.0, Double(dayOfMonth) / Double(daysInMonth))

        return (year, percent, daysLeft, month, monthFraction)
    }
}
