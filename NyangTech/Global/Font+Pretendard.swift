import SwiftUI
import UIKit

extension Font {
    /// Pretendard 폰트. 앱에 폰트 파일이 번들되지 않은 경우 같은 굵기의 시스템 폰트로 대체한다.
    static func pretendard(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        guard let name = pretendardName(for: weight), UIFont(name: name, size: size) != nil else {
            return .system(size: size, weight: weight)
        }
        return .custom(name, size: size)
    }

    private static func pretendardName(for weight: Font.Weight) -> String? {
        switch weight {
        case .bold: return "Pretendard-Bold"
        case .semibold: return "Pretendard-SemiBold"
        case .medium: return "Pretendard-Medium"
        case .regular: return "Pretendard-Regular"
        default: return nil
        }
    }
}
