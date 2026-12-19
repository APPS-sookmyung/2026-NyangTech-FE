import SwiftUI

/// 테두리 트랙 + 왼쪽만 둥근 채움 막대 (행복도 / 예산 막대)
struct ProgressBar: View {
    let progress: Double
    let fillColor: Color
    var height: CGFloat = 14
    var cornerRadius: CGFloat = 8

    var body: some View {
        GeometryReader { proxy in
            let clamped = min(max(progress, 0), 1)
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(Color.lineGray, lineWidth: 1)

                UnevenRoundedRectangle(
                    topLeadingRadius: cornerRadius,
                    bottomLeadingRadius: cornerRadius,
                    bottomTrailingRadius: clamped >= 1 ? cornerRadius : 0,
                    topTrailingRadius: clamped >= 1 ? cornerRadius : 0
                )
                .fill(fillColor)
                .frame(width: proxy.size.width * clamped)
            }
        }
        .frame(height: height)
    }
}

#Preview {
    VStack(spacing: 20) {
        ProgressBar(progress: 0.15, fillColor: .happyYellow)
        ProgressBar(progress: 0.74, fillColor: .primaryBrown, cornerRadius: 20)
    }
    .padding()
}
