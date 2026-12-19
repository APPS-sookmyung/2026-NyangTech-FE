//
//  ProfileSettingsView.swift
//  NyangTech
//

import SwiftUI

struct ProfileSettingsView: View {
    @State private var nickname: String = "김집사"
    @State private var catName: String = "미미"
    private let email: String = "butler_kim@meow.com"

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                header
                    .padding(.top, 20)
                    .padding(.bottom, 32)

                profilePicture
                    .padding(.bottom, 32)

                VStack(alignment: .leading, spacing: 24) {
                    field(label: "NICKNAME / 닉네임") {
                        TextField("", text: $nickname)
                    }

                    field(label: "CAT NAME / 고양이 이름") {
                        TextField("", text: $catName)
                    }

                    field(label: "EMAIL / 계정 정보") {
                        Text(email)
                            .foregroundColor(.settingsTitleText)
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 110)
        }
        .scrollIndicators(.hidden)
        .background(Color.appBackground.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Button(action: { dismiss() }) {
                Image("settings_icon_chevron")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 7.4, height: 12)
                    .scaleEffect(x: -1, y: 1)
            }

            Text("프로필 설정")
                .font(.custom("Pretendard", size: 20).weight(.semibold))
                .foregroundColor(.black)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var profilePicture: some View {
        ZStack(alignment: .bottomTrailing) {
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.avatarPlaceholder)
                .frame(width: 96, height: 96)

            Button(action: {
                // 프로필 사진 편집 동작
            }) {
                Image("settings_icon_edit")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 13.5, height: 13.5)
                    .padding(6)
                    .background(Color.black)
                    .clipShape(Circle())
            }
            .offset(x: 7.5, y: 5.2)
        }
        .frame(maxWidth: .infinity)
    }

    private func field<Content: View>(label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(label)
                .font(.custom("Pretendard", size: 12))
                .tracking(1)
                .foregroundColor(.subText)

            content()
                .font(.custom("Pretendard", size: 15))
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Capsule().fill(Color.white))
        }
    }
}

#Preview {
    NavigationStack {
        ProfileSettingsView()
    }
}
