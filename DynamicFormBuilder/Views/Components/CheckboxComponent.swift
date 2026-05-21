//
//  CheckboxComponent.swift
//  DynamicFormBuilder
//
//  Created by Vikas Bishnoi on 20/05/26.
//

import SwiftUI

/// A component that renders CHECKBOX fields with a custom checkbox button.
/// Supports rich-text clickable links via `metadata` and `clickable_text_color`.
struct CheckboxComponent: View {
    let field: FormField
    let theme: FormTheme
    @Binding var isChecked: Bool
    let errorMessage: String?

    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                isChecked.toggle()
            } label: {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                        .font(.title3)
                        .foregroundColor(isChecked ? Color(hex: "#3B82F6") : theme.textColor.opacity(0.4))
                        .animation(.easeInOut(duration: 0.15), value: isChecked)

                    labelView
                }
            }
            .buttonStyle(.plain)

            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(theme.errorColor)
                    .padding(.leading, 34)
            }
        }
    }

    // MARK: - Label with optional clickable links

    @ViewBuilder
    private var labelView: some View {
        if let metadata = field.metadata, !metadata.isEmpty {
            // Build AttributedString with tappable links
            Text(buildAttributedLabel(label: field.label, metadata: metadata))
                .font(.subheadline)
                .foregroundColor(theme.textColor)
                .tint(linkColor)
                .multilineTextAlignment(.leading)
        } else {
            Text(field.label)
                .font(.subheadline)
                .foregroundColor(theme.textColor)
                .multilineTextAlignment(.leading)
        }
    }

    private var linkColor: Color {
        if let hex = field.clickable_text_color {
            return Color(hex: hex)
        }
        return Color(hex: "#3B82F6")
    }

    /// Build an `AttributedString` where substrings matching metadata keys
    /// are converted into tappable links.
    private func buildAttributedLabel(label: String, metadata: [String: String]) -> AttributedString {
        var attributed = AttributedString(label)

        for (text, urlString) in metadata {
            guard let range = attributed.range(of: text) else { continue }
            guard let url = URL(string: urlString) else { continue }
            attributed[range].link = url
            attributed[range].foregroundColor = linkColor
            attributed[range].underlineStyle = .single
        }

        return attributed
    }
}
