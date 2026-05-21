//
//  FieldOption.swift
//  DynamicFormBuilder
//
//  Created by Vikas Bishnoi on 20/05/26.
//

import Foundation

/// Represents a single option in a DROPDOWN field.
/// Intentionally `nonisolated` — pure data model; threading is managed by the ViewModel.
nonisolated struct FieldOption: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let label: String
}
