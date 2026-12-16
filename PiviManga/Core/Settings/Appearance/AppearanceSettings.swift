//
//  AppearanceSettings.swift
//  PiviManga
//
//  Created by skitty on 8/29/26.
//

import UIKit

struct AppearanceSettings: Sendable {
    var keys: [any SettingsDefault] {
        [
            useSystemAppearance,
            appearance,
            accentColor,
            darkTheme,
            appIcon,
            showUpdatesTab,
            showHistoryTab,
            layout,
            customPortraitRows,
            customLandscapeRows
        ]
    }

    let useSystemAppearance = SettingsKey<Bool>("General.useSystemAppearance", default: true)
    let appearance = SettingsKey<Int>("General.appearance", default: 0)
    let accentColor = SettingsKey<String>("Appearance.accentColor", default: AppAccentColor.default.rawValue)
    let darkTheme = SettingsKey<String>("Appearance.darkTheme", default: AppDarkTheme.default.rawValue)
    let appIcon = SettingsKey<String>("Appearance.appIcon", default: AppIconChoice.default.rawValue)
    let showUpdatesTab = SettingsKey<Bool>("Appearance.showUpdatesTab", default: true)
    let showHistoryTab = SettingsKey<Bool>("Appearance.showHistoryTab", default: true)

    let layout = SettingsKey<Layout>("Appearance.layout", default: .standard)
    let customPortraitRows = SettingsKey<Int>("Appearance.customPortraitRows", default: UIDevice.current.userInterfaceIdiom == .pad ? 5 : 2)
    let customLandscapeRows = SettingsKey<Int>("Appearance.customLandscapeRows", default: UIDevice.current.userInterfaceIdiom == .pad ? 6 : 4)
}
