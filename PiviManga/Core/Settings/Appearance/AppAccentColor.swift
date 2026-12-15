//
//  AppAccentColor.swift
//  PiviManga
//
//  Accent colors the user can pick in Settings > Appearance.
//  System colors only, so light/dark and increased contrast adapt automatically.
//

import UIKit

enum AppAccentColor: String, CaseIterable, Sendable {
    case indigo
    case blue
    case teal
    case mint
    case green
    case orange
    case pink
    case purple

    static let `default`: AppAccentColor = .indigo

    static var current: AppAccentColor {
        AppAccentColor(rawValue: AppSettings.appearance.accentColor.get()) ?? .default
    }

    var uiColor: UIColor {
        switch self {
            case .indigo: .systemIndigo
            case .blue: .systemBlue
            case .teal: .systemTeal
            case .mint: .systemMint
            case .green: .systemGreen
            case .orange: .systemOrange
            case .pink: .systemPink
            case .purple: .systemPurple
        }
    }

    var title: String {
        NSLocalizedString("ACCENT_COLOR_\(rawValue.uppercased())")
    }

    /// Applies the current accent to every window (UIKit tint, inherited by hosted SwiftUI views).
    @MainActor
    static func applyToAllWindows() {
        let color = current.uiColor
        for scene in UIApplication.shared.connectedScenes {
            guard let windowScene = scene as? UIWindowScene else { continue }
            for window in windowScene.windows {
                window.tintColor = color
            }
        }
    }
}
