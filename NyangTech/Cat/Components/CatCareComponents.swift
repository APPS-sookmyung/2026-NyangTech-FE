import SwiftUI

/// 방석 위 고양이 (+ 액세서리)
struct CatRoomView: View {
    let groundImage: String
    var accessoryImage: String? = nil

    var body: some View {
        ZStack(alignment: .top) {
            // 바닥(방석) 위에 고양이: 고양이 하단이 바닥 하단보다 23pt 위
            ZStack(alignment: .bottom) {
                Image(groundImage)
                    .resizable()
                    .frame(width: 293, height: 46)

                Image("cat_black")
                    .resizable()
                    .interpolation(.none)
                    .frame(width: 207, height: 160)
                    .offset(x: 10)
                    .padding(.bottom, 23)
            }
            .padding(.top, 13)

            if let accessoryImage {
                Image(accessoryImage)
                    .resizable()
                    .interpolation(.none)
                    .frame(width: 90, height: 62)
            }
        }
        .frame(height: 196)
    }
}

/// 커스텀 · 상점 카드 상단의 노란 바 (뒤로가기 + 아이콘 + 제목)
struct CatCareCardHeader: View {
    let icon: String
    let iconSize: CGSize
    let title: String
    var onBack: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(action: onBack) {
                Image("icon_back_arrow")
                    .resizable()
                    .frame(width: 15, height: 14.728)
                    .rotationEffect(.degrees(180))
                    .frame(width: 13, height: 15)
                    .contentShape(Rectangle().inset(by: -12))
            }
            .accessibilityLabel("뒤로가기")

            HStack(spacing: 10) {
                Image(icon)
                    .resizable()
                    .frame(width: iconSize.width, height: iconSize.height)
                Text(title)
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(.black)
            }
            .padding(.leading, 16)

            Spacer()
        }
        .padding(.horizontal, 24)
        .frame(height: 48)
        .background(
            UnevenRoundedRectangle(topLeadingRadius: 25, topTrailingRadius: 25)
                .fill(Color.softYellow)
        )
    }
}

/// 음식 · 액세서리 · 인테리어 · 장난감 칩
struct ItemCategoryChips: View {
    @Binding var selection: ItemCategory

    var body: some View {
        HStack(spacing: 8) {
            ForEach(ItemCategory.allCases) { category in
                let isSelected = category == selection
                Button {
                    selection = category
                } label: {
                    Text(category.rawValue)
                        .font(.pretendard(15, .semibold))
                        .foregroundColor(.black)
                        .frame(height: 15)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().fill(isSelected ? Color.softYellow : Color.clear)
                        )
                        .overlay(
                            Capsule().strokeBorder(isSelected ? Color.clear : Color.lineGray, lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

/// 완료 · 구매 버튼 (활성: 노랑/검정, 비활성: 회색/흰색)
struct CatActionButton: View {
    let title: String
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.pretendard(15, .semibold))
                .foregroundColor(isEnabled ? .black : .white)
                .frame(height: 15)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(Capsule().fill(isEnabled ? Color.happyYellow : Color.lineGray))
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
    }
}

/// "장착 완료" · "미리보기 적용 중..." 같은 상태 표시
struct StatusPill: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.pretendard(15, .semibold))
            .foregroundColor(.black)
            .frame(height: 15)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Capsule().fill(Color.pillGray))
    }
}

/// 커스텀 · 상점 화면 공통 틀: 헤더 + 노란 바가 있는 흰 카드 + 하단 페이드
struct CatCareSubpage<TopTrailing: View, Content: View>: View {
    let icon: String
    let iconSize: CGSize
    let title: String
    let statusText: String?
    @ViewBuilder var topTrailing: () -> TopTrailing
    @ViewBuilder var content: () -> Content

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HomeHeaderView(title: "고양이 관리")
                    .padding(.top, 2)
                    .padding(.bottom, 32)

                VStack(spacing: 0) {
                    CatCareCardHeader(icon: icon, iconSize: iconSize, title: title) {
                        dismiss()
                    }

                    ZStack {
                        if let statusText {
                            StatusPill(text: statusText)
                                .transition(.opacity)
                        }
                        HStack {
                            Spacer()
                            topTrailing()
                        }
                    }
                    .frame(height: 31)
                    .padding(.top, 28)
                    .padding(.horizontal, 16)

                    VStack(spacing: 0) {
                        content()
                    }
                    .padding(.bottom, 140)
                }
                .frame(maxWidth: .infinity)
                .background(
                    UnevenRoundedRectangle(topLeadingRadius: 25, topTrailingRadius: 25)
                        .fill(Color.white)
                )
            }
            .padding(.horizontal, 24)
        }
        .scrollIndicators(.hidden)
        .background(Color.appBackground.ignoresSafeArea())
        .overlay(alignment: .bottom) {
            // 카드 하단이 흐려지며 사라지는 효과
            LinearGradient(
                stops: [
                    .init(color: .white.opacity(0), location: 0.18),
                    .init(color: .white, location: 0.59)
                ],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 138)
            .padding(.horizontal, 24)
            .allowsHitTesting(false)
            .ignoresSafeArea(edges: .bottom)
        }
        .toolbar(.hidden, for: .navigationBar)
        .animation(.easeInOut(duration: 0.2), value: statusText)
    }
}

/// 화면 가운데 뜨는 팝업 카드 배경 (흰색 · 그림자)
struct PopupCardBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.25), radius: 6.5, x: 2, y: 4)
            )
    }
}

extension View {
    func popupCard() -> some View { modifier(PopupCardBackground()) }
}

#Preview {
    VStack(spacing: 20) {
        CatRoomView(groundImage: "ground_pink_dots", accessoryImage: "accessory_ribbon")
        ItemCategoryChips(selection: .constant(.interior))
        HStack {
            CatActionButton(title: "완료", isEnabled: true) {}
            CatActionButton(title: "구매", isEnabled: false) {}
            StatusPill(text: "장착 완료")
        }
    }
    .padding()
    .background(Color.white)
}
