//
//  FormTheme.swift
//  DynamicFormBuilder
//
//  Created by Vikas Bishnoi on 20/05/26.
//

import SwiftUI

/// Theme configuration decoded from JSON, with computed SwiftUI Color properties.
/// Intentionally `nonisolated` — pure data model; threading is managed by the ViewModel.
nonisolated struct FormTheme: Codable, Sendable {
    let background_color: String
    let text_color: String
    let border_color: String
    let error_color: String

    // MARK: - Computed SwiftUI Colors

    var backgroundColor: Color { Color(hex: background_color) }
    var textColor: Color { Color(hex: text_color) }
    var borderColor: Color { Color(hex: border_color) }
    var errorColor: Color { Color(hex: error_color) }
}
