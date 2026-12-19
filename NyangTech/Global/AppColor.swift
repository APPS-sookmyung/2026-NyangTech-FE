//
//  AppColor.swift
//  NyangTech
//
//  Created by 우채아 on 8/10/26.
//

// Color+Extensions.swift
import SwiftUI

extension Color {
    // Brand Colors
    static let appBackground = Color(red: 0.99, green: 0.97, blue: 0.92)
    static let primaryBrown = Color(red: 0.39, green: 0.29, blue: 0.24)
    static let subText = Color(red: 0.30, green: 0.27, blue: 0.27)
    static let borderLine = Color(red: 0.69, green: 0.65, blue: 0.66)
    
    // Button Colors
    static let googleButtonBg = Color(red: 0.95, green: 0.95, blue: 0.95)
    static let duplicateCheckBg = Color(red: 1.0, green: 0.94, blue: 0.70)

    // Settings Screen Colors
    static let settingsTitleText = Color(red: 0.10, green: 0.11, blue: 0.11)
    static let avatarPlaceholder = Color(red: 0.85, green: 0.85, blue: 0.85)
    static let settingsCardDivider = Color(red: 0.81, green: 0.77, blue: 0.77).opacity(0.1)

    // Spending Screen Colors
    static let spendingAccentYellow = Color(red: 1.0, green: 0.808, blue: 0.353)
    static let spendingMutedText = Color(red: 0.616, green: 0.616, blue: 0.616)
    static let spendingProgressTrack = Color(red: 0.827, green: 0.820, blue: 0.800)
    static let spendingSubText = Color(red: 0.267, green: 0.267, blue: 0.267)
    static let spendingPlaceholder = Color(red: 0.812, green: 0.769, blue: 0.773)

    // Cat Management Screen Colors
    static let catLocked = Color(red: 0.761, green: 0.753, blue: 0.725)
}

extension Color {
    // Home Colors
    static let lineGray = Color(red: 0.83, green: 0.82, blue: 0.80)        // #D3D1CC
    static let happyYellow = Color(red: 1.0, green: 0.81, blue: 0.35)      // #FFCE5A
    static let goodGreen = Color(red: 0.44, green: 0.88, blue: 0.39)       // #6FE063
    static let warningRed = Color(red: 1.0, green: 0.26, blue: 0.26)       // #FF4343
}
