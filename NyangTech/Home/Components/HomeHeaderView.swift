import SwiftUI

/// 상단 헤더: 프로필(발바닥) · 화면 타이틀 · 메뉴 버튼
struct HomeHeaderView: View {
    let title: String
    var onTapProfile: () -> Void = {}
    var onTapMenu: () -> Void = {}

    var body: some View {
        ZStack {
            Text(title)
                .font(.pretendard(15, .semibold))
                .foregroundColor(.black)

            HStack {
                Button(action: onTapProfile) {
                    Image("paw_avatar")
                        .resizable()
                        .frame(width: 32, height: 32)
                }

                Spacer()

                Button(action: onTapMenu) {
                    VStack(spacing: 6) {
                        ForEach(0..<3, id: \.self) { _ in
                            Rectangle()
                                .fill(Color.primaryBrown)
                                .frame(width: 24, height: 4)
                        }
                    }
                }
                .accessibilityLabel("메뉴")
            }
        }
        .frame(height: 32)
    }
}

#Preview {
    HomeHeaderView(title: "마이 홈")
        .padding(.horizontal, 24)
        .background(Color.appBackground)
}
