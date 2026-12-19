import SwiftUI

enum CatCareRoute: Hashable {
    case customize
    case shop
}

/// 고양이 관리 메인: 고양이 정보 카드 + 고양이 컬렉션
struct CatCareView: View {
    @Environment(CatCareStore.self) private var store
    @Binding var path: [CatCareRoute]

    @State private var collectionPage = 0
    @State private var popupCat: CollectionCat?

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                HomeHeaderView(title: "고양이 관리")
                    .padding(.top, 2)

                profileCard
                    .padding(.top, 32)

                collectionSection
                    .padding(.top, 40)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 24)
        }
        .scrollIndicators(.hidden)
        .background(Color.appBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .overlay {
            if let popupCat {
                CollectionCatPopup(cat: popupCat) { self.popupCat = nil }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: popupCat)
    }

    // MARK: - 고양이 정보 카드

    private var profileCard: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 0) {
                    Text(store.catName)
                        .font(.pretendard(20, .bold))
                    Text("Lv.\(store.catLevel)")
                        .font(.pretendard(15, .semibold))
                        .padding(.leading, 8)
                    happinessBar
                        .padding(.leading, 9)
                }
                .foregroundColor(.black)
                .frame(height: 20)

                HStack(spacing: 23) {
                    menuButton(icon: "icon_custom", size: CGSize(width: 22.463, height: 24.732), title: "커스텀") {
                        path.append(.customize)
                    }
                    menuButton(icon: "icon_shop", size: CGSize(width: 20, height: 19.5), title: "상점") {
                        path.append(.shop)
                    }
                }
                .padding(.top, 18)
            }
            .padding(.top, 28)

            Spacer(minLength: 0)

            Image("cat_black")
                .resizable()
                .interpolation(.none)
                .frame(width: 87, height: 67)
                .padding(.top, 28)
        }
        .padding(.leading, 32)
        .padding(.trailing, 37)
        .frame(height: 120, alignment: .top)
        .background(RoundedRectangle(cornerRadius: 25).fill(Color.white))
    }

    private var happinessBar: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 5)
                .fill(Color.lineGray)
            UnevenRoundedRectangle(topLeadingRadius: 5, bottomLeadingRadius: 5)
                .fill(Color.happyYellow)
                .frame(width: 73 * min(max(store.happiness, 0), 1))
        }
        .frame(width: 73, height: 10)
    }

    private func menuButton(icon: String, size: CGSize, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(icon)
                    .resizable()
                    .frame(width: size.width, height: size.height)
                Text(title)
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(.black)
            }
            .frame(height: 31)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 고양이 컬렉션

    private var collectionSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("고양이 컬렉션")
                .font(.pretendard(12, .semibold))
                .foregroundColor(.black)
                .frame(width: 121, height: 32)
                .background(
                    UnevenRoundedRectangle(topLeadingRadius: 25, topTrailingRadius: 25)
                        .fill(Color.softYellow)
                )

            VStack(spacing: 24) {
                TabView(selection: $collectionPage) {
                    ForEach(store.collectionPages.indices, id: \.self) { index in
                        collectionGrid(store.collectionPages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: 282)

                HStack(spacing: 8) {
                    ForEach(store.collectionPages.indices, id: \.self) { index in
                        Image(index == collectionPage ? "page_dot_active" : "page_dot_inactive")
                            .resizable()
                            .frame(width: 6, height: 6)
                    }
                }
            }
            .padding(.top, 24)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity)
            .background(
                UnevenRoundedRectangle(bottomLeadingRadius: 25, bottomTrailingRadius: 25, topTrailingRadius: 25)
                    .fill(Color.white)
            )
        }
    }

    private func collectionGrid(_ cats: [CollectionCat]) -> some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)
        return LazyVGrid(columns: columns, spacing: 16) {
            if cats.isEmpty {
                // 다음 고양이 준비 중 페이지
                comingSoonCell
                ForEach(0..<5, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Color.pillGray)
                        .frame(height: 133)
                }
            } else {
                ForEach(cats) { cat in
                    Button {
                        if cat.status != .raising { popupCat = cat }
                    } label: {
                        CollectionCatCell(cat: cat)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(width: 306)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private var comingSoonCell: some View {
        VStack(spacing: 8) {
            Text("?")
                .font(.pretendard(20, .semibold))
                .frame(width: 48, height: 36)
            Text("What’s Next?")
                .font(.pretendard(12, .semibold))
                .frame(height: 12)
            Text("새로운 고양이가\n오고 있어요!")
                .font(.pretendard(10, .semibold))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .frame(width: 74, height: 30)
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .frame(height: 133)
        .background(RoundedRectangle(cornerRadius: 25).fill(Color.lockedGray))
    }
}

/// 컬렉션 칸 하나
struct CollectionCatCell: View {
    let cat: CollectionCat

    private var isRaising: Bool { cat.status == .raising }

    var body: some View {
        VStack(spacing: 8) {
            switch cat.status {
            case .raising:
                Image(cat.image ?? "cat_black")
                    .resizable()
                    .interpolation(.none)
                    .frame(width: 48, height: 37)
            case .locked:
                Image("icon_lock")
                    .resizable()
                    .frame(width: 48, height: 36)
            case .rareLocked:
                Image("icon_rare_star")
                    .resizable()
                    .frame(width: 48, height: 36)
            }

            Text(cat.name)
                .font(.pretendard(12, .semibold))
                .foregroundColor(isRaising ? .black : .white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(height: 12)

            Text(isRaising ? "육성 중" : "잠김")
                .font(.pretendard(10, .semibold))
                .foregroundColor(isRaising ? .black : .white)
                .padding(.horizontal, 10)
                .frame(height: 16)
                .background(Capsule().fill(isRaising ? Color.happyYellow : Color.clear))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 133)
        .background(
            RoundedRectangle(cornerRadius: 25)
                .fill(isRaising ? Color.white : Color.lockedGray)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 25)
                .strokeBorder(isRaising ? Color.lineGray : Color.lockedGray, lineWidth: 1)
        )
    }
}

/// 잠긴 고양이를 눌렀을 때 가운데 뜨는 설명 팝업
struct CollectionCatPopup: View {
    let cat: CollectionCat
    let onDismiss: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.001)
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)

            switch cat.status {
            case .rareLocked:
                rarePopup
            default:
                Text("직전 고양이를 무사히 졸업시키면 해금할 수 있어요")
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 18)
                    .background(
                        Capsule()
                            .fill(Color.white)
                            .shadow(color: .black.opacity(0.25), radius: 6.5, x: 2, y: 4)
                    )
                    .onTapGesture(perform: onDismiss)
            }
        }
        .transition(.opacity)
    }

    private var rarePopup: some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 14) {
                Text(cat.name)
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)

                infoRow(title: "해금 조건", value: cat.unlockCondition ?? "-")
                infoRow(title: "현재 진행도", value: cat.progress ?? "-")
            }
            .padding(.horizontal, 24)
            .padding(.top, 22)
            .padding(.bottom, 24)
            .frame(width: 320)
            .popupCard()

            Button(action: onDismiss) {
                Text("확인")
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(.black)
                    .frame(height: 15)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
                    .background(
                        Capsule()
                            .fill(Color.happyYellow)
                            .shadow(color: .black.opacity(0.2), radius: 4, x: 1, y: 2)
                    )
            }
            .buttonStyle(.plain)
        }
    }

    private func infoRow(title: String, value: String) -> some View {
        HStack(spacing: 20) {
            Text(title)
                .font(.pretendard(15, .semibold))
                .foregroundColor(.black)
                .padding(.horizontal, 24)
                .frame(height: 36)
                .background(Capsule().fill(Color.pillGray))
            Text(value)
                .font(.pretendard(15, .regular))
                .foregroundColor(.black)
        }
    }
}

#Preview {
    NavigationStack {
        CatCareView(path: .constant([]))
    }
    .environment(CatCareStore())
}
