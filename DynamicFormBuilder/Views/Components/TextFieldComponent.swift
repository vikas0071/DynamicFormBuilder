//
//  TextFieldComponent.swift
//  DynamicFormBuilder
//
//  Created by Vikas Bishnoi on 20/05/26.
//

import SwiftUI

/// A component that renders TEXT fields with support for all subtypes:
/// PLAIN, MULTILINE, NUMBER, URI, and SECURE.
///
/// Validation behavior:
/// - NUMBER: Blocks non-numeric input, allows one decimal point, shows decimalPad keyboard
/// - URI: Validates http(s):// prefix on every keystroke
/// - SECURE: Validates min 8 chars + at least 1 digit
/// - PLAIN/MULTILINE: Enforces max_length with live character counter
struct TextFieldComponent: View {
    let field: FormField
    let theme: FormTheme
    @Binding var text: String
    let errorMessage: String?
    let isFocused: Bool
    let onTap: () -> Void
    /// Callback to trigger live validation in the ViewModel after each keystroke.
    var onValueChanged: (() -> Void)? = nil
    /// Callback to sanitize NUMBER input (strip non-numeric chars) in the ViewModel.
    var onSanitizeNumber: (() -> Void)? = nil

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

            // Input Field
            Group {
                switch field.subtype ?? .PLAIN {
                case .MULTILINE:
                    TextField(field.placeholder ?? "", text: $text, axis: .vertical)
                        .lineLimit(3...6)
                        .textFieldStyle(.plain)

                case .NUMBER:
                    TextField(field.placeholder ?? "", text: $text)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.plain)

                case .URI:
                    TextField(field.placeholder ?? "", text: $text)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .textFieldStyle(.plain)

                case .SECURE:
                    SecureField(field.placeholder ?? "", text: $text)
                        .textFieldStyle(.plain)

                case .PLAIN:
                    TextField(field.placeholder ?? "", text: $text)
                        .textFieldStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: isFocused ? "#F1F5F9" : "#FFFFFF").opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(borderColor, lineWidth: hasError || isFocused ? 1.5 : 1)
            )
            .foregroundColor(theme.textColor)
            .onTapGesture { onTap() }
            .onChange(of: text) { _, newValue in
                // NUMBER: sanitize non-numeric characters immediately
                if field.subtype == .NUMBER {
                    onSanitizeNumber?()
                }

                // Enforce max_length (applies to PLAIN, MULTILINE, NUMBER, URI)
                if let maxLen = field.max_length, newValue.count > maxLen {
                    text = String(newValue.prefix(maxLen))
                }

                // Trigger live validation so errors appear/clear as user types
                onValueChanged?()
            }

            // Bottom row: error message + character counter
            HStack(alignment: .top) {
                if let error = errorMessage {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.caption2)
                        Text(error)
                            .font(.caption)
                    }
                    .foregroundColor(theme.errorColor)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }

                Spacer()

                if let maxLen = field.max_length {
                    Text("\(text.count) / \(maxLen)")
                        .font(.caption2)
                        .foregroundColor(
                            text.count >= maxLen ? theme.errorColor : theme.textColor.opacity(0.5)
                        )
                }

                // SECURE: show strength hint
                if field.subtype == .SECURE && !text.isEmpty {
                    secureStrengthHint
                }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: errorMessage)
    }

    // MARK: - Computed Helpers

    private var hasError: Bool {
        errorMessage != nil
    }

    private var borderColor: Color {
        if hasError {
            return theme.errorColor
        } else if isFocused {
            return Color(hex: "#3B82F6")
        } else {
            return theme.borderColor
        }
    }

    /// A compact password-strength indicator shown below SECURE fields.
    private var secureStrengthHint: some View {
        let hasMinLength = text.count >= 8
        let hasDigit = text.contains(where: \.isNumber)
        let strength: (String, Color) = {
            if hasMinLength && hasDigit {
                return ("Strong", Color(hex: "#16A34A"))
            } else if hasMinLength || hasDigit {
                return ("Weak", Color(hex: "#EAB308"))
            } else {
                return ("Too short", theme.errorColor)
            }
        }()

        return Text(strength.0)
            .font(.caption2.weight(.semibold))
            .foregroundColor(strength.1)
    }
}
