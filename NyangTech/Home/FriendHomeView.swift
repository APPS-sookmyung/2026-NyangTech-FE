import SwiftUI

/// 친구 홈 방문 화면에 표시할 데이터
struct FriendHome {
    var ownerName: String
    var catName: String
    var catLevel: Int
    var statusMessage: String
    var monthlySummary: String
    var catAdvice: String

    static let sample = FriendHome(
        ownerName: "앱스",
        catName: "쥬쥬",
        catLevel: 3,
        statusMessage: "좋은 하루!",
        monthlySummary: "이번 달엔 앱스 집사님의 저축 금액이 20%나 증가했어요.\n절약하는 습관을 잘 유지하는 중이에요.",
        catAdvice: "알뜰한 소비생활을 잘 유지 중인 친구를 위해 따뜻한 격려와 함께 간식을 선물해보는 건 어떨까요?"
    )
}

struct FriendHomeView: View {
    var friend: FriendHome = .sample
    var onTapGift: () -> Void = {}

    @State private var showsCompare = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HomeHeaderView(title: "친구")
                    .padding(.top, 2)

                titleRow
                    .padding(.top, 46)

                CatStageView(
                    message: friend.statusMessage,
                    catImage: "cat_calico",
                    groundImage: "cat_ground_brown",
                    showsOnlineDot: true,
                    bubbleToCatSpacing: 8,
                    catBottomInset: 34,
                    catOffsetX: 16,
                    catImageWidth: 202
                )
                .padding(.top, 33)

                infoCard
                    .padding(.top, 32)
                    .padding(.bottom, 110)
            }
            .padding(.horizontal, 24)
        }
        .scrollIndicators(.hidden)
        .background(Color.appBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $showsCompare) {
            FriendCompareView(friendName: friend.ownerName)
        }
    }

    // MARK: - 뒤로가기 + "앱스 집사님의 홈"

    private var titleRow: some View {
        HStack(spacing: 16) {
            Button {
                dismiss()
            } label: {
                Image("icon_back_arrow")
                    .resizable()
                    .frame(width: 15, height: 14.728)
                    .rotationEffect(.degrees(180))
                    .frame(width: 13, height: 15)
            }
            .accessibilityLabel("뒤로가기")

            Text("\(Text(friend.ownerName).font(.pretendard(20, .bold))) 집사님의 홈")
                .font(.pretendard(20, .regular))
                .foregroundColor(.black)

            Spacer()
        }
        .padding(.leading, 8)
    }

    // MARK: - 친구 고양이 정보 카드

    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(friend.catName)
                    .font(.pretendard(20, .bold))
                Text("Lv.\(friend.catLevel)")
                    .font(.pretendard(15, .semibold))
            }
            .foregroundColor(.black)
            .frame(height: 20)

            section(title: "이번 달 소비 요약", body: friend.monthlySummary)
                .padding(.top, 28)

            section(title: "고양이의 조언", body: friend.catAdvice)
                .padding(.top, 20)

            HStack(spacing: 11) {
                actionButton(icon: "icon_gift", title: "간식 선물하기", color: .happyYellow, action: onTapGift)
                actionButton(icon: "icon_compare", title: "소비 비교하기", color: .lineGray, action: { showsCompare = true })
            }
            .padding(.top, 31)
        }
        .padding(.top, 32)
        .padding(.bottom, 32)
        .padding(.horizontal, 24)
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(Color.white)
        )
    }

    private func section(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.pretendard(15, .semibold))
                .foregroundColor(.black)
                .frame(height: 18)

            Image("divider_horizontal")
                .resizable()
                .frame(height: 1)
                .padding(.top, 12)

            Text(body)
                .font(.pretendard(12, .regular))
                .foregroundColor(.black)
                .lineSpacing(6)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
        }
    }

    private func actionButton(icon: String, title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(icon)
                    .resizable()
                    .frame(width: 20, height: 16)
                Text(title)
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 32)
            .background(Capsule().fill(color))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        FriendHomeView()
    }
}
