import SwiftUI

/// 소비 평가
enum SpendingEvaluation {
    case excellent
    case overspending

    var title: String {
        switch self {
        case .excellent: return "우수"
        case .overspending: return "과소비"
        }
    }

    var color: Color {
        switch self {
        case .excellent: return .goodGreen
        case .overspending: return .warningRed
        }
    }
}

/// 마이 홈 화면에 표시할 데이터
struct HomeSummary {
    var userName: String
    var catName: String
    var catLevel: Int
    /// 행복도 (0 ~ 1)
    var happiness: Double
    var catMessage: String
    var totalBudget: Int
    /// 이번 달 남은 예산 비율 (0 ~ 1)
    var remainingBudgetRatio: Double
    var todaySpending: Int
    var evaluation: SpendingEvaluation

    var happinessColor: Color {
        happiness >= 0.5 ? .goodGreen : .happyYellow
    }

    static let overspending = HomeSummary(
        userName: "채영",
        catName: "미미",
        catLevel: 3,
        happiness: 0.16,
        catMessage: "하루 지출이 평균보다 2배 이상 늘었어요...",
        totalBudget: 500_000,
        remainingBudgetRatio: 0.3,
        todaySpending: 215_000,
        evaluation: .overspending
    )

    static let excellent = HomeSummary(
        userName: "룩스",
        catName: "미미",
        catLevel: 3,
        happiness: 0.78,
        catMessage: "완벽한 예산 관리다냥! 오늘 기분 최고!",
        totalBudget: 500_000,
        remainingBudgetRatio: 0.5,
        todaySpending: 25_000,
        evaluation: .excellent
    )
}

struct HomeView: View {
    var summary: HomeSummary = .overspending
    @State private var selectedTab: HomeTab = .home

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HomeHeaderView(title: "마이 홈")
                    .padding(.top, 2)

                catStatusCard
                    .padding(.top, 39)

                CatStageView(
                    message: summary.catMessage,
                    catImage: "cat_black",
                    groundImage: "cat_ground_gray",
                    bubbleHeight: 40,
                    bubbleToCatSpacing: 28,
                    catBottomInset: 23,
                    catOffsetX: 10
                )
                .padding(.top, 37)

                budgetCard
                    .padding(.top, 40)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 24)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) {
            HomeTabBar(selectedTab: $selectedTab)
                .padding(.horizontal, 24)
        }
        .background(Color.appBackground.ignoresSafeArea())
    }

    // MARK: - 고양이 상태 카드 (이름 · 레벨 · 행복도)

    private var catStatusCard: some View {
        HStack(spacing: 0) {
            Text(summary.catName)
                .font(.pretendard(20, .bold))
                .foregroundColor(.black)

            Text("Lv.\(summary.catLevel)")
                .font(.pretendard(15, .semibold))
                .foregroundColor(.black)
                .padding(.leading, 8)

            Image("divider_vertical")
                .resizable()
                .frame(width: 32, height: 1)
                .rotationEffect(.degrees(90))
                .frame(width: 1, height: 32)
                .padding(.leading, 20)

            Text("행복도")
                .font(.pretendard(15, .semibold))
                .foregroundColor(.black)
                .padding(.leading, 16)

            ProgressBar(progress: summary.happiness, fillColor: summary.happinessColor)
                .padding(.leading, 9)
        }
        .padding(.horizontal, 24)
        .frame(height: 56)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
        )
    }

    // MARK: - 예산 카드

    private var budgetCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center) {
                Text("\(Text(summary.userName).font(.pretendard(15, .bold))) 님의 이번 달 남은 예산")
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(.black)

                Spacer()

                Text("\(Int((summary.remainingBudgetRatio * 100).rounded()))%")
                    .font(.pretendard(30, .bold))
                    .foregroundColor(.black)
            }
            .frame(height: 36)

            ProgressBar(
                progress: 1 - summary.remainingBudgetRatio,
                fillColor: .primaryBrown,
                cornerRadius: 20
            )
            .padding(.top, 11)

            Text("Total \(summary.totalBudget.formatted())₩")
                .font(.pretendard(10, .semibold))
                .foregroundColor(.black)
                .frame(height: 12)
                .padding(.top, 6)

            HStack {
                Text("오늘의 지출")
                Spacer()
                Text("\(summary.todaySpending.formatted())원")
            }
            .font(.pretendard(15, .semibold))
            .foregroundColor(.black)
            .frame(height: 18)
            .padding(.top, 17)

            HStack {
                Text("평가")
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(.black)

                Spacer()

                Text(summary.evaluation.title)
                    .font(.pretendard(15, .bold))
                    .foregroundColor(.black)
                    .frame(height: 15)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(summary.evaluation.color))
            }
            .padding(.top, 19)
        }
        .padding(.top, 16)
        .padding(.bottom, 18)
        .padding(.horizontal, 24)
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(Color.white)
        )
    }
}

#Preview("과소비") {
    HomeView(summary: .overspending)
}

#Preview("우수") {
    HomeView(summary: .excellent)
}
