import SwiftUI

enum TodayViewMode: Int, CaseIterable {
    case heatmapCards = 0
    case fiveDayMatrix = 1
    case journal = 2
}

struct TodayView: View {
    @EnvironmentObject private var store: WinsStore

    @State private var viewMode: TodayViewMode = .heatmapCards
    @State private var detailWin: WinItem?
    @State private var editingWin: WinItem?
    @State private var showAddWin: Bool = false
    @State private var showSettings: Bool = false
    @State private var isEditingIntention: Bool = false
    @State private var intentionDraft: String = ""

    // Journal fields
    @State private var wentWellDraft: String = ""
    @State private var gotInTheWayDraft: String = ""
    @State private var ratingDraft: Int = 4
    @State private var toastMessage: String?

    var body: some View {
        ZStack(alignment: .bottom) {
            Palette.oledBackground.ignoresSafeArea()

            VStack(spacing: 0) {
                headerBar
                mainScrollContent
            }

            bottomScrimAndSwitcher
        }
        .overlay(alignment: .top) {
            if let message = toastMessage {
                Text(message)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(Color(hex: "#1E1E28"), in: Capsule())
                    .overlay(Capsule().stroke(Color(hex: "#34D399").opacity(0.6), lineWidth: 1))
                    .shadow(color: .black.opacity(0.45), radius: 12, y: 4)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .onAppear { loadTodayJournalDraft() }
        .sheet(item: $detailWin) { win in
            WinDetailSheet(win: win, onEdit: {
                detailWin = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    editingWin = win
                }
            })
            .environmentObject(store)
        }
        .sheet(item: $editingWin) { win in
            EditWinSheet(existingWin: win)
                .environmentObject(store)
        }
        .sheet(isPresented: $showAddWin) {
            EditWinSheet(existingWin: nil)
                .environmentObject(store)
        }
        .sheet(isPresented: $showSettings) {
            SettingsSheet()
                .environmentObject(store)
        }
    }

    private var headerBar: some View {
        HStack(spacing: 10) {
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
                    .frame(width: 36, height: 36)
                    .background(Palette.cardSurface, in: Circle())
                    .overlay(Circle().stroke(Palette.borderSubtle, lineWidth: 1))
            }

            VStack(alignment: .leading, spacing: 1) {
                Text(DateKey.headerDate(for: Date(), lang: store.lang))
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.white.opacity(0.55))
                HStack(spacing: 6) {
                    Text("4Wins")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.white)
                    Text("\(store.todayCompletedCount)/\(store.coreWins.count)")
                        .font(.caption.weight(.bold).monospacedDigit())
                        .foregroundStyle(store.isTodayPerfect ? Color(hex: "#09090B") : Color(hex: "#A78BFA"))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(
                            store.isTodayPerfect ? Color(hex: "#34D399") : Color(hex: "#A78BFA").opacity(0.18),
                            in: Capsule()
                        )
                }
            }

            Spacer()

            Button {
                store.lang = store.lang == .vi ? .en : .vi
                Haptics.light()
            } label: {
                Text(store.lang == .vi ? "VI" : "EN")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Palette.cardSurface, in: Capsule())
                    .overlay(Capsule().stroke(Palette.borderSubtle, lineWidth: 1))
            }

            Button {
                showAddWin = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(Color(hex: "#8B5CF6"), in: Circle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 12)
    }

    private var mainScrollContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                morningIntentionCard

                if store.isTodayPerfect {
                    perfectDayBanner
                }

                switch viewMode {
                case .heatmapCards:
                    heatmapCardsList
                case .fiveDayMatrix:
                    fiveDayMatrixCard
                case .journal:
                    journalContent
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .padding(.bottom, 104)
        }
    }

    private var morningIntentionCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label(
                    store.lang == .vi ? "MỤC TIÊU HÔM NAY" : "MORNING INTENTION",
                    systemImage: "scope"
                )
                .font(.caption2.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(Color(hex: "#A78BFA"))

                Spacer()

                Button {
                    if isEditingIntention {
                        let trimmed = intentionDraft.trimmingCharacters(in: .whitespacesAndNewlines)
                        if !trimmed.isEmpty {
                            store.state.morningIntention = trimmed
                        }
                        isEditingIntention = false
                        Haptics.light()
                    } else {
                        intentionDraft = store.state.morningIntention
                        isEditingIntention = true
                    }
                } label: {
                    Text(isEditingIntention ? (store.lang == .vi ? "Xong" : "Done") : (store.lang == .vi ? "Sửa" : "Edit"))
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.65))
                }
            }

            if isEditingIntention {
                TextField(
                    store.lang == .vi ? "Nhập tiêu điểm ngày hôm nay..." : "Enter today's focus...",
                    text: $intentionDraft,
                    axis: .vertical
                )
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)
                .lineLimit(1...3)
            } else {
                Text(store.state.morningIntention)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.92))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .background(Palette.cardSurface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Palette.borderSubtle, lineWidth: 1))
    }

    private var perfectDayBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "sparkles")
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color(hex: "#34D399"))
            VStack(alignment: .leading, spacing: 2) {
                Text(store.lang == .vi ? "Ngày Hoàn Hảo — 4/4 Wins" : "Perfect Day — 4/4 Wins")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Color(hex: "#34D399"))
                Text(store.lang == .vi ? "Cả 4 trụ cột hôm nay đã hoàn thành trọn vẹn." : "All four pillars locked in today.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.72))
            }
            Spacer()
        }
        .padding(14)
        .background(
            LinearGradient(
                colors: [Color(hex: "#34D399").opacity(0.18), Color(hex: "#141418")],
                startPoint: .leading,
                endPoint: .trailing
            ),
            in: RoundedRectangle(cornerRadius: 18, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color(hex: "#34D399").opacity(0.45), lineWidth: 1)
        )
    }

    private var heatmapCardsList: some View {
        VStack(spacing: 14) {
            ForEach(store.state.wins) { win in
                WinHeatmapCard(
                    win: win,
                    onTapAction: {
                        store.toggleOrIncrement(win: win)
                    },
                    onOpenDetail: {
                        detailWin = win
                    }
                )
            }
        }
    }

    private var fiveDayMatrixCard: some View {
        let dates: [Date] = (0..<5).reversed().map { DateKey.daysAgo($0) }
        let startLabel = DateKey.headerDate(for: dates.first ?? Date(), lang: store.lang)
        let endLabel = DateKey.headerDate(for: dates.last ?? Date(), lang: store.lang)

        return VStack(spacing: 14) {
            HStack {
                Text(store.lang == .vi ? "5 ngày gần nhất" : "Last 5 days")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Palette.elevatedSurface, in: Capsule())
                Spacer()
                Text("\(startLabel) – \(endLabel)")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.white.opacity(0.55))
            }

            // Column day headers
            HStack(spacing: 8) {
                Text(store.lang == .vi ? "\(store.state.wins.count) MỤC TIÊU" : "\(store.state.wins.count) WINS")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white.opacity(0.45))
                Spacer()
                HStack(spacing: 8) {
                    ForEach(dates, id: \.self) { date in
                        let isToday = Calendar.current.isDateInToday(date)
                        VStack(spacing: 2) {
                            Text(DateKey.shortDayLabel(for: date, lang: store.lang))
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(.white.opacity(isToday ? 0.95 : 0.45))
                            Text("\(Calendar.current.component(.day, from: date))")
                                .font(.system(size: 12, weight: isToday ? .bold : .medium).monospacedDigit())
                                .foregroundStyle(.white.opacity(isToday ? 1.0 : 0.6))
                        }
                        .frame(width: 34)
                    }
                }
            }
            .padding(.bottom, 2)

            ForEach(store.state.wins) { win in
                HStack(spacing: 10) {
                    Button {
                        detailWin = win
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: win.iconName)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(win.accentColor)
                                .frame(width: 28, height: 28)
                                .background(win.accentColor.opacity(0.16), in: RoundedRectangle(cornerRadius: 8, style: .continuous))

                            Text(win.displayTitle(store.lang))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.white.opacity(0.92))
                                .lineLimit(1)
                        }
                    }

                    Spacer(minLength: 4)

                    HStack(spacing: 8) {
                        ForEach(dates, id: \.self) { date in
                            let key = DateKey.string(from: date)
                            let ratio = store.progressRatio(win: win, on: key)
                            let done = store.isCompleted(win: win, on: key)
                            let isToday = Calendar.current.isDateInToday(date)

                            Button {
                                store.toggleOrIncrement(win: win, on: key)
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                                        .fill(done ? win.accentColor : Palette.emptyDot)
                                        .frame(width: 34, height: 34)

                                    if !done && ratio > 0 {
                                        Circle()
                                            .stroke(win.accentColor.opacity(0.25), lineWidth: 3)
                                            .frame(width: 20, height: 20)
                                        Circle()
                                            .trim(from: 0, to: ratio)
                                            .stroke(win.accentColor, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                                            .rotationEffect(.degrees(-90))
                                            .frame(width: 20, height: 20)
                                    }

                                    if isToday && !done {
                                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                                            .stroke(Color.white.opacity(0.55), lineWidth: 1.5)
                                            .frame(width: 34, height: 34)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.vertical, 4)

                if win.id != store.state.wins.last?.id {
                    Divider().overlay(Color.white.opacity(0.06))
                }
            }
        }
        .padding(16)
        .background(Palette.cardSurface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Palette.borderSubtle, lineWidth: 1))
    }

    private var journalContent: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "pencil.and.outline")
                        .foregroundStyle(Color(hex: "#FBBF24"))
                    Text(store.lang == .vi ? "Tổng kết Trách nhiệm hôm nay" : "Today's Accountability Check-in")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)
                    Spacer()
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(store.lang == .vi ? "Hôm nay điều gì đã làm tốt?" : "What went well today?")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.65))
                    TextField(
                        store.lang == .vi ? "Ghi ngắn 1–2 ý bạn tự hào hôm nay..." : "1–2 wins you're proud of today...",
                        text: $wentWellDraft,
                        axis: .vertical
                    )
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .lineLimit(2...4)
                    .padding(10)
                    .background(Palette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(store.lang == .vi ? "Điều gì cản trở / chỉnh 1% cho ngày mai?" : "What got in the way / 1% tweak for tomorrow?")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.65))
                    TextField(
                        store.lang == .vi ? "Một điều nhỏ cần sửa vào ngày mai..." : "One small adjustment for tomorrow...",
                        text: $gotInTheWayDraft,
                        axis: .vertical
                    )
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .lineLimit(2...4)
                    .padding(10)
                    .background(Palette.elevatedSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                HStack {
                    Text(store.lang == .vi ? "Mức độ kỷ luật" : "Discipline rating")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.65))
                    Spacer()
                    HStack(spacing: 8) {
                        ForEach(1...5, id: \.self) { level in
                            Button {
                                ratingDraft = level
                                Haptics.light()
                            } label: {
                                Circle()
                                    .fill(level <= ratingDraft ? Color(hex: "#FBBF24") : Palette.emptyDot)
                                    .frame(width: 22, height: 22)
                                    .overlay(
                                        Text("\(level)")
                                            .font(.caption2.weight(.bold))
                                            .foregroundStyle(level <= ratingDraft ? Color(hex: "#09090B") : .white.opacity(0.45))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                Button {
                    store.saveTodayReflection(
                        wentWell: wentWellDraft,
                        gotInTheWay: gotInTheWayDraft,
                        rating: ratingDraft,
                        markAccountabilityDone: true
                    )
                    showToast(store.lang == .vi ? "Đã lưu & hoàn thành Accountability Win" : "Saved & Completed Accountability Win")
                } label: {
                    Text(store.lang == .vi ? "Lưu & Hoàn thành Trách nhiệm" : "Save & Complete Accountability Win")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color(hex: "#09090B"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color(hex: "#FBBF24"), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
            .padding(16)
            .background(Palette.cardSurface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Color(hex: "#FBBF24").opacity(0.25), lineWidth: 1))

            VStack(alignment: .leading, spacing: 10) {
                Text(store.lang == .vi ? "Dòng thời gian ghi chép" : "Reflection Timeline")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white.opacity(0.55))
                    .padding(.horizontal, 4)

                if store.sortedReflections.isEmpty {
                    Text(store.lang == .vi ? "Chưa có ghi chép nào." : "No reflections yet.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.5))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(24)
                        .background(Palette.cardSurface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                } else {
                    ForEach(store.sortedReflections) { ref in
                        let dynamicCount = store.completedCount(on: ref.dateKey)
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(ref.dateKey == DateKey.todayString()
                                     ? (store.lang == .vi ? "Hôm nay · \(ref.dateKey)" : "Today · \(ref.dateKey)")
                                     : ref.dateKey)
                                    .font(.caption.weight(.bold).monospacedDigit())
                                    .foregroundStyle(.white.opacity(0.85))
                                Spacer()
                                Text("\(dynamicCount)/\(store.coreWins.count)")
                                    .font(.caption2.weight(.bold).monospacedDigit())
                                    .foregroundStyle(dynamicCount == store.coreWins.count ? Color(hex: "#34D399") : Color(hex: "#A78BFA"))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Palette.elevatedSurface, in: Capsule())
                            }

                            if !ref.wentWell.isEmpty {
                                Text("✓ \(ref.wentWell)")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.9))
                            }
                            if !ref.gotInTheWay.isEmpty {
                                Text("→ \(ref.gotInTheWay)")
                                    .font(.caption)
                                    .foregroundStyle(.white.opacity(0.62))
                            }
                        }
                        .padding(14)
                        .background(Palette.cardSurface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Palette.borderSubtle, lineWidth: 1))
                    }
                }
            }
        }
    }

    private var bottomScrimAndSwitcher: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [Palette.oledBackground.opacity(0), Palette.oledBackground.opacity(0.92)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 86)
            .allowsHitTesting(false)

            HStack(spacing: 6) {
                pillButton(mode: .heatmapCards, icon: "square.grid.2x2", label: store.lang == .vi ? "Thẻ" : "Cards")
                pillButton(mode: .fiveDayMatrix, icon: "checklist", label: store.lang == .vi ? "5 ngày" : "5 Days")
                pillButton(mode: .journal, icon: "book.closed", label: store.lang == .vi ? "Nhật ký" : "Journal")
            }
            .padding(6)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().stroke(Color.white.opacity(0.14), lineWidth: 1))
            .shadow(color: .black.opacity(0.5), radius: 16, y: 6)
            .padding(.bottom, 12)
        }
    }

    private func pillButton(mode: TodayViewMode, icon: String, label: String) -> some View {
        let active = viewMode == mode
        return Button {
            withAnimation(.spring(response: 0.28, dampingFraction: 0.85)) {
                viewMode = mode
            }
            Haptics.light()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                if active {
                    Text(label)
                        .font(.caption.weight(.semibold))
                }
            }
            .foregroundStyle(active ? .white : .white.opacity(0.6))
            .padding(.horizontal, active ? 14 : 12)
            .padding(.vertical, 9)
            .background(active ? Color.white.opacity(0.16) : Color.clear, in: Capsule())
        }
        .buttonStyle(.plain)
    }

    private func loadTodayJournalDraft() {
        if let todayRef = store.state.reflections[DateKey.todayString()] {
            wentWellDraft = todayRef.wentWell
            gotInTheWayDraft = todayRef.gotInTheWay
            ratingDraft = todayRef.rating
        }
    }

    private func showToast(_ text: String) {
        withAnimation(.easeOut(duration: 0.2)) {
            toastMessage = text
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            withAnimation(.easeIn(duration: 0.2)) {
                toastMessage = nil
            }
        }
    }
}

struct WinHeatmapCard: View {
    @EnvironmentObject private var store: WinsStore
    let win: WinItem
    let onTapAction: () -> Void
    let onOpenDetail: () -> Void

    var body: some View {
        let todayKey = DateKey.todayString()
        let isDone = store.isCompleted(win: win, on: todayKey)
        let ratio = store.progressRatio(win: win, on: todayKey)
        let currentVal = Int(store.value(for: win.id, on: todayKey))
        let targetVal = Int(win.targetValue)
        let streak = store.currentStreak(for: win)

        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Button(action: onOpenDetail) {
                    HStack(spacing: 12) {
                        Image(systemName: win.iconName)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(win.accentColor)
                            .frame(width: 42, height: 42)
                            .background(win.accentColor.opacity(0.16), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                        VStack(alignment: .leading, spacing: 3) {
                            Text(win.displayTitle(store.lang))
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.white)
                                .lineLimit(1)

                            Text(win.displaySubtitle(store.lang))
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.6))
                                .lineLimit(1)

                            HStack(spacing: 8) {
                                Text(store.lang == .vi ? "Chuỗi \(streak) ngày" : "\(streak)d streak")
                                    .font(.caption2.weight(.semibold).monospacedDigit())
                                    .foregroundStyle(.white.opacity(0.45))

                                if win.trackingMode != .yesNo {
                                    Text("· \(currentVal)/\(targetVal) \(win.unit)")
                                        .font(.caption2.weight(.bold).monospacedDigit())
                                        .foregroundStyle(win.accentColor)
                                }
                            }
                        }
                    }
                }
                .buttonStyle(.plain)

                Spacer(minLength: 4)

                Button(action: onTapAction) {
                    ZStack {
                        if isDone {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(win.accentColor)
                                .frame(width: 44, height: 44)
                            Image(systemName: "checkmark")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(Color(hex: "#09090B"))
                        } else if win.trackingMode != .yesNo {
                            Circle()
                                .stroke(win.accentColor.opacity(0.24), lineWidth: 3.5)
                                .frame(width: 42, height: 42)
                            Circle()
                                .trim(from: 0, to: ratio)
                                .stroke(win.accentColor, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                                .frame(width: 42, height: 42)
                            Image(systemName: "plus")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(win.accentColor)
                        } else {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(win.accentColor.opacity(0.14))
                                .frame(width: 44, height: 44)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(win.accentColor.opacity(0.45), lineWidth: 1.5)
                                )
                            Image(systemName: "checkmark")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(win.accentColor.opacity(0.65))
                        }
                    }
                }
                .buttonStyle(.plain)
            }

            HeatmapCanvasView(win: win, weeks: 18)
                .frame(height: 106)
                .contentShape(Rectangle())
                .onTapGesture { onOpenDetail() }
        }
        .padding(14)
        .background(
            ZStack {
                Palette.cardSurface
                RadialGradient(
                    colors: [win.accentColor.opacity(0.14), Color.clear],
                    center: .topLeading,
                    startRadius: 4,
                    endRadius: 210
                )
            }
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(isDone ? win.accentColor.opacity(0.32) : Palette.borderSubtle, lineWidth: 1)
        )
    }
}

struct HeatmapCanvasView: View {
    @EnvironmentObject private var store: WinsStore
    let win: WinItem
    let weeks: Int

    var body: some View {
        let today = Date()
        let cal = Calendar.current
        // Monday = 0 ... Sunday = 6
        let weekday = cal.component(.weekday, from: today)
        let todayRow = (weekday + 5) % 7
        let totalCols = weeks

        Canvas { context, size in
            let rows = 7
            let spacing: CGFloat = 3.5
            let cellW = (size.width - CGFloat(totalCols - 1) * spacing) / CGFloat(totalCols)
            let cellH = (size.height - CGFloat(rows - 1) * spacing) / CGFloat(rows)
            let cellSize = max(4, min(cellW, cellH))
            let totalGridW = CGFloat(totalCols) * cellSize + CGFloat(totalCols - 1) * spacing
            let offsetX = (size.width - totalGridW) / 2
            let radius = max(2, cellSize * 0.28)

            for col in 0..<totalCols {
                for row in 0..<rows {
                    let weeksBack = (totalCols - 1) - col
                    let daysBack = weeksBack * 7 + (todayRow - row)
                    if daysBack < 0 { continue }

                    let cellDate = DateKey.daysAgo(daysBack, from: today)
                    let key = DateKey.string(from: cellDate)
                    let ratio = store.progressRatio(win: win, on: key)

                    let x = offsetX + CGFloat(col) * (cellSize + spacing)
                    let y = CGFloat(row) * (cellSize + spacing)
                    let rect = CGRect(x: x, y: y, width: cellSize, height: cellSize)
                    let path = Path(roundedRect: rect, cornerRadius: radius)

                    let fill: Color
                    if ratio <= 0 {
                        fill = Palette.emptyDot
                    } else if ratio >= 1.0 {
                        fill = win.accentColor
                    } else {
                        fill = win.accentColor.opacity(0.35 + 0.45 * ratio)
                    }

                    context.fill(path, with: .color(fill))

                    if daysBack == 0 {
                        context.stroke(path, with: .color(.white.opacity(0.95)), lineWidth: 1.4)
                    }
                }
            }
        }
    }
}
