//
//  DropdownComponent.swift
//  DynamicFormBuilder
//
//  Created by Vikas Bishnoi on 20/05/26.
//

import SwiftUI

/// A component that renders DROPDOWN fields with single-select (Picker)
/// and multi-select (Menu with checkmark toggles) support.
struct DropdownComponent: View {
    let field: FormField
    let theme: FormTheme
    @Binding var selectedIds: Set<String>
    let errorMessage: String?

    private var isMultiSelect: Bool {
        field.allow_multiple ?? false
    }

    private var options: [FieldOption] {
        field.options ?? []
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Label
            HStack(spacing: 4) {
                Text(field.label)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(theme.textColor)
                if field.required {
                    Text("*")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(theme.errorColor)
                }
            }

            if options.isEmpty {
                // Empty options state
                HStack {
                    Image(systemName: "tray")
                        .foregroundColor(theme.textColor.opacity(0.4))
                    Text("No options available")
                        .font(.subheadline)
                        .foregroundColor(theme.textColor.opacity(0.4))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(theme.textColor.opacity(0.03))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(theme.borderColor.opacity(0.5), lineWidth: 1)
                )
            } else if isMultiSelect {
                multiSelectMenu
            } else {
                singleSelectPicker
            }

            // Error
            if let error = errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(theme.errorColor)
            }
        }
    }

    // MARK: - Single Select Picker

    private var singleSelectPicker: some View {
        Menu {
            ForEach(options) { option in
                Button {
                    selectedIds = [option.id]
                } label: {
                    HStack {
                        Text(option.label)
                        if selectedIds.contains(option.id) {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack {
                Text(selectedLabel)
                    .foregroundColor(
                        selectedIds.isEmpty ? theme.textColor.opacity(0.4) : theme.textColor
                    )
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption)
                    .foregroundColor(theme.textColor.opacity(0.5))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        errorMessage != nil ? theme.errorColor : theme.borderColor,
                        lineWidth: errorMessage != nil ? 1.5 : 1
                    )
            )
        }
    }

    // MARK: - Multi-Select Menu

    private var multiSelectMenu: some View {
        Menu {
            ForEach(options) { option in
                Button {
                    if selectedIds.contains(option.id) {
                        selectedIds.remove(option.id)
                    } else {
                        selectedIds.insert(option.id)
                    }
                } label: {
                    HStack {
                        Text(option.label)
                        if selectedIds.contains(option.id) {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            HStack {
                Text(selectedLabel)
                    .foregroundColor(
                        selectedIds.isEmpty ? theme.textColor.opacity(0.4) : theme.textColor
                    )
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption)
                    .foregroundColor(theme.textColor.opacity(0.5))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        errorMessage != nil ? theme.errorColor : theme.borderColor,
                        lineWidth: errorMessage != nil ? 1.5 : 1
                    )
            )
        }
    }

    // MARK: - Helpers

    private var selectedLabel: String {
        if selectedIds.isEmpty {
            return field.placeholder ?? "Select..."
        }
        let labels = options.filter { selectedIds.contains($0.id) }.map(\.label)
        if isMultiSelect {
            if labels.count == 1 {
                return labels[0]
            }
            return "\(labels.count) options selected"
        }
        return labels.first ?? "Select..."
    }
}
