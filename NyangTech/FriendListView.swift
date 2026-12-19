//
//  FriendListView.swift
//  NyangTech
//

import SwiftUI

struct FriendListItem: Identifiable, Hashable {
    let id = UUID()
    let ownerName: String
    let catName: String
    let catPortraitImageName: String
    let moodColor: Color

    static func == (lhs: FriendListItem, rhs: FriendListItem) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

struct FriendListView: View {
    @State private var searchText: String = ""
    @State private var selectedFriend: FriendListItem?

    private let friends: [FriendListItem] = [
        FriendListItem(ownerName: "다연", catName: "레이", catPortraitImageName: "friend_cat_rei", moodColor: .goodGreen),
        FriendListItem(ownerName: "하은", catName: "코코", catPortraitImageName: "cat_black", moodColor: .happyYellow),
        FriendListItem(ownerName: "빈", catName: "쿄", catPortraitImageName: "friend_cat_kyo", moodColor: Color.orange)
    ]

    private var filteredFriends: [FriendListItem] {
        guard !searchText.isEmpty else { return friends }
        return friends.filter { $0.ownerName.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    HomeHeaderView(title: "친구")
                        .padding(.top, 2)

                    titleRow
                        .padding(.top, 46)

                    searchBar
                        .padding(.top, 24)

                    Text("추가된 친구 \(friends.count)")
                        .font(.pretendard(12, .semibold))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 32)
                        .padding(.bottom, 12)

                    VStack(spacing: 16) {
                        ForEach(filteredFriends) { friend in
                            FriendRow(friend: friend) {
                                selectedFriend = friend
                            }
                        }
                    }
                    .padding(.bottom, 110)
                }
                .padding(.horizontal, 24)
            }
            .scrollIndicators(.hidden)
            .background(Color.appBackground.ignoresSafeArea())
            .navigationDestination(item: $selectedFriend) { friend in
                FriendHomeView(friend: FriendHome(
                    ownerName: friend.ownerName,
                    catName: friend.catName,
                    catLevel: 3,
                    statusMessage: "좋은 하루!",
                    monthlySummary: "이번 달엔 \(friend.ownerName) 집사님의 저축 금액이 20%나 증가했어요.\n절약하는 습관을 잘 유지하는 중이에요.",
                    catAdvice: "알뜰한 소비생활을 잘 유지 중인 친구를 위해 따뜻한 격려와 함께 간식을 선물해보는 건 어떨까요?"
                ))
            }
        }
    }

    private var titleRow: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 10) {
                Text("친구 목록")
                    .font(.pretendard(20, .bold))
                    .foregroundColor(.black)

                Text("친구 집사들의 현황을 둘러보세요.")
                    .font(.pretendard(15, .regular))
                    .foregroundColor(.black)
            }

            Spacer()

            Button(action: {
                // 친구 추가 동작
            }) {
                HStack(spacing: 6) {
                    Image("friend_icon_add")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 15, height: 18)

                    Text("친구 추가")
                        .font(.pretendard(15, .semibold))
                        .foregroundColor(.black)
                }
                .padding(.horizontal, 17)
                .frame(height: 32)
                .background(Capsule().fill(Color.spendingAccentYellow))
            }
            .buttonStyle(.plain)
        }
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image("friend_icon_search")
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
                .foregroundColor(.primaryBrown)

            TextField("닉네임 검색", text: $searchText)
                .font(.pretendard(15, .regular))
        }
        .padding(.horizontal, 24)
        .frame(height: 48)
        .background(Capsule().fill(Color.duplicateCheckBg))
    }
}

// 친구 목록의 개별 행
private struct FriendRow: View {
    let friend: FriendListItem
    let onTapVisit: () -> Void

    var body: some View {
        HStack(spacing: 24) {
            Image(friend.catPortraitImageName)
                .resizable()
                .scaledToFill()
                .frame(width: 46, height: 37)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 8) {
                Text("\(Text(friend.ownerName).font(.pretendard(15, .semibold))) 집사님")
                    .font(.pretendard(15, .regular))
                    .foregroundColor(.black)

                HStack(spacing: 6) {
                    Text("고양이 \(Text(friend.catName).font(.pretendard(12, .semibold)))의 기분")
                        .font(.pretendard(12, .regular))
                        .foregroundColor(.black)

                    Circle()
                        .fill(friend.moodColor)
                        .frame(width: 12, height: 12)
                }
            }

            Spacer()

            Button(action: onTapVisit) {
                VStack(spacing: 2) {
                    Image("friend_icon_visit")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 14.6, height: 15)

                    Text("방문")
                        .font(.pretendard(10, .semibold))
                        .foregroundColor(.black)
                }
                .frame(width: 48, height: 48)
                .background(Circle().fill(Color.duplicateCheckBg))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .frame(height: 80)
        .background(Color.white)
        .cornerRadius(40)
    }
}

#Preview {
    FriendListView()
}
