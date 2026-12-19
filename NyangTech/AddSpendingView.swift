//
//  AddSpendingView.swift
//  NyangTech
//

import SwiftUI

private struct SpendingCategoryOption: Identifiable {
    let id = UUID()
    let title: String
    let iconName: String
    let iconSize: CGSize
}

struct AddSpendingView: View {
    @State private var amountText: String = ""
    @State private var selectedCategory: String? = nil
    @State private var selectedDate: Date = Date()

    private let categories: [SpendingCategoryOption] = [
        SpendingCategoryOption(title: "식비", iconName: "spending_icon_food", iconSize: CGSize(width: 15, height: 20)),
        SpendingCategoryOption(title: "교통", iconName: "spending_icon_transport", iconSize: CGSize(width: 16, height: 20)),
        SpendingCategoryOption(title: "쇼핑", iconName: "spending_icon_bag", iconSize: CGSize(width: 16, height: 20))
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                header
                    .padding(.top, 20)
                    .padding(.bottom, 32)

                Text("지출 기록")
                    .font(.custom("Pretendard", size: 20).weight(.bold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 24)

                amountCard
                    .padding(.bottom, 32)

                Text("카테고리 선택")
                    .font(.custom("Pretendard", size: 20).weight(.bold))
                    .foregroundColor(.settingsTitleText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 16)

                categoryGrid
                    .padding(.bottom, 32)

                Text("날짜 선택")
                    .font(.custom("Pretendard", size: 20).weight(.bold))
                    .foregroundColor(.settingsTitleText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 16)

                dateCard
                    .padding(.bottom, 24)

                ReceiptUploadCard()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 110)
        }
        .background(Color.appBackground.ignoresSafeArea())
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

    // 금액 입력 카드
    private var amountCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("금액")
                .font(.custom("Pretendard", size: 15).weight(.bold))
                .tracking(0.6)
                .foregroundColor(.subText)

            HStack(spacing: 10) {
                Text("₩")
                    .font(.custom("Pretendard", size: 30).weight(.semibold))
                    .foregroundColor(.black)

                TextField("0", text: $amountText)
                    .font(.custom("Pretendard", size: 30).weight(.semibold))
                    .foregroundColor(.black)
                    .keyboardType(.numberPad)
            }
            .padding(.bottom, 9)
            .overlay(Rectangle().fill(Color.black).frame(height: 1), alignment: .bottom)
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(25)
    }

    // 카테고리 선택 그리드 (식비/교통/쇼핑 + 추가)
    private var categoryGrid: some View {
        let columns = [GridItem(.flexible(), spacing: 9), GridItem(.flexible(), spacing: 9)]

        return LazyVGrid(columns: columns, spacing: 16) {
            ForEach(categories) { category in
                categoryButton(category)
            }

            addCategoryButton
        }
    }

    private func categoryButton(_ category: SpendingCategoryOption) -> some View {
        let isSelected = selectedCategory == category.title

        return Button(action: { selectedCategory = category.title }) {
            HStack(spacing: 16) {
                Image(category.iconName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: category.iconSize.width, height: category.iconSize.height)

                Text(category.title)
                    .font(.custom("Pretendard", size: 15).weight(.semibold))
                    .foregroundColor(.settingsTitleText)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(isSelected ? Color.duplicateCheckBg : Color.white)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private var addCategoryButton: some View {
        Button(action: {
            // 카테고리 추가 동작
        }) {
            HStack(spacing: 16) {
                Image("spending_icon_add_plus")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 32, height: 32)

                Text("추가")
                    .font(.custom("Pretendard", size: 15).weight(.semibold))
                    .foregroundColor(.settingsTitleText)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background(Color.duplicateCheckBg)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // 날짜 선택 카드
    private var dateCard: some View {
        Button(action: {
            // 날짜 선택 동작
        }) {
            Text(formattedDate)
                .font(.custom("Pretendard", size: 15).weight(.semibold))
                .foregroundColor(.settingsTitleText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .frame(height: 64)
                .background(Color.white)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ko_KR")
        formatter.dateFormat = "yyyy년 M월 d일 (E)"
        return formatter.string(from: selectedDate)
    }
}

// 영수증 사진 업로드 카드
private struct ReceiptUploadCard: View {
    var body: some View {
        Button(action: {
            // 영수증 사진 추가 동작
        }) {
            VStack(spacing: 16) {
                Image("spending_icon_camera")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 27.5, height: 25)

                Text("영수증 사진 추가")
                    .font(.custom("Pretendard", size: 12))
                    .foregroundColor(.subText)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 128)
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(Color.spendingPlaceholder, style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        AddSpendingView()
    }
}
