import SwiftUI

enum HomeTab: CaseIterable {
    case spending, catCare, home, friend, settings

    var title: String {
        switch self {
        case .spending: return "내 소비"
        case .catCare: return "고양이 관리"
        case .home: return "마이 홈"
        case .friend: return "친구"
        case .settings: return "설정"
        }
    }

    /// 선택 상태 아이콘(흰색)이 있는 탭은 선택 여부에 따라 아이콘을 바꾼다
    func iconName(isSelected: Bool) -> String {
        switch self {
        case .spending: return "tab_spending"
        case .catCare: return isSelected ? "tab_cat_care_selected" : "tab_cat_care"
        case .home: return isSelected ? "tab_home" : "tab_home_unselected"
        case .friend: return "tab_friend"
        case .settings: return "tab_settings"
        }
    }

    var iconSize: CGSize {
        switch self {
        case .spending: return CGSize(width: 24, height: 24)
        case .catCare: return CGSize(width: 30, height: 25)
        case .home: return CGSize(width: 30, height: 26)
        case .friend: return CGSize(width: 22, height: 26)
        case .settings: return CGSize(width: 26, height: 26)
        }
    }
}

/// 하단 플로팅 탭 바
struct HomeTabBar: View {
    @Binding var selectedTab: HomeTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(HomeTab.allCases, id: \.self) { tab in
                Button {
                    selectedTab = tab
                } label: {
                    VStack(spacing: 4) {
                        Image(tab.iconName(isSelected: tab == selectedTab))
                            .resizable()
                            .frame(width: tab.iconSize.width, height: tab.iconSize.height)
                            .frame(height: 26, alignment: .bottom)

                        Text(tab.title)
                            .font(.pretendard(11, .medium))
                            .foregroundColor(.white)
                            .frame(height: 15)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 21)
        .padding(.top, 18)
        .padding(.bottom, 17)
        .frame(height: 80)
        .background(Capsule().fill(Color.primaryBrown))
    }
}

#Preview {
    HomeTabBar(selectedTab: .constant(.home))
        .padding(.horizontal, 24)
}
