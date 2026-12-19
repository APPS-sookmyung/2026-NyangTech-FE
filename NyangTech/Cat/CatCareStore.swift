import SwiftUI
import Observation

// MARK: - 아이템

enum ItemCategory: String, CaseIterable, Identifiable {
    case food = "음식"
    case accessory = "액세서리"
    case interior = "인테리어"
    case toy = "장난감"

    var id: String { rawValue }
}

struct CatItem: Identifiable, Hashable {
    let id: String
    let name: String
    let category: ItemCategory
    /// 아이템 카드 썸네일
    let thumbnail: String
    let thumbnailSize: CGSize
    /// 구매에 필요한 열쇠 개수 (기본 아이템은 0)
    let price: Int

    /// 인테리어(방석): 고양이 아래 바닥 이미지
    var groundImage: String? = nil
    /// 액세서리: 고양이 위에 겹쳐 보일 이미지
    var wearableImage: String? = nil

    static let basicCushion = CatItem(
        id: "cushion_basic", name: "기본 방석", category: .interior,
        thumbnail: "cushion_basic_thumb", thumbnailSize: CGSize(width: 65, height: 11), price: 0,
        groundImage: "cat_ground_gray"
    )
    static let pinkDotCushion = CatItem(
        id: "cushion_pink_dots", name: "분홍 도트 방석", category: .interior,
        thumbnail: "cushion_pink_dots_thumb", thumbnailSize: CGSize(width: 65, height: 11), price: 5,
        groundImage: "ground_pink_dots"
    )
    static let ribbon = CatItem(
        id: "accessory_ribbon", name: "리본", category: .accessory,
        thumbnail: "accessory_ribbon", thumbnailSize: CGSize(width: 36, height: 25), price: 5,
        wearableImage: "accessory_ribbon"
    )
    static let strawHat = CatItem(
        id: "accessory_straw_hat", name: "밀짚모자", category: .accessory,
        thumbnail: "accessory_straw_hat", thumbnailSize: CGSize(width: 39, height: 25), price: 5,
        wearableImage: "accessory_straw_hat"
    )

    static let all: [CatItem] = [.basicCushion, .pinkDotCushion, .ribbon, .strawHat]
}

// MARK: - 고양이 컬렉션

struct CollectionCat: Identifiable, Hashable {
    enum Status: Hashable {
        case raising          // 육성 중
        case locked           // 잠김 (일반)
        case rareLocked       // 잠김 (희귀)
    }

    let id: String
    let name: String
    let status: Status
    var image: String? = nil
    /// 희귀 고양이 해금 조건
    var unlockCondition: String? = nil
    var progress: String? = nil
}

// MARK: - Store

/// 고양이 관리(컬렉션 · 커스텀 · 상점) 화면이 함께 쓰는 상태
@Observable
final class CatCareStore {
    var catName = "미미"
    var catLevel = 3
    /// 행복도 (0 ~ 1)
    var happiness = 0.74
    var keys = 10

    var ownedItemIDs: Set<String> = [CatItem.basicCushion.id, CatItem.pinkDotCushion.id]
    var equippedCushionID = CatItem.basicCushion.id
    var equippedAccessoryID: String? = nil

    /// 컬렉션 페이지 (한 페이지 6칸)
    let collectionPages: [[CollectionCat]] = [
        [
            CollectionCat(id: "mimi", name: "미미", status: .raising, image: "cat_black"),
            CollectionCat(id: "b", name: "고양이 B", status: .locked),
            CollectionCat(id: "c", name: "고양이 C", status: .locked),
            CollectionCat(id: "d", name: "고양이 D", status: .locked),
            CollectionCat(id: "e", name: "고양이 E", status: .locked),
            CollectionCat(id: "rare_a", name: "희귀 고양이 A", status: .rareLocked,
                          unlockCondition: "3개월 연속 예산 달성", progress: "0/3(개월)")
        ],
        [] // 다음 고양이 준비 중
    ]

    func item(id: String?) -> CatItem? {
        guard let id else { return nil }
        return CatItem.all.first { $0.id == id }
    }

    func isOwned(_ item: CatItem) -> Bool { ownedItemIDs.contains(item.id) }

    var equippedCushion: CatItem { item(id: equippedCushionID) ?? .basicCushion }
    var equippedAccessory: CatItem? { item(id: equippedAccessoryID) }

    @discardableResult
    func purchase(_ item: CatItem) -> Bool {
        guard !isOwned(item), keys >= item.price else { return false }
        keys -= item.price
        ownedItemIDs.insert(item.id)
        return true
    }

    func equip(_ item: CatItem) {
        switch item.category {
        case .interior: equippedCushionID = item.id
        case .accessory: equippedAccessoryID = item.id
        case .food, .toy: break
        }
    }
}
