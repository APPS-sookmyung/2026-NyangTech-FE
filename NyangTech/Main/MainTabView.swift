import SwiftUI

/// 하단 탭 바로 화면을 전환하는 앱 메인
/// 탭 바는 각 탭의 첫 화면에만 붙고, 커스텀 · 상점처럼 그 위로 이동한 화면에서는 사라진다.
struct MainTabView: View {
    @State private var selectedTab: HomeTab = .home
    @State private var catCarePath: [CatCareRoute] = []
    @State private var catCareStore = CatCareStore()

    var body: some View {
        Group {
            switch selectedTab {
            case .home:
                NavigationStack {
                    HomeView()
                        .withTabBar($selectedTab)
                }
            case .catCare:
                NavigationStack(path: $catCarePath) {
                    CatCareView(path: $catCarePath)
                        .withTabBar($selectedTab)
                        .navigationDestination(for: CatCareRoute.self) { route in
                            switch route {
                            case .customize:
                                CatCustomizeView { catCarePath.append(.shop) }
                            case .shop:
                                CatShopView()
                            }
                        }
                }
            case .spending, .friend, .settings:
                ComingSoonView(title: selectedTab.title)
                    .withTabBar($selectedTab)
            }
        }
        .environment(catCareStore)
    }
}

private extension View {
    func withTabBar(_ selectedTab: Binding<HomeTab>) -> some View {
        safeAreaInset(edge: .bottom) {
            HomeTabBar(selectedTab: selectedTab)
                .padding(.horizontal, 24)
        }
    }
}

/// 아직 만들지 않은 탭
private struct ComingSoonView: View {
    let title: String

    var body: some View {
        VStack(spacing: 0) {
            HomeHeaderView(title: title)
                .padding(.top, 2)
                .padding(.horizontal, 24)
            Spacer()
            Text("준비 중이에요")
                .font(.pretendard(15, .semibold))
                .foregroundColor(.subText)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(Color.appBackground.ignoresSafeArea())
    }
}

#Preview {
    MainTabView()
}
