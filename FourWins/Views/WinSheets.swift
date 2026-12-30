import SwiftUI

struct WinDetailSheet: View {
    @EnvironmentObject private var store: WinsStore
    @Environment(\.dismiss) private var dismiss

    let win: WinItem
    let onEdit: () -> Void

    @State private var displayedMonth: Date = Date()

    var body: some View {
        let current = store.state.wins.first(where: { $0.id == win.id }) ?? win
        let currentStreak = store.currentStreak(for: current)
        let bestStreak = store.bestStreak(for: current)

        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 14) {
                        Image(systemName: current.iconName)
                            .font(.title2.weight(.semibold))
                            .foregroundStyle(current.accentColor)
                            .frame(width: 52, height: 52)
                            .background(current.accentColor.opacity(0.18), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                        VStack(alignment: .leading, spacing: 4) {
                            Text(current.displayTitle(store.lang))
                                .font(.title3.weight(.bold))
                                .foregroundStyle(.white)
                            Text(current.displaySubtitle(store.lang))
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.6))
                        }
                        Spacer()
                    }

                    // 6-month heatmap
                    VStack(alignment: .leading, spacing: 8) {
                        Text(store.lang == .vi ? "Lịch sử 22 tuần gần nhất" : "Last 22 Weeks")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white.opacity(0.55))
                        HeatmapCanvasView(win: current, weeks: 22)
                            .frame(height: 100)
                    }
                    .padding(14)
                    .background(Palette.cardSurface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Palette.borderSubtle, lineWidth: 1))

                    // Streak pills
                    HStack(spacing: 10) {
                        statPill(
                            icon: "flame.fill",
                            color: current.accentColor,
                            text: store.lang == .vi ? "Hiện tại: \(currentStreak) ngày" : "Streak: \(currentStreak)d"
                        )
                        statPill(
                            icon: "trophy.fill",
                            color: Color(hex: "#FBBF24"),
                            text: store.lang == .vi ? "Tốt nhất: \(bestStreak) ngày" : "Best: \(bestStreak)d"
                        )
                    }

                    // Interactive monthly calendar
                    monthCalendarCard(for: current)
                }
                .padding(16)
            }
            .background(Palette.oledBackground.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(store.lang == .vi ? "Đóng" : "Close") { dismiss() }
                        .foregroundStyle(.white.opacity(0.8))
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(store.lang == .vi ? "Chỉnh sửa" : "Edit") { onEdit() }
                        .foregroundStyle(current.accentColor)
                        .fontWeight(.semibold)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func statPill(icon: String, color: Color, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(color)
            Text(text)
                .font(.caption.weight(.semibold).monospacedDigit())
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Palette.cardSurface, in: Capsule())
        .overlay(Capsule().stroke(Palette.borderSubtle, lineWidth: 1))
    }

    private func monthCalendarCard(for current: WinItem) -> some View {
        let cal = Calendar.current
        let monthStart = cal.date(from: cal.dateComponents([.year, .month], from: displayedMonth)) ?? displayedMonth
        let daysInMonth = cal.range(of: .day, in: .month, for: monthStart)?.count ?? 30
        let firstWeekday = (cal.component(.weekday, from: monthStart) + 5) % 7 // Mon=0..Sun=6
        let headers = store.lang == .vi
            ? ["T2", "T3", "T4", "T5", "T6", "T7", "CN"]
            : ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

        let monthTitle: String = {
            let df = DateFormatter()
            df.locale = Locale(identifier: store.lang == .vi ? "vi_VN" : "en_US")
            df.dateFormat = "MMMM yyyy"
            return df.string(from: monthStart).capitalized
        }()

        return VStack(spacing: 14) {
            HStack {
                Text(monthTitle)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                Spacer()
                Button {
                    displayedMonth = cal.date(byAdding: .month, value: -1, to: displayedMonth) ?? displayedMonth
                } label: {
                    Image(systemName: "chevron.left")
                        .frame(width: 30, height: 30)
                        .background(Palette.elevatedSurface, in: Circle())
                }
                Button {
                    displayedMonth = Date()
                } label: {
                    Text(store.lang == .vi ? "Hôm nay" : "Today")
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Palette.elevatedSurface, in: Capsule())
                }
                Button {
                    displayedMonth = cal.date(byAdding: .month, value: 1, to: displayedMonth) ?? displayedMonth
                } label: {
                    Image(systemName: "chevron.right")
                        .frame(width: 30, height: 30)
                        .background(Palette.elevatedSurface, in: Circle())
                }
            }
            .foregroundStyle(.white)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 8) {
                ForEach(headers, id: \.self) { label in
                    Text(label)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.45))
                }

                ForEach(0..<firstWeekday, id: \.self) { _ in
                    Color.clear.frame(height: 36)
                }

                ForEach(1...daysInMonth, id: \.self) { day in
                    let date = cal.date(byAdding: .day, value: day - 1, to: monthStart) ?? monthStart
                    let key = DateKey.string(from: date)
                    let done = store.isCompleted(win: current, on: key)
                    let isToday = cal.isDateInToday(date)

                    Button {
                        store.toggleBinary(win: current, on: key)
                    } label: {
                        Text("\(day)")
                            .font(.caption.weight(done || isToday ? .bold : .medium).monospacedDigit())
                            .foregroundStyle(done ? Color(hex: "#09090B") : .white.opacity(0.85))
                            .frame(maxWidth: .infinity)
                            .frame(height: 36)
                            .background(
                                done ? current.accentColor : Palette.elevatedSurface.opacity(0.5),
                                in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(isToday ? Color.white : Color.clear, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }

            Text(store.lang == .vi ? "Chạm vào bất kỳ ngày nào để đánh dấu/bỏ đánh dấu." : "Tap any day to toggle completion.")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.45))
        }
        .padding(16)
        .background(Palette.cardSurface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Palette.borderSubtle, lineWidth: 1))
    }
}

struct EditWinSheet: View {
    @EnvironmentObject private var store: WinsStore
    @Environment(\.dismiss) private var dismiss

    let existingWin: WinItem?

    @State private var name: String = ""
    @State private var subtitle: String = ""
    @State private var iconName: String = "star.fill"
    @State private var colorHex: String = "#A78BFA"
    @State private var trackingMode: TrackingMode = .yesNo
    @State private var targetText: String = "4"
    @State private var unit: String = "sets"

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    // Icon preview + grid
                    VStack(spacing: 12) {
                        Image(systemName: iconName)
                            .font(.system(size: 30, weight: .semibold))
                            .foregroundStyle(Color(hex: colorHex))
                            .frame(width: 68, height: 68)
                            .background(Color(hex: colorHex).opacity(0.18), in: Circle())

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 10) {
                            ForEach(Palette.icons, id: \.self) { icon in
                                Button {
                                    iconName = icon
                                    Haptics.light()
                                } label: {
                                    Image(systemName: icon)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(iconName == icon ? Color(hex: colorHex) : .white.opacity(0.6))
                                        .frame(width: 44, height: 44)
                                        .background(
                                            iconName == icon ? Color(hex: colorHex).opacity(0.18) : Palette.cardSurface,
                                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    fieldBlock(title: store.lang == .vi ? "TÊN MỤC TIÊU" : "NAME") {
                        TextField(store.lang == .vi ? "VD: Đọc sách buổi sáng" : "e.g. Morning Deep Work", text: $name)
                            .foregroundStyle(.white)
                    }

                    fieldBlock(title: store.lang == .vi ? "CAM KẾT HẰNG NGÀY" : "DAILY COMMITMENT") {
                        TextField(store.lang == .vi ? "VD: 20 trang mỗi ngày" : "e.g. 20 pages every day", text: $subtitle)
                            .foregroundStyle(.white)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text(store.lang == .vi ? "MÀU NHẤN" : "COLOR")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.white.opacity(0.5))

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 10) {
                            ForEach(Palette.swatches, id: \.self) { hex in
                                Button {
                                    colorHex = hex
                                    Haptics.light()
                                } label: {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(Color(hex: hex))
                                        .frame(height: 36)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .stroke(.white, lineWidth: colorHex == hex ? 2.5 : 0)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text(store.lang == .vi ? "KIỂU THEO DÕI" : "TRACKING MODE")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.white.opacity(0.5))

                        Picker("", selection: $trackingMode) {
                            Text("Yes / No").tag(TrackingMode.yesNo)
                            Text(store.lang == .vi ? "Đếm lượt" : "Count").tag(TrackingMode.count)
                            Text(store.lang == .vi ? "Đo lường" : "Measure").tag(TrackingMode.measure)
                        }
                        .pickerStyle(.segmented)
                    }

                    if trackingMode != .yesNo {
                        HStack(spacing: 12) {
                            fieldBlock(title: store.lang == .vi ? "MỤC TIÊU" : "TARGET") {
                                TextField("4", text: $targetText)
                                    .keyboardType(.numberPad)
                                    .foregroundStyle(.white)
                            }
                            fieldBlock(title: store.lang == .vi ? "ĐƠN VỊ" : "UNIT") {
                                TextField("sets / km", text: $unit)
                                    .foregroundStyle(.white)
                            }
                        }
                    }

                    Button {
                        saveChanges()
                    } label: {
                        Text(store.lang == .vi ? "Lưu thay đổi" : "Save")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(Color(hex: "#09090B"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(hex: colorHex), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }

                    if let existing = existingWin, existing.pillar == .custom {
                        Button(role: .destructive) {
                            store.deleteCustomWin(existing.id)
                            dismiss()
                        } label: {
                            Text(store.lang == .vi ? "Xóa mục tiêu phụ này" : "Delete Custom Habit")
                                .font(.subheadline.weight(.semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                        }
                    }
                }
                .padding(16)
            }
            .background(Palette.oledBackground.ignoresSafeArea())
            .navigationTitle(existingWin == nil
                             ? (store.lang == .vi ? "Thêm mục tiêu" : "New Win")
                             : (store.lang == .vi ? "Chỉnh sửa" : "Edit Win"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(store.lang == .vi ? "Hủy" : "Cancel") { dismiss() }
                        .foregroundStyle(.white.opacity(0.75))
                }
            }
            .onAppear {
                if let win = existingWin {
                    name = win.displayTitle(store.lang)
                    subtitle = win.displaySubtitle(store.lang)
                    iconName = win.iconName
                    colorHex = win.colorHex
                    trackingMode = win.trackingMode
                    targetText = "\(Int(max(1, win.targetValue)))"
                    unit = win.unit
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func fieldBlock<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption2.weight(.bold))
                .foregroundStyle(.white.opacity(0.5))
            content()
                .padding(12)
                .background(Palette.cardSurface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.borderSubtle, lineWidth: 1))
        }
    }

    private func saveChanges() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedSub = subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let targetVal = trackingMode == .yesNo ? 1.0 : max(1.0, Double(Int(targetText) ?? 4))

        if var existing = existingWin {
            existing.customTitle = trimmedName.isEmpty ? nil : trimmedName
            existing.customSubtitle = trimmedSub.isEmpty ? nil : trimmedSub
            existing.iconName = iconName
            existing.colorHex = colorHex
            existing.trackingMode = trackingMode
            existing.targetValue = targetVal
            existing.unit = unit
            store.updateWin(existing)
        } else {
            let finalName = trimmedName.isEmpty ? "Custom Win" : trimmedName
            let item = WinItem(
                id: "custom-\(UUID().uuidString.prefix(8))",
                pillar: .custom,
                titleEN: finalName,
                titleVI: finalName,
                subtitleEN: trimmedSub,
                subtitleVI: trimmedSub,
                customTitle: finalName,
                customSubtitle: trimmedSub,
                iconName: iconName,
                colorHex: colorHex,
                trackingMode: trackingMode,
                targetValue: targetVal,
                unit: unit
            )
            store.addCustomWin(item)
        }
        Haptics.medium()
        dismiss()
    }
}

struct SettingsSheet: View {
    @EnvironmentObject private var store: WinsStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section(store.lang == .vi ? "Ngôn ngữ" : "Language") {
                    Picker(store.lang == .vi ? "Hiển thị" : "Display", selection: $store.state.language) {
                        Text("Tiếng Việt").tag(AppLanguage.vi)
                        Text("English").tag(AppLanguage.en)
                    }
                    .pickerStyle(.segmented)
                }

                Section(store.lang == .vi ? "Dữ liệu mẫu & Bắt đầu mới" : "Data Management") {
                    Button {
                        store.resetToFreshStart()
                        dismiss()
                    } label: {
                        Label(
                            store.lang == .vi ? "Xóa dữ liệu mẫu (Bắt đầu dùng thật từ hôm nay)" : "Clear Demo Data (Start Fresh Today)",
                            systemImage: "sparkles"
                        )
                        .foregroundStyle(Color(hex: "#34D399"))
                    }

                    Button {
                        store.reseedDemoData()
                        dismiss()
                    } label: {
                        Label(
                            store.lang == .vi ? "Nạp lại dữ liệu demo 18 tuần" : "Reload 18-Week Demo Data",
                            systemImage: "arrow.counterclockwise"
                        )
                        .foregroundStyle(Color(hex: "#A78BFA"))
                    }
                }

                Section("4Wins MVP v1.0") {
                    Text(store.lang == .vi
                         ? "Đóng gói chuẩn SwiftUI + ImageRenderer + AppIntents (Shortcuts). Sẵn sàng tự động cập nhật Dynamic Lock Screen Wallpaper trên iPhone."
                         : "Native SwiftUI + ImageRenderer + AppIntents build. Ready for automated Dynamic Lock Screen Wallpapers via Apple Shortcuts.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Palette.oledBackground)
            .navigationTitle(store.lang == .vi ? "Cài đặt" : "Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(store.lang == .vi ? "Xong" : "Done") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
