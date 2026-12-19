//
//  MainTabView.swift
//  NyangTech
//

import SwiftUI

// 앱의 루트 탭 전환 화면 (하단 탭 바를 공유하는 5개 메인 화면)
struct MainTabView: View {
    @State private var selectedTab: HomeTab = .home

    var body: some View {
        ZStack(alignment: .bottom) {
            tabContent

            HomeTabBar(selectedTab: $selectedTab)
                .padding(.horizontal, 24)
                .padding(.bottom, 8)
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case .spending:
            SpendingView()
        case .catCare:
            CatManagementView()
        case .home:
            HomeView()
        case .friend:
            FriendListView()
        case .settings:
            SettingsView()
        }
    }
}

#Preview {
    MainTabView()
}
