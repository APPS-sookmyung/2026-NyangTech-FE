import SwiftUI

/// 고양이 관리 > 상점: 아이템 미리보기 후 열쇠로 구매
struct CatShopView: View {
    @Environment(CatCareStore.self) private var store

    @State private var category: ItemCategory = .accessory
    @State private var selectedItemID: String?
    @State private var showsPurchaseConfirm = false
    @State private var justPurchased = false

    private let slotCount = 9

    private var selectedItem: CatItem? { store.item(id: selectedItemID) }

    /// 지금 고른 아이템을 살 수 있는지 (미보유 + 열쇠 충분)
    private var canPurchase: Bool {
        guard let selectedItem else { return false }
        return !store.isOwned(selectedItem) && store.keys >= selectedItem.price
    }

    private var statusText: String? {
        if justPurchased { return "구매 완료" }
        if let selectedItem, !store.isOwned(selectedItem) { return "미리보기 적용 중..." }
        return nil
    }

    private var shopItems: [CatItem] {
        CatItem.all.filter { $0.category == category && $0.price > 0 }
    }

    // 미리보기: 고른 아이템을 고양이에 입혀 보여줌
    private var previewGround: String {
        if let selectedItem, let ground = selectedItem.groundImage { return ground }
        return store.equippedCushion.groundImage ?? "cat_ground_gray"
    }

    private var previewAccessory: String? {
        if let selectedItem, let wearable = selectedItem.wearableImage { return wearable }
        return store.equippedAccessory?.wearableImage
    }

    var body: some View {
        CatCareSubpage(
            icon: "icon_shop",
            iconSize: CGSize(width: 20, height: 19.5),
            title: "상점",
            statusText: statusText
        ) {
            CatActionButton(title: "구매", isEnabled: canPurchase) {
                showsPurchaseConfirm = true
            }
        } content: {
            CatRoomView(groundImage: previewGround, accessoryImage: previewAccessory)
                .padding(.top, 35)

            ItemCategoryChips(selection: $category)
                .padding(.top, 48)

            itemGrid
                .padding(.top, 24)
        }
        .overlay {
            if showsPurchaseConfirm, let selectedItem {
                PurchaseConfirmPopup(
                    item: selectedItem,
                    onConfirm: { confirmPurchase(selectedItem) },
                    onCancel: { showsPurchaseConfirm = false }
                )
            }
        }
        .onChange(of: category) {
            selectedItemID = nil
            justPurchased = false
        }
    }

    private var itemGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(97), spacing: 16), count: 3), spacing: 16) {
            ForEach(0..<slotCount, id: \.self) { index in
                if index < shopItems.count {
                    itemCard(shopItems[index])
                } else {
                    unknownCard
                }
            }
        }
    }

    private func itemCard(_ item: CatItem) -> some View {
        let isSelected = item.id == selectedItemID
        return Button {
            selectedItemID = item.id
            justPurchased = false
        } label: {
            shopCard(isSelected: isSelected) {
                Image(item.thumbnail)
                    .resizable()
                    .interpolation(.none)
                    .frame(width: item.thumbnailSize.width, height: item.thumbnailSize.height)
                    .frame(height: 25)
            } name: {
                Text(item.name)
            } footer: {
                if store.isOwned(item) {
                    Text("보유 중")
                        .font(.pretendard(10, .semibold))
                        .foregroundColor(.black)
                        .frame(width: 56, height: 16)
                        .background(Capsule().fill(Color.softYellow))
                } else {
                    priceLabel("\(item.price)")
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var unknownCard: some View {
        shopCard(isSelected: false) {
            Image("item_placeholder")
                .resizable()
                .frame(width: 24, height: 24)
                .frame(height: 25)
        } name: {
            Text("?")
        } footer: {
            priceLabel("?")
        }
    }

    private func priceLabel(_ price: String) -> some View {
        Text("🔑 \(price)")
            .font(.pretendard(10, .semibold))
            .foregroundColor(.black)
            .frame(height: 16)
    }

    private func shopCard<Thumb: View, Name: View, Footer: View>(
        isSelected: Bool,
        @ViewBuilder thumbnail: () -> Thumb,
        @ViewBuilder name: () -> Name,
        @ViewBuilder footer: () -> Footer
    ) -> some View {
        VStack(spacing: 8) {
            thumbnail()
            name()
                .font(.pretendard(12, .semibold))
                .foregroundColor(.black)
                .frame(height: 16)
            footer()
        }
        .padding(.top, 10)
        .frame(width: 97, height: 97, alignment: .top)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color.white))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(isSelected ? Color.primaryBrown : Color.lineGray, lineWidth: 1)
        )
    }

    private func confirmPurchase(_ item: CatItem) {
        showsPurchaseConfirm = false
        if store.purchase(item) {
            justPurchased = true
        }
    }
}

/// 구매 확인 팝업
struct PurchaseConfirmPopup: View {
    let item: CatItem
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.001)
                .ignoresSafeArea()
                .onTapGesture(perform: onCancel)

            VStack(spacing: 0) {
                Image(item.wearableImage ?? item.thumbnail)
                    .resizable()
                    .interpolation(.none)
                    .scaledToFit()
                    .frame(width: 90, height: 62)

                Text("열쇠 🔑 \(item.price)개를 사용해\n‘\(item.name)’을 구매할까요?")
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.top, 14)

                HStack(spacing: 24) {
                    popupButton("네", color: .happyYellow, action: onConfirm)
                    popupButton("아니요", color: .lineGray, action: onCancel)
                }
                .padding(.top, 19)
            }
            .padding(.top, 35)
            .padding(.bottom, 36)
            .frame(width: 355)
            .popupCard()
        }
    }

    private func popupButton(_ title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.pretendard(15, .semibold))
                .foregroundColor(.black)
                .frame(height: 15)
                .padding(.horizontal, 20)
                .padding(.vertical, 8)
                .background(Capsule().fill(color))
        }
        .buttonStyle(.plain)
    }
}

#Preview("상점") {
    NavigationStack {
        CatShopView()
    }
    .environment(CatCareStore())
}

#Preview("구매 확인 팝업") {
    PurchaseConfirmPopup(item: .ribbon, onConfirm: {}, onCancel: {})
        .background(Color.appBackground)
}
