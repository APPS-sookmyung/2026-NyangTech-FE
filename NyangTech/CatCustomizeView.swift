//
//  CatCustomizeView.swift
//  NyangTech
//

import SwiftUI

struct CatCustomizeView: View {
    @ObservedObject var store: CatInventoryStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedCategory: ShopCategory = .interior
    @State private var selectedItemID: String?
    @State private var justEquippedID: String?
    @State private var showsShop = false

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
        .navigationDestination(isPresented: $showsShop) {
            CatShopView(store: store)
        }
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

                itemRow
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

            Image("catmgmt_icon_custom")
                .resizable()
                .scaledToFit()
                .frame(width: 15, height: 17)

            Text("커스텀")
                .font(.pretendard(15, .semibold))
                .foregroundColor(.black)

            Spacer()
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

            Button(action: equipSelectedItem) {
                Text("완료")
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(isEquipEnabled ? .black : .white)
                    .padding(.horizontal, 20)
                    .frame(height: 31)
                    .background(Capsule().fill(isEquipEnabled ? Color.spendingAccentYellow : Color.spendingProgressTrack))
            }
            .buttonStyle(.plain)
            .disabled(!isEquipEnabled)
        }
    }

    private var categoryTabs: some View {
        HStack(spacing: 8) {
            ForEach(ShopCategory.allCases) { category in
                Button(action: {
                    selectedCategory = category
                    selectedItemID = nil
                    justEquippedID = nil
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

    private var itemRow: some View {
        HStack(spacing: 15) {
            ForEach(store.ownedItems(in: selectedCategory)) { item in
                CustomizeItemCard(item: item, isSelected: selectedItemID == item.id)
                    .onTapGesture {
                        selectedItemID = item.id
                        justEquippedID = nil
                    }
            }

            ShopLinkCard(action: { showsShop = true })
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
        if justEquippedID != nil { return "장착 완료" }
        return nil
    }

    private var isEquipEnabled: Bool {
        guard let previewItem else { return false }
        return !store.isEquipped(previewItem)
    }

    private func equipSelectedItem() {
        guard let previewItem else { return }
        store.equip(previewItem)
        justEquippedID = previewItem.id
    }
}

// 보유 아이템 카드 (커스터마이징 화면)
private struct CustomizeItemCard: View {
    let item: ShopItem
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 16) {
            if item.category == .interior {
                Capsule()
                    .fill(item.id == "cushion_pink" ? Color(red: 1.0, green: 0.69, blue: 0.79) : Color(red: 0.765, green: 0.753, blue: 0.714))
                    .frame(width: 65, height: 11)
            } else {
                Image(systemName: item.previewIconName ?? "shippingbox.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.primaryBrown)
            }

            Text(item.name)
                .font(.pretendard(12, .semibold))
                .foregroundColor(.black)
        }
        .padding(.horizontal, 16)
        .padding(.top, 32)
        .padding(.bottom, 24)
        .frame(width: 97, height: 97)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.primaryBrown : Color.catLocked, lineWidth: 1)
                )
        )
    }
}

// 상점으로 이동하는 카드
private struct ShopLinkCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 11) {
                ZStack {
                    Circle().fill(Color.white).frame(width: 24, height: 24)
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color.catLocked)
                }

                Text("상점으로")
                    .font(.pretendard(12, .semibold))
                    .foregroundColor(.black)
            }
            .padding(16)
            .frame(width: 97, height: 97)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.catLocked)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        CatCustomizeView(store: CatInventoryStore())
    }
}
