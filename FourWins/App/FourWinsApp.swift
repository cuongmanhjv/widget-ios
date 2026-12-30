import SwiftUI
import UIKit

@main
struct FourWinsApp: App {
    @StateObject private var store = WinsStore()

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 11/255, green: 11/255, blue: 15/255, alpha: 0.96)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootTabView: View {
    @EnvironmentObject private var store: WinsStore
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView()
                .tabItem {
                    Label(store.lang == .vi ? "Hôm nay" : "Today", systemImage: "square.grid.2x2.fill")
                }
                .tag(0)

            LockScreenStudioView()
                .tabItem {
                    Label(store.lang == .vi ? "Màn hình khóa" : "Lock Studio", systemImage: "lock.iphone")
                }
                .tag(1)

            ShortcutsGuideView()
                .tabItem {
                    Label("Shortcuts", systemImage: "bolt.circle.fill")
                }
                .tag(2)
        }
        .tint(Color(hex: "#A78BFA"))
    }
}
