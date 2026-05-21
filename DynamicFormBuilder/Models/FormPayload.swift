//
//  FormPayload.swift
//  DynamicFormBuilder
//
//  Created by Vikas Bishnoi on 20/05/26.
//

import Foundation

/// Root model for the form JSON payload containing theme, title, and fields.
/// Intentionally `nonisolated` — pure data model; threading is managed by the ViewModel.
nonisolated struct FormPayload: Codable, Sendable {
    let theme: FormTheme
    let form_title: String
    let fields: [FormField]?
}
