//
//  CatShopView.swift
//  NyangTech
//

import SwiftUI

struct CatShopView: View {
    @ObservedObject var store: CatInventoryStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedCategory: ShopCategory = .accessory
    @State private var selectedItemID: String?
    @State private var justPurchasedID: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HomeHeaderView(title: "고양이 관리")
                    .padding(.top, 2)

                card
                    .padding(.top, 39)
                    .padding(.bottom, 110)
            }
            .padding(.horizontal, 24)
        }
        .scrollIndicators(.hidden)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
    }

    private var card: some View {
        VStack(spacing: 0) {
            headerBar

            VStack(spacing: 0) {
                catPreviewStage
                    .padding(.top, 20)

                statusRow
                    .padding(.top, 16)

                categoryTabs
                    .padding(.top, 20)

                itemGrid
                    .padding(.top, 16)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .background(Color.white)
        .cornerRadius(25)
    }

    private var headerBar: some View {
        HStack(spacing: 8) {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.black)
            }
            .buttonStyle(.plain)

            Image("catmgmt_icon_shop")
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)

            Text("상점")
                .font(.pretendard(15, .semibold))
                .foregroundColor(.black)

            Spacer()

            HStack(spacing: 4) {
                Image(systemName: "key.fill")
                Text("\(store.keys)")
            }
            .font(.pretendard(13, .semibold))
            .foregroundColor(.black)
        }
        .padding(.horizontal, 16)
        .frame(height: 48)
        .background(Color.duplicateCheckBg)
        .clipShape(.rect(topLeadingRadius: 25, topTrailingRadius: 25))
    }

    private var catPreviewStage: some View {
        ZStack(alignment: .bottom) {
            Image(displayedInteriorImage)
                .resizable()
                .frame(width: 207, height: 32)

            VStack(spacing: 0) {
                if let iconName = displayedAccessoryIconName {
                    Image(systemName: iconName)
                        .font(.system(size: 32))
                        .foregroundColor(.primaryBrown)
                        .offset(y: 12)
                }

                Image("cat_black")
                    .resizable()
                    .interpolation(.none)
                    .frame(width: 140, height: 108)
            }
            .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity)
    }

    private var statusRow: some View {
        HStack {
            if let statusText {
                Text(statusText)
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 16)
                    .frame(height: 31)
                    .background(Capsule().fill(Color(white: 0.933)))
            } else {
                Spacer().frame(height: 31)
            }

            Spacer()

            Button(action: purchaseSelectedItem) {
                Text("구매")
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(isPurchaseEnabled ? .black : .white)
                    .padding(.horizontal, 20)
                    .frame(height: 31)
                    .background(Capsule().fill(isPurchaseEnabled ? Color.spendingAccentYellow : Color.spendingProgressTrack))
            }
            .buttonStyle(.plain)
            .disabled(!isPurchaseEnabled)
        }
    }

    private var categoryTabs: some View {
        HStack(spacing: 8) {
            ForEach(ShopCategory.allCases) { category in
                Button(action: {
                    selectedCategory = category
                    selectedItemID = nil
                    justPurchasedID = nil
                }) {
                    Text(category.rawValue)
                        .font(.pretendard(15, .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(selectedCategory == category ? Color.duplicateCheckBg : Color.clear)
                                .overlay(
                                    Capsule().stroke(selectedCategory == category ? Color.clear : Color.spendingProgressTrack, lineWidth: 1)
                                )
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var itemGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 3), spacing: 16) {
            ForEach(store.items(in: selectedCategory)) { item in
                ShopItemCard(
                    item: item,
                    isOwned: store.isOwned(item),
                    isSelected: selectedItemID == item.id
                )
                .onTapGesture {
                    guard item.isRevealed else { return }
                    selectedItemID = item.id
                    justPurchasedID = nil
                }
            }
        }
    }

    private var previewItem: ShopItem? {
        guard let selectedItemID else { return nil }
        return CatInventoryStore.items.first { $0.id == selectedItemID }
    }

    private var displayedAccessoryIconName: String? {
        if let previewItem, previewItem.category == .accessory {
            return previewItem.previewIconName
        }
        return store.equippedAccessoryIconName
    }

    private var displayedInteriorImage: String {
        if let previewItem, previewItem.category == .interior {
            return CatInventoryStore.interiorImageName(for: previewItem.id)
        }
        return store.equippedInteriorImageName
    }

    private var statusText: String? {
        if justPurchasedID != nil { return "구매 완료" }
        if selectedItemID != nil { return "미리보기 적용 중..." }
        return nil
    }

    private var isPurchaseEnabled: Bool {
        guard let previewItem, previewItem.isRevealed, !store.isOwned(previewItem) else { return false }
        return store.keys >= previewItem.price
    }

    private func purchaseSelectedItem() {
        guard let previewItem else { return }
        if store.purchase(previewItem) {
            justPurchasedID = previewItem.id
        }
    }
}

// 상점 아이템 그리드 카드
private struct ShopItemCard: View {
    let item: ShopItem
    let isOwned: Bool
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 8) {
            if item.isRevealed {
                Image(systemName: item.previewIconName ?? "shippingbox.fill")
                    .font(.system(size: 24))
                    .foregroundColor(.primaryBrown)
            } else {
                Circle()
                    .fill(Color(white: 0.851))
                    .frame(width: 24, height: 24)
            }

            Text(item.isRevealed ? item.name : "?")
                .font(.pretendard(12, .semibold))
                .foregroundColor(.black)

            if isOwned {
                Text("보유 중")
                    .font(.pretendard(10, .semibold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 10)
                    .frame(height: 16)
                    .background(Capsule().fill(Color.duplicateCheckBg))
            } else {
                HStack(spacing: 2) {
                    Image(systemName: "key.fill")
                    Text(item.isRevealed ? "\(item.price)" : "?")
                }
                .font(.pretendard(10, .semibold))
                .foregroundColor(.black)
                .padding(.horizontal, 10)
                .frame(height: 16)
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.primaryBrown : Color.spendingProgressTrack, lineWidth: 1)
                )
        )
    }
}

#Preview {
    NavigationStack {
        CatShopView(store: CatInventoryStore())
    }
}
