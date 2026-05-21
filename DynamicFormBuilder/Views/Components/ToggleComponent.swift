//
//  ToggleComponent.swift
//  DynamicFormBuilder
//
//  Created by Vikas Bishnoi on 20/05/26.
//

import SwiftUI

/// A component that renders TOGGLE fields as a standard SwiftUI Toggle.
struct ToggleComponent: View {
    let field: FormField
    let theme: FormTheme
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            Text(field.label)
                .font(.subheadline.weight(.medium))
                .foregroundColor(theme.textColor)
        }
        .tint(Color(hex: "#3B82F6"))
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(0.06))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(theme.borderColor, lineWidth: 1)
        )
    }
}
