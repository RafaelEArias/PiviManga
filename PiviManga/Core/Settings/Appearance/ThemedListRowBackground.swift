//
//  ThemedListRowBackground.swift
//  PiviManga
//
//  SwiftUI list cells don't read the swapped UIColor getters, so with a custom dark
//  theme (Pizarra, Medianoche, Negro puro) rows set their background explicitly.
//  With the system theme nothing changes, so the native look and highlight stay.
//

import SwiftUI

private struct ThemedListRowBackground: ViewModifier {
    let enabled: Bool
    @AppStorage("Appearance.darkTheme") private var darkTheme = AppDarkTheme.default.rawValue

    func body(content: Content) -> some View {
        if enabled, (AppDarkTheme(rawValue: darkTheme) ?? .default).surface != nil {
            content.listRowBackground(Color(uiColor: .secondarySystemGroupedBackground))
        } else {
            content
        }
    }
}

extension View {
    /// Uses the dark theme's card color for this list row (see `AppDarkTheme`).
    func themedListRowBackground(enabled: Bool = true) -> some View {
        modifier(ThemedListRowBackground(enabled: enabled))
    }
}
