import SwiftUI

/// 말풍선
struct SpeechBubble: View {
    let text: String
    var showsOnlineDot: Bool = false
    var height: CGFloat? = nil

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                if showsOnlineDot {
                    Image("status_dot_green")
                        .resizable()
                        .frame(width: 12, height: 12)
                }
                Text(text)
                    .font(.pretendard(15, .semibold))
                    .foregroundColor(.black)
                    .lineLimit(1)
                    .frame(height: 15)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .frame(height: height)
            .background(
                RoundedRectangle(cornerRadius: 30)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 30)
                            .strokeBorder(Color.lineGray, lineWidth: 1)
                    )
            )

            // 꼬리: 테두리 있는 꼬리 위에 흰 꼬리를 덮어 말풍선과의 이음새를 가림
            ZStack {
                Image("bubble_tail_stroke")
                    .resizable()
                    .frame(width: 13.746, height: 9.891)
                Image("bubble_tail_fill")
                    .resizable()
                    .frame(width: 10.279, height: 7.891)
            }
            .scaleEffect(x: 1, y: -1)
            .frame(width: 10.279, height: 7.891)
            .offset(y: -1)
        }
    }
}

/// 말풍선 + 고양이 + 바닥 (홈 중앙 영역)
struct CatStageView: View {
    let message: String
    let catImage: String
    let groundImage: String
    var showsOnlineDot: Bool = false
    var bubbleHeight: CGFloat? = nil
    /// 말풍선 꼬리 끝 ~ 고양이 상단 간격
    var bubbleToCatSpacing: CGFloat
    /// 고양이 하단이 바닥 하단보다 위에 있는 거리
    var catBottomInset: CGFloat
    var catOffsetX: CGFloat
    var catImageWidth: CGFloat = 207

    var body: some View {
        VStack(spacing: bubbleToCatSpacing) {
            SpeechBubble(text: message, showsOnlineDot: showsOnlineDot, height: bubbleHeight)

            ZStack(alignment: .bottom) {
                Image(groundImage)
                    .resizable()
                    .frame(width: 293, height: 46)

                Image(catImage)
                    .resizable()
                    .interpolation(.none)
                    .frame(width: catImageWidth, height: 160)
                    .frame(width: 207, height: 160)
                    .offset(x: catOffsetX)
                    .padding(.bottom, catBottomInset)
            }
        }
    }
}

#Preview {
    CatStageView(
        message: "완벽한 예산 관리다냥! 오늘 기분 최고!",
        catImage: "cat_black",
        groundImage: "cat_ground_gray",
        bubbleHeight: 40,
        bubbleToCatSpacing: 28,
        catBottomInset: 23,
        catOffsetX: 10
    )
    .frame(maxWidth: .infinity)
    .background(Color.appBackground)
}
