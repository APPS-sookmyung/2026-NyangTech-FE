//
//  FriendCompareView.swift
//  NyangTech
//

import SwiftUI

private enum CompareCategory: String, CaseIterable {
    case food = "식비"
    case transport = "교통"
    case shopping = "쇼핑"

    var iconName: String {
        switch self {
        case .food: return "spending_icon_food"
        case .transport: return "spending_icon_transport"
        case .shopping: return "spending_icon_bag"
        }
    }

    var iconSize: CGSize {
        switch self {
        case .food: return CGSize(width: 15, height: 20)
        case .transport: return CGSize(width: 16, height: 20)
        case .shopping: return CGSize(width: 16, height: 20)
        }
    }
}

struct FriendCompareView: View {
    let friendName: String

    @Environment(\.dismiss) private var dismiss
    @State private var selectedCategory: CompareCategory = .food

    private let overallMinePercent = 70
    private let overallFriendPercent = 35

    private let categoryData: [CompareCategory: (mine: Int, friend: Int)] = [
        .food: (50, 55),
        .transport: (30, 45),
        .shopping: (65, 20)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HomeHeaderView(title: "친구")
                    .padding(.top, 2)

                titleRow
                    .padding(.top, 46)

                overallCard
                    .padding(.top, 24)

                categoryLabel
                    .padding(.top, 32)

                categoryTabs
                    .padding(.top, 12)

                categoryCard
                    .padding(.top, 16)

                otherCategoryLabel
                    .padding(.top, 24)

                otherCategoryCard
                    .padding(.top, 12)
                    .padding(.bottom, 110)
            }
            .padding(.horizontal, 24)
        }
        .scrollIndicators(.hidden)
        .background(Color.appBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private var titleRow: some View {
        HStack(spacing: 16) {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.black)
            }
            .buttonStyle(.plain)

            Text("\(Text(friendName).font(.pretendard(20, .bold))) 집사님과의 소비 비교")
                .font(.pretendard(20, .regular))
                .foregroundColor(.black)

            Spacer()
        }
        .padding(.leading, 8)
    }

    private var overallCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("6월 전체 예산 사용량")
                .font(.pretendard(20, .bold))
                .foregroundColor(.black)

            comparisonRow(label: "채영(나)", percent: overallMinePercent, fillColor: .primaryBrown)
            comparisonRow(label: friendName, percent: overallFriendPercent, fillColor: .spendingAccentYellow)
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(25)
    }

    private var categoryLabel: some View {
        HStack(spacing: 8) {
            Image(systemName: "pawprint.fill")
                .foregroundColor(.black)
            Text("카테고리별 비교")
                .font(.pretendard(15, .regular))
                .foregroundColor(.black)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var categoryTabs: some View {
        HStack(spacing: 8) {
            ForEach(CompareCategory.allCases, id: \.self) { category in
                Button(action: { selectedCategory = category }) {
                    HStack(spacing: 8) {
                        Image(category.iconName)
                            .resizable()
                            .scaledToFit()
                            .frame(width: category.iconSize.width, height: category.iconSize.height)

                        Text(category.rawValue)
                            .font(.pretendard(15, .semibold))
                            .foregroundColor(.black)
                    }
                    .padding(.horizontal, 20)
                    .frame(height: 32)
                    .background(Capsule().fill(selectedCategory == category ? Color.spendingAccentYellow : Color(white: 0.933)))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var categoryCard: some View {
        let data = categoryData[selectedCategory] ?? (0, 0)

        return VStack(alignment: .leading, spacing: 20) {
            comparisonRow(label: "채영(나)", percent: data.mine, fillColor: .primaryBrown)
            comparisonRow(label: friendName, percent: data.friend, fillColor: .spendingAccentYellow)
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(25)
    }

    private var otherCategoryLabel: some View {
        HStack(spacing: 8) {
            Image(systemName: "plus")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.black)

            Text("\(Text(friendName).font(.pretendard(15, .bold))) 집사님의 기타 카테고리")
                .font(.pretendard(15, .regular))
                .foregroundColor(.black)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var otherCategoryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("게임")
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.duplicateCheckBg))

                Spacer()

                Text("50,000 / ₩100,000")
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(.black)
            }

            ProgressBar(progress: 0.5, fillColor: .spendingAccentYellow, height: 10, cornerRadius: 5)
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(25)
    }

    private func comparisonRow(label: String, percent: Int, fillColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 11) {
            Text("\(label): \(percent)% 사용")
                .font(.pretendard(15, .semibold))
                .foregroundColor(.black)

            ProgressBar(progress: Double(percent) / 100, fillColor: fillColor, height: 10, cornerRadius: 5)
        }
    }
}

#Preview {
    NavigationStack {
        FriendCompareView(friendName: "다연")
    }
}
