//
//  ComingSoonView.swift
//  NyangTech
//

import SwiftUI

// 아직 구현되지 않은 탭을 위한 임시 화면
struct ComingSoonView: View {
    let title: String

    var body: some View {
        VStack(spacing: 0) {
            HomeHeaderView(title: title)
                .padding(.top, 2)

            Spacer()

            Text("\(title) 화면은 준비 중이에요")
                .font(.pretendard(16, .semibold))
                .foregroundColor(.subText)

            Spacer()
        }
        .padding(.horizontal, 24)
        .background(Color.appBackground.ignoresSafeArea())
    }
}

#Preview {
    ComingSoonView(title: "고양이 관리")
}
