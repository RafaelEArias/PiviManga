//
//  AppIconPickerView.swift
//  PiviManga
//
//  Grid of home screen icon variants (Settings > Appearance > App icon).
//

import SwiftUI

struct AppIconPickerView: View {
    @AppStorage("Appearance.appIcon") private var selection = AppIconChoice.default.rawValue

    private let columns = [GridItem(.adaptive(minimum: 76), spacing: 16)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 24) {
                ForEach(AppIconChoice.allCases, id: \.self) { choice in
                    let selected = choice.rawValue == selection
                    Button {
                        selection = choice.rawValue
                        Task { await choice.apply() }
                    } label: {
                        VStack(spacing: 8) {
                            Image(choice.previewImageName)
                                .resizable()
                                .aspectRatio(1, contentMode: .fit)
                                .frame(width: 64, height: 64)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .stroke(Color(uiColor: .separator), lineWidth: 0.5)
                                )
                                .padding(4)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .stroke(selected ? Color.accentColor : .clear, lineWidth: 3)
                                )
                            Text(choice.title)
                                .font(.footnote)
                                .foregroundStyle(selected ? Color.accentColor : .primary)
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(choice.title)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(NSLocalizedString("APP_ICON"))
    }
}
