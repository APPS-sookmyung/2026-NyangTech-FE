//
//  SpendingView.swift
//  NyangTech
//

import SwiftUI

enum SpendingTab {
    case history
    case statistics
}

struct SpendingTransaction: Identifiable {
    let id = UUID()
    let iconName: String
    let iconSize: CGSize
    let title: String
    let timeLabel: String
    let amount: Int
}

struct BudgetProgress {
    let spent: Int
    let goal: Int

    var fraction: Double {
        guard goal > 0 else { return 0 }
        return min(max(Double(spent) / Double(goal), 0), 1)
    }

    var percentText: String {
        "\(Int((fraction * 100).rounded()))%"
    }
}

struct BudgetCategory: Identifiable {
    let id = UUID()
    let iconName: String
    let iconSize: CGSize
    let title: String
    let progress: BudgetProgress
}

struct SpendingView: View {
    @State private var selectedTab: SpendingTab = .history
    @State private var displayedMonth: Date = SpendingView.makeDate(year: 2026, month: 6, day: 1)

    private let today = SpendingView.makeDate(year: 2026, month: 6, day: 28)
    private let weekdaySymbols = ["S", "M", "T", "W", "T", "F", "S"]

    private let transactions: [SpendingTransaction] = [
        SpendingTransaction(iconName: "spending_icon_food", iconSize: CGSize(width: 15, height: 20), title: "아메리카노 (식비)", timeLabel: "오늘 오후 2:30", amount: 4500),
        SpendingTransaction(iconName: "spending_icon_bag", iconSize: CGSize(width: 16, height: 20), title: "향수 (쇼핑)", timeLabel: "어제 오후 10:15", amount: 8900)
    ]

    private let monthlyGoal = BudgetProgress(spent: 280_000, goal: 1_000_000)

    private let categories: [BudgetCategory] = [
        BudgetCategory(iconName: "spending_icon_food", iconSize: CGSize(width: 15, height: 20), title: "식비 및 간식", progress: BudgetProgress(spent: 120_000, goal: 400_000)),
        BudgetCategory(iconName: "spending_icon_bag", iconSize: CGSize(width: 16, height: 20), title: "쇼핑", progress: BudgetProgress(spent: 90_000, goal: 350_000)),
        BudgetCategory(iconName: "spending_icon_hospital", iconSize: CGSize(width: 20, height: 20), title: "병원 및 건강", progress: BudgetProgress(spent: 70_000, goal: 250_000))
    ]

    @State private var isBudgetAlertEnabled = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    header
                        .padding(.top, 20)
                        .padding(.bottom, 32)

                    tabToggle
                        .padding(.bottom, 24)

                    if selectedTab == .history {
                        historyContent
                    } else {
                        statisticsContent
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 110)
            }
            .background(Color.appBackground.ignoresSafeArea())
        }
    }

    // 내역 탭 콘텐츠 (달력 + 소비 내역 목록)
    private var historyContent: some View {
        VStack(spacing: 0) {
            monthNavigator
                .padding(.bottom, 16)

            calendarCard
                .padding(.bottom, 32)

            Text(selectedDateLabel)
                .font(.custom("Pretendard", size: 20).weight(.bold))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, 20)

            NavigationLink(destination: AddSpendingView()) {
                AddSpendingButton()
            }
            .buttonStyle(.plain)
            .padding(.bottom, 16)

            VStack(spacing: 16) {
                ForEach(transactions) { transaction in
                    SpendingTransactionRow(transaction: transaction)
                }
            }
        }
    }

    // 통계 탭 콘텐츠 (예산 목표 + 카테고리별 소비 현황)
    private var statisticsContent: some View {
        VStack(spacing: 20) {
            goalCard
            budgetAlertCard

            ForEach(categories) { category in
                categoryCard(category)
            }
        }
    }

    private var goalCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("한 달 목표")
                .font(.custom("Pretendard", size: 20).weight(.bold))
                .foregroundColor(.black)

            HStack(alignment: .firstTextBaseline) {
                HStack(spacing: 4) {
                    Text("₩\(monthlyGoal.spent.formatted()) /")
                        .font(.custom("Pretendard", size: 15).weight(.semibold))
                    Text("₩\(monthlyGoal.goal.formatted())")
                        .font(.custom("Pretendard", size: 15))
                }
                .foregroundColor(.black)

                Spacer()

                Text("\(monthlyGoal.percentText) 사용됨")
                    .font(.custom("Pretendard", size: 15).weight(.semibold))
                    .foregroundColor(.black)
            }

            BudgetProgressBar(fraction: monthlyGoal.fraction)
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(25)
    }

    private var budgetAlertCard: some View {
        HStack(spacing: 16) {
            Image("spending_icon_bell")
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 29)

            VStack(alignment: .leading, spacing: 4) {
                Text("예산 알림")
                    .font(.custom("Pretendard", size: 20).weight(.bold))
                    .foregroundColor(.black)

                Text("예산의 90%를 사용하면 알림을 받습니다.")
                    .font(.custom("Pretendard", size: 12).weight(.medium))
                    .foregroundColor(Color.spendingSubText)
            }

            Spacer()

            BudgetAlertToggle(isOn: $isBudgetAlertEnabled)
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(25)
    }

    private func categoryCard(_ category: BudgetCategory) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(category.iconName)
                .resizable()
                .scaledToFit()
                .frame(width: category.iconSize.width, height: category.iconSize.height)

            Text(category.title)
                .font(.custom("Pretendard", size: 20).weight(.bold))
                .foregroundColor(.black)

            HStack(spacing: 4) {
                Text("₩\(category.progress.spent.formatted())")
                    .font(.custom("Pretendard", size: 15).weight(.semibold))
                Text("/ ₩\(category.progress.goal.formatted())")
                    .font(.custom("Pretendard", size: 15))
            }
            .foregroundColor(.black)

            BudgetProgressBar(fraction: category.progress.fraction)
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(25)
    }

    // 상단 타이틀 바 (프로필, 화면명, 메뉴)
    private var header: some View {
        ZStack {
            Text("내 소비")
                .font(.custom("Pretendard", size: 15).weight(.semibold))
                .foregroundColor(.black)

            HStack {
                Circle()
                    .fill(Color.primaryBrown)
                    .frame(width: 32, height: 32)

                Spacer()

                Button(action: {
                    // 메뉴 열기 동작
                }) {
                    VStack(spacing: 6) {
                        ForEach(0..<3, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 2)
                                .fill(Color.primaryBrown)
                                .frame(width: 24, height: 4)
                        }
                    }
                }
            }
        }
    }

    // 내역 / 통계 탭 토글
    private var tabToggle: some View {
        HStack(spacing: 0) {
            tabToggleButton(title: "내역", isSelected: selectedTab == .history) {
                selectedTab = .history
            }
            tabToggleButton(title: "통계", isSelected: selectedTab == .statistics) {
                selectedTab = .statistics
            }
        }
        .padding(4)
        .background(Color.primaryBrown)
        .clipShape(Capsule())
    }

    private func tabToggleButton(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.custom("Pretendard", size: 15).weight(.semibold))
                .tracking(0.6)
                .foregroundColor(isSelected ? Color.settingsTitleText : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(isSelected ? Color.spendingAccentYellow : Color.clear)
                .clipShape(Capsule())
        }
    }

    // 월 이동 네비게이션
    private var monthNavigator: some View {
        HStack(spacing: 12) {
            Button(action: { changeMonth(by: -1) }) {
                Image("spending_icon_arrow_right")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 13, height: 12.7)
                    .scaleEffect(x: -1, y: 1)
            }

            Text(monthLabel)
                .font(.custom("Pretendard", size: 20).weight(.bold))
                .foregroundColor(.black)

            Button(action: { changeMonth(by: 1) }) {
                Image("spending_icon_arrow_right")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 13, height: 12.7)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // 달력 카드
    private var calendarCard: some View {
        VStack(spacing: 10) {
            HStack(spacing: 0) {
                ForEach(Array(weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol)
                        .font(.custom("Pretendard", size: 20).weight(.bold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 6) {
                ForEach(Array(daysInMonth.enumerated()), id: \.offset) { _, day in
                    if let day {
                        dayCell(day: day)
                    } else {
                        Color.clear.frame(height: 34)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
        .background(Color.white)
        .cornerRadius(24)
    }

    private func dayCell(day: Int) -> some View {
        let calendar = Calendar.spendingCalendar
        let date = calendar.date(bySetting: .day, value: day, of: displayedMonth) ?? displayedMonth
        let isSelected = calendar.isDate(date, inSameDayAs: today)
        let isFuture = date > today && !isSelected

        return Text("\(day)")
            .font(.custom("Pretendard", size: 20).weight(isSelected ? .bold : .regular))
            .foregroundColor(isFuture ? Color.spendingMutedText : .black)
            .frame(maxWidth: .infinity, minHeight: 34)
            .background(
                Circle()
                    .fill(isSelected ? Color.spendingAccentYellow : Color.clear)
                    .frame(width: 34, height: 34)
            )
    }

    private func changeMonth(by value: Int) {
        if let newDate = Calendar.spendingCalendar.date(byAdding: .month, value: value, to: displayedMonth) {
            displayedMonth = newDate
        }
    }

    private var monthLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM"
        return formatter.string(from: displayedMonth)
    }

    private var selectedDateLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d"
        return formatter.string(from: today)
    }

    private var daysInMonth: [Int?] {
        let calendar = Calendar.spendingCalendar
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth) else { return [] }
        let firstOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth)) ?? displayedMonth
        let leadingBlanks = calendar.component(.weekday, from: firstOfMonth) - 1

        var days: [Int?] = Array(repeating: nil, count: leadingBlanks)
        days += range.map { Optional($0) }
        return days
    }

    private static func makeDate(year: Int, month: Int, day: Int) -> Date {
        Calendar.spendingCalendar.date(from: DateComponents(year: year, month: month, day: day)) ?? Date()
    }
}

private extension Calendar {
    static var spendingCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 1
        return calendar
    }
}

// 소비 추가 버튼
private struct AddSpendingButton: View {
    var body: some View {
        HStack(spacing: 24) {
            Image("spending_icon_add_plus")
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)

            Text("추가")
                .font(.custom("Pretendard", size: 20).weight(.bold))
                .foregroundColor(.black)

            Spacer()
        }
        .padding(.horizontal, 32)
        .frame(height: 64)
        .background(Color.duplicateCheckBg)
        .clipShape(Capsule())
    }
}

// 예산 진행률 바
private struct BudgetProgressBar: View {
    let fraction: Double

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.spendingProgressTrack)

                Capsule()
                    .fill(Color.spendingAccentYellow)
                    .frame(width: geometry.size.width * fraction)
            }
        }
        .frame(height: 10)
    }
}

// 예산 알림 토글 스위치
private struct BudgetAlertToggle: View {
    @Binding var isOn: Bool

    var body: some View {
        Button(action: { isOn.toggle() }) {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(Color.white)
                    .overlay(Capsule().stroke(Color.primaryBrown, lineWidth: 1))
                    .frame(width: 48, height: 24)

                Circle()
                    .fill(Color.primaryBrown)
                    .frame(width: 16, height: 16)
                    .padding(4)
            }
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.15), value: isOn)
        .accessibilityLabel("예산 알림")
        .accessibilityValue(isOn ? "켜짐" : "꺼짐")
        .accessibilityAddTraits(.isToggle)
    }
}

// 소비 내역 행
private struct SpendingTransactionRow: View {
    let transaction: SpendingTransaction

    var body: some View {
        Button(action: {
            // 소비 내역 상세 이동 동작
        }) {
            HStack(spacing: 24) {
                Image(transaction.iconName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: transaction.iconSize.width, height: transaction.iconSize.height)

                VStack(alignment: .leading, spacing: 4) {
                    Text(transaction.title)
                        .font(.custom("Pretendard", size: 15).weight(.bold))
                        .foregroundColor(.black)

                    Text(transaction.timeLabel)
                        .font(.custom("Pretendard", size: 12))
                        .foregroundColor(.black)
                }

                Spacer()

                Text("- ₩\(transaction.amount.formatted())")
                    .font(.custom("Pretendard", size: 15).weight(.bold))
                    .foregroundColor(.black)
            }
            .padding(.leading, 32)
            .padding(.trailing, 12)
            .frame(height: 64)
            .background(Color.white)
            .clipShape(Capsule())
        }
    }
}

#Preview {
    MainTabView()
}
