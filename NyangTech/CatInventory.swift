//
//  CatInventory.swift
//  NyangTech
//

import SwiftUI
import Combine

enum ShopCategory: String, CaseIterable, Identifiable {
    case food = "음식"
    case accessory = "액세서리"
    case interior = "인테리어"
    case toy = "장난감"

    var id: String { rawValue }
}

struct ShopItem: Identifiable {
    let id: String
    let category: ShopCategory
    let name: String
    let price: Int
    /// 아직 발견되지 않은(= "?") 아이템인지 여부
    let isRevealed: Bool
    /// 액세서리류 아이템을 고양이 위에 미리보기할 때 쓰는 SF Symbol 이름
    let previewIconName: String?
}

/// 고양이 상점 · 커스터마이징 화면이 공유하는 보유/장착 상태
final class CatInventoryStore: ObservableObject {
    @Published var keys: Int
    @Published var ownedItemIDs: Set<String>
    @Published var equippedAccessoryID: String?
    @Published var equippedInteriorID: String

    static let items: [ShopItem] = {
        var list: [ShopItem] = [
            ShopItem(id: "ribbon", category: .accessory, name: "리본", price: 0, isRevealed: true, previewIconName: "gift.fill"),
            ShopItem(id: "crown", category: .accessory, name: "왕관", price: 5, isRevealed: true, previewIconName: "star.fill"),
            ShopItem(id: "sunglasses", category: .accessory, name: "선글라스", price: 7, isRevealed: true, previewIconName: "sunglasses.fill"),
            ShopItem(id: "cushion_basic", category: .interior, name: "기본 방석", price: 0, isRevealed: true, previewIconName: nil),
            ShopItem(id: "cushion_pink", category: .interior, name: "분홍 도트 방석", price: 4, isRevealed: true, previewIconName: nil)
        ]

        for category in ShopCategory.allCases {
            let existingCount = list.filter { $0.category == category }.count
            for index in existingCount..<9 {
                list.append(
                    ShopItem(
                        id: "\(category.rawValue)_mystery_\(index)",
                        category: category,
                        name: "?",
                        price: 0,
                        isRevealed: false,
                        previewIconName: nil
                    )
                )
            }
        }

        return list
    }()

    init(keys: Int = 12, ownedItemIDs: Set<String> = ["ribbon", "cushion_basic", "cushion_pink"], equippedAccessoryID: String? = nil, equippedInteriorID: String = "cushion_basic") {
        self.keys = keys
        self.ownedItemIDs = ownedItemIDs
        self.equippedAccessoryID = equippedAccessoryID
        self.equippedInteriorID = equippedInteriorID
    }

    func items(in category: ShopCategory) -> [ShopItem] {
        Self.items.filter { $0.category == category }
    }

    func ownedItems(in category: ShopCategory) -> [ShopItem] {
        items(in: category).filter { isOwned($0) }
    }

    func isOwned(_ item: ShopItem) -> Bool {
        ownedItemIDs.contains(item.id)
    }

    func isEquipped(_ item: ShopItem) -> Bool {
        switch item.category {
        case .accessory: return equippedAccessoryID == item.id
        case .interior: return equippedInteriorID == item.id
        case .food, .toy: return false
        }
    }

    @discardableResult
    func purchase(_ item: ShopItem) -> Bool {
        guard item.isRevealed, !isOwned(item), keys >= item.price else { return false }
        keys -= item.price
        ownedItemIDs.insert(item.id)
        return true
    }

    func equip(_ item: ShopItem) {
        guard isOwned(item) else { return }
        switch item.category {
        case .accessory: equippedAccessoryID = item.id
        case .interior: equippedInteriorID = item.id
        case .food, .toy: break
        }
    }

    var equippedAccessoryIconName: String? {
        Self.items.first(where: { $0.id == equippedAccessoryID })?.previewIconName
    }

    var equippedInteriorImageName: String {
        equippedInteriorID == "cushion_pink" ? "cat_ground_brown" : "cat_ground_gray"
    }

    static func interiorImageName(for itemID: String) -> String {
        itemID == "cushion_pink" ? "cat_ground_brown" : "cat_ground_gray"
    }
}
