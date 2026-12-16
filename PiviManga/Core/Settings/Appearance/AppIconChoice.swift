//
//  AppIconChoice.swift
//  PiviManga
//
//  Home screen icon variants (Settings > Appearance > App icon). The default is the
//  primary `AppIcon`; the rest are the `AppIcon-<Name>` alternate icon sets, included
//  through ASSETCATALOG_COMPILER_INCLUDE_ALL_APPICON_ASSETS.
//

import UIKit

enum AppIconChoice: String, CaseIterable, Sendable {
    case indigo, midnight, light, sunset, pink, mint, blue, purple, ink, gold

    static let `default`: AppIconChoice = .indigo

    static var current: AppIconChoice {
        AppIconChoice(rawValue: AppSettings.appearance.appIcon.get()) ?? .default
    }

    /// Name of the alternate icon set; nil for the primary icon.
    var alternateIconName: String? {
        self == .default ? nil : "AppIcon-\(assetSuffix)"
    }

    /// Small image shown in the picker.
    var previewImageName: String { "AppIconPreview-\(assetSuffix)" }

    var title: String {
        NSLocalizedString("APP_ICON_\(rawValue.uppercased())")
    }

    private var assetSuffix: String {
        rawValue.prefix(1).uppercased() + rawValue.dropFirst()
    }

    @MainActor
    func apply() async {
        let app = UIApplication.shared
        guard app.supportsAlternateIcons, app.alternateIconName != alternateIconName else { return }
        do {
            try await app.setAlternateIconName(alternateIconName)
        } catch {
            LogManager.logger.error("Failed to set app icon: \(error)")
        }
    }
}
