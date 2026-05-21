//
//  FormField.swift
//  DynamicFormBuilder
//
//  Created by Vikas Bishnoi on 20/05/26.
//

import Foundation

// MARK: - FieldType

/// The type of a form field. Unknown types are decoded gracefully as `.unknown`.
/// Intentionally `nonisolated` — pure value enum with no UI or mutable state dependency.
nonisolated enum FieldType: Codable, Equatable, Sendable {
    case TEXT
    case DROPDOWN
    case TOGGLE
    case CHECKBOX
    case unknown(String)

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let rawValue = try container.decode(String.self)
        switch rawValue {
        case "TEXT":     self = .TEXT
        case "DROPDOWN": self = .DROPDOWN
        case "TOGGLE":   self = .TOGGLE
        case "CHECKBOX": self = .CHECKBOX
        default:         self = .unknown(rawValue)
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .TEXT:               try container.encode("TEXT")
        case .DROPDOWN:           try container.encode("DROPDOWN")
        case .TOGGLE:             try container.encode("TOGGLE")
        case .CHECKBOX:           try container.encode("CHECKBOX")
        case .unknown(let value): try container.encode(value)
        }
    }
}

// MARK: - TextSubtype

/// Subtypes for TEXT fields that determine keyboard and input behavior.
/// Intentionally `nonisolated` — pure value enum with no UI or mutable state dependency.
nonisolated enum TextSubtype: String, Codable, Sendable {
    case PLAIN
    case MULTILINE
    case NUMBER
    case URI
    case SECURE
}

// MARK: - AnyCodableValue

/// A type-erased Codable value that can hold String or Bool, used for `default_value`.
/// Intentionally `nonisolated` — pure value enum with no UI or mutable state dependency.
nonisolated enum AnyCodableValue: Codable, Equatable, Sendable {
    case string(String)
    case bool(Bool)

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let boolValue = try? container.decode(Bool.self) {
            self = .bool(boolValue)
        } else if let stringValue = try? container.decode(String.self) {
            self = .string(stringValue)
        } else {
            throw DecodingError.typeMismatch(
                AnyCodableValue.self,
                DecodingError.Context(codingPath: decoder.codingPath,
                                      debugDescription: "Expected String or Bool")
            )
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let value): try container.encode(value)
        case .bool(let value):   try container.encode(value)
        }
    }

    /// Convenience accessor for the string value, if any.
    var stringValue: String? {
        if case .string(let s) = self { return s }
        return nil
    }

    /// Convenience accessor for the bool value, if any.
    var boolValue: Bool? {
        if case .bool(let b) = self { return b }
        return nil
    }
}

// MARK: - FormField

/// A single form field decoded from the server-driven JSON payload.
/// Intentionally `nonisolated` — pure data model; threading is managed by the ViewModel.
nonisolated struct FormField: Codable, Identifiable, Sendable {
    let id: String
    let order: Int
    let type: FieldType
    let label: String
    let required: Bool
    let placeholder: String?
    let max_length: Int?
    let error_message: String?
    let subtype: TextSubtype?
    let allow_multiple: Bool?
    let options: [FieldOption]?
    let default_value: AnyCodableValue?
    let default_values: [String]?
    let metadata: [String: String]?
    let clickable_text_color: String?

    enum CodingKeys: String, CodingKey {
        case id, order, type, label, required, placeholder
        case max_length, error_message, subtype, allow_multiple
        case options, default_value, default_values, metadata
        case clickable_text_color
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(String.self, forKey: .id)
        order = try container.decode(Int.self, forKey: .order)
        type = try container.decode(FieldType.self, forKey: .type)
        label = try container.decode(String.self, forKey: .label)
        required = try container.decodeIfPresent(Bool.self, forKey: .required) ?? false
        placeholder = try container.decodeIfPresent(String.self, forKey: .placeholder)
        max_length = try container.decodeIfPresent(Int.self, forKey: .max_length)
        error_message = try container.decodeIfPresent(String.self, forKey: .error_message)
        subtype = try container.decodeIfPresent(TextSubtype.self, forKey: .subtype)
        allow_multiple = try container.decodeIfPresent(Bool.self, forKey: .allow_multiple)
        options = try container.decodeIfPresent([FieldOption].self, forKey: .options)
        default_value = try container.decodeIfPresent(AnyCodableValue.self, forKey: .default_value)
        default_values = try container.decodeIfPresent([String].self, forKey: .default_values)
        metadata = try container.decodeIfPresent([String: String].self, forKey: .metadata)
        clickable_text_color = try container.decodeIfPresent(String.self, forKey: .clickable_text_color)
    }

    /// Memberwise initializer for testing and previews.
    init(id: String, order: Int, type: FieldType, label: String,
         required: Bool = false, placeholder: String? = nil,
         max_length: Int? = nil, error_message: String? = nil,
         subtype: TextSubtype? = nil, allow_multiple: Bool? = nil,
         options: [FieldOption]? = nil, default_value: AnyCodableValue? = nil,
         default_values: [String]? = nil, metadata: [String: String]? = nil,
         clickable_text_color: String? = nil) {
        self.id = id
        self.order = order
        self.type = type
        self.label = label
        self.required = required
        self.placeholder = placeholder
        self.max_length = max_length
        self.error_message = error_message
        self.subtype = subtype
        self.allow_multiple = allow_multiple
        self.options = options
        self.default_value = default_value
        self.default_values = default_values
        self.metadata = metadata
        self.clickable_text_color = clickable_text_color
    }
}
