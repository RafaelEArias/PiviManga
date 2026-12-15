//
//  AppDarkTheme.swift
//  PiviManga
//
//  Background palette used in dark mode (Settings > Appearance > Dark theme).
//  Works by swapping the system background colors, so every UIKit and SwiftUI
//  screen that uses semantic colors follows it without per-screen changes.
//  Light mode and elevated surfaces (sheets, popovers) always keep the system colors.
//

import ObjectiveC
import UIKit

enum AppDarkTheme: String, CaseIterable, Sendable {
    case system
    case black
    case slate
    case midnight

    static let `default`: AppDarkTheme = .system

    static var current: AppDarkTheme {
        AppDarkTheme(rawValue: AppSettings.appearance.darkTheme.get()) ?? .default
    }

    var title: String {
        NSLocalizedString("DARK_THEME_\(rawValue.uppercased())")
    }

    /// Main canvas (systemBackground, systemGroupedBackground). nil = system color.
    var background: UIColor? {
        switch self {
            case .system: nil
            case .black: .black
            case .slate: UIColor(red: 0x1E / 255, green: 0x1F / 255, blue: 0x25 / 255, alpha: 1)
            case .midnight: UIColor(red: 0x0D / 255, green: 0x10 / 255, blue: 0x1A / 255, alpha: 1)
        }
    }

    /// Cards and grouped rows (secondarySystemBackground, secondarySystemGroupedBackground).
    var surface: UIColor? {
        switch self {
            case .system: nil
            case .black: UIColor(red: 0x12 / 255, green: 0x12 / 255, blue: 0x14 / 255, alpha: 1)
            case .slate: UIColor(red: 0x2C / 255, green: 0x2E / 255, blue: 0x36 / 255, alpha: 1)
            case .midnight: UIColor(red: 0x18 / 255, green: 0x1D / 255, blue: 0x2C / 255, alpha: 1)
        }
    }

    // MARK: - Installation

    private nonisolated(unsafe) static var installed = false

    /// Swaps the system background getters once, at launch.
    static func install() {
        guard !installed else { return }
        installed = true
        swap(#selector(getter: UIColor.systemBackground), #selector(getter: UIColor.pivi_systemBackground))
        swap(#selector(getter: UIColor.systemGroupedBackground), #selector(getter: UIColor.pivi_systemGroupedBackground))
        swap(#selector(getter: UIColor.secondarySystemBackground), #selector(getter: UIColor.pivi_secondarySystemBackground))
        swap(
            #selector(getter: UIColor.secondarySystemGroupedBackground),
            #selector(getter: UIColor.pivi_secondarySystemGroupedBackground)
        )
    }

    private static func swap(_ original: Selector, _ replacement: Selector) {
        guard
            let originalMethod = class_getClassMethod(UIColor.self, original),
            let replacementMethod = class_getClassMethod(UIColor.self, replacement)
        else { return }
        method_exchangeImplementations(originalMethod, replacementMethod)
    }

    /// Re-resolves colors on screen after the theme changes.
    @MainActor
    static func refreshAllWindows() {
        for scene in UIApplication.shared.connectedScenes {
            guard let windowScene = scene as? UIWindowScene else { continue }
            for window in windowScene.windows {
                let style = window.overrideUserInterfaceStyle
                window.overrideUserInterfaceStyle = window.traitCollection.userInterfaceStyle == .dark ? .light : .dark
                window.overrideUserInterfaceStyle = style
            }
        }
    }

    fileprivate static func color(
        _ original: UIColor,
        _ pick: @escaping @Sendable (AppDarkTheme) -> UIColor?
    ) -> UIColor {
        UIColor { traits in
            if
                traits.userInterfaceStyle == .dark,
                traits.userInterfaceLevel != .elevated,
                let themed = pick(AppDarkTheme.current)
            {
                return themed
            }
            return original.resolvedColor(with: traits)
        }
    }
}

// After `install()`, each pivi_ getter holds the original implementation and vice versa,
// so calling `UIColor.pivi_…` inside the replacement returns the real system color.
extension UIColor {
    @objc dynamic class var pivi_systemBackground: UIColor {
        AppDarkTheme.color(UIColor.pivi_systemBackground) { $0.background }
    }

    @objc dynamic class var pivi_systemGroupedBackground: UIColor {
        AppDarkTheme.color(UIColor.pivi_systemGroupedBackground) { $0.background }
    }

    @objc dynamic class var pivi_secondarySystemBackground: UIColor {
        AppDarkTheme.color(UIColor.pivi_secondarySystemBackground) { $0.surface }
    }

    @objc dynamic class var pivi_secondarySystemGroupedBackground: UIColor {
        AppDarkTheme.color(UIColor.pivi_secondarySystemGroupedBackground) { $0.surface }
    }
}
