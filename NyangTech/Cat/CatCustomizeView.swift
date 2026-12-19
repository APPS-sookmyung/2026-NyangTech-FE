import SwiftUI

/// 고양이 관리 > 커스텀: 보유한 아이템을 골라 장착
struct CatCustomizeView: View {
    @Environment(CatCareStore.self) private var store
    var onOpenShop: () -> Void = {}

    @State private var category: ItemCategory = .interior
    /// 미리보기 중인 방석 / 액세서리 (nil이면 현재 장착 상태)
    @State private var previewCushionID: String?
    @State private var previewAccessoryID: String??
    @State private var showsEquipped = false

    private var cushionID: String { previewCushionID ?? store.equippedCushionID }
    private var accessoryID: String? {
        if let previewAccessoryID { return previewAccessoryID }
        return store.equippedAccessoryID
    }

    private var hasChanges: Bool {
        cushionID != store.equippedCushionID || accessoryID != store.equippedAccessoryID
    }

    private var ownedItems: [CatItem] {
        CatItem.all.filter { $0.category == category && store.isOwned($0) }
    }

    var body: some View {
        CatCareSubpage(
            icon: "icon_custom_on_yellow",
            iconSize: CGSize(width: 22.463, height: 24.732),
            title: "커스텀",
            statusText: showsEquipped ? "장착 완료" : nil
        ) {
            CatActionButton(title: "완료", isEnabled: hasChanges, action: applyChanges)
        } content: {
            CatRoomView(
                groundImage: store.item(id: cushionID)?.groundImage ?? "cat_ground_gray",
                accessoryImage: store.item(id: accessoryID)?.wearableImage
            )
            .padding(.top, 35)

            ItemCategoryChips(selection: $category)
                .padding(.top, 51)

            itemRow
                .padding(.top, 16)
        }
    }

    private var itemRow: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(97), spacing: 15), count: 3), spacing: 15) {
            ForEach(ownedItems) { item in
                itemCard(item)
            }
            shopShortcutCard
        }
    }

    private func isSelected(_ item: CatItem) -> Bool {
        switch item.category {
        case .interior: return item.id == cushionID
        case .accessory: return item.id == accessoryID
        case .food, .toy: return false
        }
    }

    private func itemCard(_ item: CatItem) -> some View {
        Button {
            select(item)
        } label: {
            VStack(spacing: 16) {
                Image(item.thumbnail)
                    .resizable()
                    .interpolation(.none)
                    .frame(width: item.thumbnailSize.width, height: item.thumbnailSize.height)

                Text(item.name)
                    .font(.pretendard(12, .semibold))
                    .foregroundColor(.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(height: 16)
            }
            // 방석 썸네일(높이 11): 위 32 / 아래 24 여백
            .padding(.top, item.thumbnailSize.height > 20 ? 20 : 32)
            .frame(width: 97, height: 97, alignment: .top)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(isSelected(item) ? Color.primaryBrown : Color.lockedGray, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var shopShortcutCard: some View {
        Button(action: onOpenShop) {
            VStack(spacing: 11) {
                Image("icon_plus_circle")
                    .resizable()
                    .frame(width: 24, height: 24)
                Text("상점으로")
                    .font(.pretendard(12, .semibold))
                    .foregroundColor(.black)
                    .frame(height: 16)
            }
            .frame(width: 97, height: 97)
            .background(RoundedRectangle(cornerRadius: 20).fill(Color.lockedGray))
        }
        .buttonStyle(.plain)
    }

    private func select(_ item: CatItem) {
        showsEquipped = false
        switch item.category {
        case .interior:
            previewCushionID = item.id
        case .accessory:
            // 이미 고른 액세서리를 다시 누르면 벗기
            previewAccessoryID = .some(accessoryID == item.id ? nil : item.id)
        case .food, .toy:
            break
        }
    }

    private func applyChanges() {
        store.equippedCushionID = cushionID
        store.equippedAccessoryID = accessoryID
        previewCushionID = nil
        previewAccessoryID = nil
        showsEquipped = true
    }
}

#Preview {
    NavigationStack {
        CatCustomizeView()
    }
    .environment(CatCareStore())
}
