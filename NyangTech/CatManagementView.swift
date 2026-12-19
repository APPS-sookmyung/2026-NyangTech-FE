//
//  CatManagementView.swift
//  NyangTech
//

import SwiftUI

struct CatCollectionItem: Identifiable {
    let id = UUID()
    let name: String
    let isUnlocked: Bool
    let isRare: Bool
    let statusText: String
}

struct CatManagementView: View {
    @StateObject private var inventory = CatInventoryStore()

    private let activeCatName = "미미"
    private let activeCatLevel = 3
    private let activeCatExpFraction = 0.74

    private let collection: [CatCollectionItem] = [
        CatCollectionItem(name: "미미", isUnlocked: true, isRare: false, statusText: "육성 중"),
        CatCollectionItem(name: "고양이 B", isUnlocked: false, isRare: false, statusText: "잠김"),
        CatCollectionItem(name: "고양이 C", isUnlocked: false, isRare: false, statusText: "잠김"),
        CatCollectionItem(name: "고양이 D", isUnlocked: false, isRare: false, statusText: "잠김"),
        CatCollectionItem(name: "고양이 E", isUnlocked: false, isRare: false, statusText: "잠김"),
        CatCollectionItem(name: "희귀 고양이 A", isUnlocked: false, isRare: true, statusText: "잠김")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    HomeHeaderView(title: "고양이 관리")
                        .padding(.top, 2)

                    catStatusCard
                        .padding(.top, 39)

                    collectionSection
                        .padding(.top, 32)
                        .padding(.bottom, 110)
                }
                .padding(.horizontal, 24)
            }
            .scrollIndicators(.hidden)
            .background(Color.appBackground.ignoresSafeArea())
        }
    }

    // 고양이 상태 카드 (이름 · 레벨 · 경험치 · 커스텀/상점 버튼 · 고양이 이미지)
    private var catStatusCard: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 19) {
                HStack(spacing: 8) {
                    Text(activeCatName)
                        .font(.pretendard(20, .bold))
                        .foregroundColor(.black)

                    Text("Lv.\(activeCatLevel)")
                        .font(.pretendard(15, .semibold))
                        .foregroundColor(.black)

                    ProgressBar(progress: activeCatExpFraction, fillColor: .spendingAccentYellow, height: 10, cornerRadius: 5)
                        .frame(width: 73)
                }

                HStack(spacing: 16) {
                    NavigationLink(destination: CatCustomizeView(store: inventory)) {
                        actionButtonLabel(icon: "catmgmt_icon_custom", iconSize: CGSize(width: 18, height: 20), title: "커스텀")
                    }
                    .buttonStyle(.plain)

                    NavigationLink(destination: CatShopView(store: inventory)) {
                        actionButtonLabel(icon: "catmgmt_icon_shop", iconSize: CGSize(width: 16, height: 16), title: "상점")
                    }
                    .buttonStyle(.plain)
                }
            }

            Spacer(minLength: 0)

            ZStack(alignment: .top) {
                Image("cat_black")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 87, height: 67)

                if let iconName = inventory.equippedAccessoryIconName {
                    Image(systemName: iconName)
                        .font(.system(size: 16))
                        .foregroundColor(.primaryBrown)
                        .offset(y: -8)
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(25)
    }

    private func actionButtonLabel(icon: String, iconSize: CGSize, title: String) -> some View {
        HStack(spacing: 10) {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: iconSize.width, height: iconSize.height)

            Text(title)
                .font(.pretendard(15, .semibold))
                .foregroundColor(.black)
        }
    }

    // 고양이 컬렉션 섹션 (탭 라벨 + 3x2 그리드 + 페이지 인디케이터)
    private var collectionSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("고양이 컬렉션")
                .font(.pretendard(12, .semibold))
                .foregroundColor(.black)
                .padding(.horizontal, 16)
                .frame(height: 32)
                .background(Color.duplicateCheckBg)
                .clipShape(.rect(topLeadingRadius: 25, topTrailingRadius: 25))

            VStack(spacing: 16) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 16) {
                    ForEach(collection) { cat in
                        CatCollectionCard(cat: cat)
                    }
                }

                pageIndicator
            }
            .padding(24)
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(.rect(bottomLeadingRadius: 25, bottomTrailingRadius: 25, topTrailingRadius: 25))
        }
    }

    private var pageIndicator: some View {
        HStack(spacing: 6) {
            Circle().fill(Color.primaryBrown).frame(width: 6, height: 6)
            Circle().fill(Color.spendingProgressTrack).frame(width: 6, height: 6)
        }
    }
}

// 컬렉션 그리드의 개별 고양이 카드
private struct CatCollectionCard: View {
    let cat: CatCollectionItem

    var body: some View {
        VStack(spacing: 8) {
            if cat.isUnlocked {
                Image("cat_black")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 37)
            } else {
                Image(cat.isRare ? "catmgmt_icon_rare" : "catmgmt_icon_lock")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 36)
            }

            Text(cat.name)
                .font(.pretendard(12, .semibold))
                .foregroundColor(cat.isUnlocked ? .black : .white)
                .multilineTextAlignment(.center)

            Text(cat.statusText)
                .font(.pretendard(10, .semibold))
                .foregroundColor(cat.isUnlocked ? .black : .white)
                .padding(.horizontal, 10)
                .frame(height: 16)
                .background(Capsule().fill(cat.isUnlocked ? Color.spendingAccentYellow : Color.catLocked))
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 17)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(cat.isUnlocked ? Color.white : Color.catLocked)
                .overlay(
                    RoundedRectangle(cornerRadius: 25)
                        .stroke(cat.isUnlocked ? Color.spendingProgressTrack : Color.catLocked, lineWidth: 1)
                )
        )
    }
}

#Preview {
    CatManagementView()
}
