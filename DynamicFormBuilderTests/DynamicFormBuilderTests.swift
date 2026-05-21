//
//  DynamicFormBuilderTests.swift
//  DynamicFormBuilder
//
//  Created by Vikas Bishnoi on 20/05/26.
//

import XCTest
@testable import DynamicFormBuilder

// MARK: - FormField Decoding Tests

final class FormFieldDecodingTests: XCTestCase {

    // MARK: - TEXT Field with all subtypes

    func testDecodePlainTextField() throws {
        let json = """
        {
            "id": "name",
            "order": 1,
            "type": "TEXT",
            "label": "Full Name",
            "required": true,
            "placeholder": "Enter name",
            "max_length": 50,
            "error_message": "Name is required.",
            "subtype": "PLAIN"
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)

        XCTAssertEqual(field.id, "name")
        XCTAssertEqual(field.order, 1)
        XCTAssertEqual(field.type, .TEXT)
        XCTAssertEqual(field.label, "Full Name")
        XCTAssertTrue(field.required)
        XCTAssertEqual(field.placeholder, "Enter name")
        XCTAssertEqual(field.max_length, 50)
        XCTAssertEqual(field.error_message, "Name is required.")
        XCTAssertEqual(field.subtype, .PLAIN)
    }

    func testDecodeMultilineTextField() throws {
        let json = """
        {
            "id": "bio",
            "order": 2,
            "type": "TEXT",
            "label": "Bio",
            "required": false,
            "subtype": "MULTILINE"
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)
        XCTAssertEqual(field.subtype, .MULTILINE)
        XCTAssertFalse(field.required)
    }

    func testDecodeNumberTextField() throws {
        let json = """
        {
            "id": "age",
            "order": 3,
            "type": "TEXT",
            "label": "Age",
            "required": false,
            "subtype": "NUMBER"
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)
        XCTAssertEqual(field.subtype, .NUMBER)
    }

    func testDecodeURITextField() throws {
        let json = """
        {
            "id": "website",
            "order": 4,
            "type": "TEXT",
            "label": "Website",
            "required": false,
            "subtype": "URI"
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)
        XCTAssertEqual(field.subtype, .URI)
    }

    func testDecodeSecureTextField() throws {
        let json = """
        {
            "id": "password",
            "order": 5,
            "type": "TEXT",
            "label": "Password",
            "required": true,
            "subtype": "SECURE"
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)
        XCTAssertEqual(field.subtype, .SECURE)
        XCTAssertTrue(field.required)
    }

    // MARK: - DROPDOWN Field

    func testDecodeDropdownWithOptions() throws {
        let json = """
        {
            "id": "country",
            "order": 6,
            "type": "DROPDOWN",
            "label": "Country",
            "required": true,
            "error_message": "Select a country.",
            "options": [
                { "id": "us", "label": "United States" },
                { "id": "uk", "label": "United Kingdom" }
            ]
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)

        XCTAssertEqual(field.type, .DROPDOWN)
        XCTAssertEqual(field.options?.count, 2)
        XCTAssertEqual(field.options?.first?.id, "us")
        XCTAssertEqual(field.options?.first?.label, "United States")
    }

    func testDecodeMultiSelectDropdown() throws {
        let json = """
        {
            "id": "interests",
            "order": 7,
            "type": "DROPDOWN",
            "label": "Interests",
            "required": false,
            "allow_multiple": true,
            "default_values": ["tech", "music"],
            "options": [
                { "id": "tech", "label": "Technology" },
                { "id": "music", "label": "Music" },
                { "id": "sports", "label": "Sports" }
            ]
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)

        XCTAssertEqual(field.allow_multiple, true)
        XCTAssertEqual(field.default_values, ["tech", "music"])
        XCTAssertEqual(field.options?.count, 3)
    }

    // MARK: - Unknown Type

    func testDecodeUnknownTypeDoesNotCrash() throws {
        let json = """
        {
            "id": "color_picker_field",
            "order": 99,
            "type": "COLOR_PICKER",
            "label": "Favorite Color",
            "required": false
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)

        XCTAssertEqual(field.type, .unknown("COLOR_PICKER"))
        XCTAssertEqual(field.id, "color_picker_field")
        XCTAssertEqual(field.label, "Favorite Color")
    }

    func testDecodeAnotherUnknownType() throws {
        let json = """
        {
            "id": "slider",
            "order": 50,
            "type": "SLIDER",
            "label": "Volume",
            "required": false
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)
        XCTAssertEqual(field.type, .unknown("SLIDER"))
    }

    // MARK: - Malformed / Missing Fields

    func testDecodeMissingOptionalFields() throws {
        let json = """
        {
            "id": "minimal",
            "order": 1,
            "type": "TEXT",
            "label": "Minimal Field"
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)

        XCTAssertFalse(field.required)
        XCTAssertNil(field.placeholder)
        XCTAssertNil(field.max_length)
        XCTAssertNil(field.error_message)
        XCTAssertNil(field.subtype)
        XCTAssertNil(field.options)
        XCTAssertNil(field.default_value)
        XCTAssertNil(field.metadata)
    }

    func testDecodeDefaultValueAsString() throws {
        let json = """
        {
            "id": "text_field",
            "order": 1,
            "type": "TEXT",
            "label": "Text",
            "default_value": "Hello"
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)
        XCTAssertEqual(field.default_value?.stringValue, "Hello")
    }

    func testDecodeDefaultValueAsBool() throws {
        let json = """
        {
            "id": "toggle_field",
            "order": 1,
            "type": "TOGGLE",
            "label": "Toggle",
            "default_value": true
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)
        XCTAssertEqual(field.default_value?.boolValue, true)
    }

    // MARK: - TOGGLE and CHECKBOX Fields

    func testDecodeToggleField() throws {
        let json = """
        {
            "id": "notifs",
            "order": 8,
            "type": "TOGGLE",
            "label": "Enable Notifications",
            "default_value": true
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)
        XCTAssertEqual(field.type, .TOGGLE)
        XCTAssertEqual(field.default_value?.boolValue, true)
    }

    func testDecodeCheckboxWithMetadata() throws {
        let json = """
        {
            "id": "terms",
            "order": 9,
            "type": "CHECKBOX",
            "label": "I agree to the Terms",
            "required": true,
            "error_message": "You must agree.",
            "default_value": false,
            "metadata": {
                "Terms": "https://example.com/terms"
            },
            "clickable_text_color": "#2563EB"
        }
        """.data(using: .utf8)!

        let field = try JSONDecoder().decode(FormField.self, from: json)
        XCTAssertEqual(field.type, .CHECKBOX)
        XCTAssertEqual(field.metadata?["Terms"], "https://example.com/terms")
        XCTAssertEqual(field.clickable_text_color, "#2563EB")
        XCTAssertTrue(field.required)
    }
}

// MARK: - FormPayload Decoding Tests

final class FormPayloadDecodingTests: XCTestCase {

    func testDecodeFullPayload() throws {
        let json = """
        {
            "theme": {
                "background_color": "#F8FAFC",
                "text_color": "#1E293B",
                "border_color": "#CBD5E1",
                "error_color": "#B91C1C"
            },
            "form_title": "Test Form",
            "fields": [
                {
                    "id": "name",
                    "order": 1,
                    "type": "TEXT",
                    "label": "Name"
                }
            ]
        }
        """.data(using: .utf8)!

        let payload = try JSONDecoder().decode(FormPayload.self, from: json)

        XCTAssertEqual(payload.form_title, "Test Form")
        XCTAssertEqual(payload.fields?.count, 1)
        XCTAssertEqual(payload.theme.background_color, "#F8FAFC")
    }

    func testDecodePayloadWithNullFields() throws {
        let json = """
        {
            "theme": {
                "background_color": "#FFF",
                "text_color": "#000",
                "border_color": "#CCC",
                "error_color": "#F00"
            },
            "form_title": "Empty Form",
            "fields": null
        }
        """.data(using: .utf8)!

        let payload = try JSONDecoder().decode(FormPayload.self, from: json)

        XCTAssertEqual(payload.form_title, "Empty Form")
        XCTAssertNil(payload.fields)
    }

    func testDecodePayloadWithMixedFieldTypes() throws {
        let json = """
        {
            "theme": {
                "background_color": "#FFF",
                "text_color": "#000",
                "border_color": "#CCC",
                "error_color": "#F00"
            },
            "form_title": "Mixed",
            "fields": [
                { "id": "f1", "order": 1, "type": "TEXT", "label": "Text" },
                { "id": "f2", "order": 2, "type": "DROPDOWN", "label": "Drop" },
                { "id": "f3", "order": 3, "type": "TOGGLE", "label": "Toggle" },
                { "id": "f4", "order": 4, "type": "CHECKBOX", "label": "Check" },
                { "id": "f5", "order": 5, "type": "UNKNOWN_TYPE", "label": "Unknown" }
            ]
        }
        """.data(using: .utf8)!

        let payload = try JSONDecoder().decode(FormPayload.self, from: json)

        XCTAssertEqual(payload.fields?.count, 5)
        XCTAssertEqual(payload.fields?[4].type, .unknown("UNKNOWN_TYPE"))
    }
}
