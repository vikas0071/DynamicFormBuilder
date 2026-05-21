//
//  FormViewModel.swift
//  DynamicFormBuilder
//
//  Created by Vikas Bishnoi on 20/05/26.
//

import SwiftUI
import Combine
/// Main ViewModel responsible for loading form data, managing field state,
/// performing validation, and handling submission.
@MainActor
class FormViewModel: ObservableObject {

    // MARK: - Published Form Data

    @Published var formTitle: String = ""
    @Published var theme: FormTheme = FormTheme(
        background_color: "#FFFFFF",
        text_color: "#000000",
        border_color: "#CCCCCC",
        error_color: "#FF0000"
    )
    @Published var fields: [FormField] = []

    // MARK: - Field State (keyed by field.id)

    @Published var textValues: [String: String] = [:]
    @Published var toggleValues: [String: Bool] = [:]
    @Published var checkboxValues: [String: Bool] = [:]
    @Published var selectedValues: [String: Set<String>] = [:]

    // MARK: - Validation

    @Published var validationErrors: [String: String] = [:]
    @Published var showValidationErrors: Bool = false

    // MARK: - Submission

    @Published var showSuccessAlert: Bool = false
    @Published var submittedSummary: String = ""

    // MARK: - Loading State

    @Published var loadError: String? = nil

    // MARK: - Focus Management

    /// Ordered list of text field IDs for focus cycling.
    var textFieldIds: [String] {
        fields.filter { $0.type == .TEXT }.map(\.id)
    }

    // MARK: - Load Form

    /// Load and decode a JSON form payload from the app bundle.
    /// - Parameter fileName: The name of the JSON file (without extension). Defaults to "form".
    func loadForm(fileName: String = "form") {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            loadError = "Could not find \(fileName).json in the app bundle."
            return
        }

        do {
            let data = try Data(contentsOf: url)
            let payload = try JSONDecoder().decode(FormPayload.self, from: data)

            self.theme = payload.theme
            self.formTitle = payload.form_title
            self.fields = (payload.fields ?? []).sorted { $0.order < $1.order }

            initializeDefaults()
        } catch {
            loadError = "Failed to decode form: \(error.localizedDescription)"
            print("❌ JSON Decode Error: \(error)")
        }
    }

    // MARK: - Initialize Defaults

    private func initializeDefaults() {
        for field in fields {
            switch field.type {
            case .TEXT:
                var defaultText = field.default_value?.stringValue ?? ""
                // Truncate if default exceeds max_length
                if let maxLen = field.max_length, defaultText.count > maxLen {
                    defaultText = String(defaultText.prefix(maxLen))
                }
                textValues[field.id] = defaultText

            case .DROPDOWN:
                if field.allow_multiple == true, let defaults = field.default_values {
                    selectedValues[field.id] = Set(defaults)
                } else if let defaultVal = field.default_value?.stringValue {
                    selectedValues[field.id] = [defaultVal]
                } else {
                    selectedValues[field.id] = []
                }

            case .TOGGLE:
                toggleValues[field.id] = field.default_value?.boolValue ?? false

            case .CHECKBOX:
                checkboxValues[field.id] = field.default_value?.boolValue ?? false

            case .unknown:
                break
            }
        }
    }

    // MARK: - Validation

    /// Validates all fields and populates `validationErrors`.
    /// Checks required-ness first, then applies subtype-specific rules for TEXT fields.
    /// - Returns: `true` if the form is valid.
    func validate() -> Bool {
        var errors: [String: String] = [:]

        for field in fields {
            if let error = validateSingleField(field) {
                errors[field.id] = error
            }
        }

        validationErrors = errors
        showValidationErrors = !errors.isEmpty
        return errors.isEmpty
    }

    /// Live validation for a single field — called while the user types.
    /// Updates `validationErrors` in-place so inline errors appear/clear instantly.
    func validateField(_ field: FormField) {
        let error = validateSingleField(field)
        if let error {
            validationErrors[field.id] = error
        } else {
            validationErrors.removeValue(forKey: field.id)
        }
    }

    /// Core validation logic for a single field. Returns an error message or `nil` if valid.
    private func validateSingleField(_ field: FormField) -> String? {
        let genericError = field.error_message ?? "This field is required."

        switch field.type {
        case .TEXT:
            return validateTextField(field, genericError: genericError)

        case .DROPDOWN:
            let selected = selectedValues[field.id] ?? []

            // Skip validation if dropdown has no options
            if let options = field.options, options.isEmpty {
                print("⚠️ Skipping validation for \(field.id) because no options are available.")
                return nil
            }

            if field.required && selected.isEmpty {
                return genericError
            }

            return nil

        case .TOGGLE:
            // Toggles typically don't have a "required" semantic.
            return nil

        case .CHECKBOX:
            let checked = checkboxValues[field.id] ?? false
            if field.required && !checked {
                return genericError
            }
            return nil

        case .unknown:
            return nil
        }
    }

    /// Subtype-specific validation for TEXT fields.
    private func validateTextField(_ field: FormField, genericError: String) -> String? {
        let value = textValues[field.id]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        // 1. Required check (applies to all subtypes)
        if field.required && value.isEmpty {
            return genericError
        }

        // Skip further rules if empty and not required
        guard !value.isEmpty else { return nil }

        switch field.subtype ?? .PLAIN {
        case .NUMBER:
            // Allow only valid decimal numbers (e.g. 12, 0.50, 100.00)
            if Double(value) == nil {
                return "Please enter a valid number."
            }

        case .URI:
            // Must start with http:// or https:// and be a valid URL
            let lowered = value.lowercased()
            guard lowered.hasPrefix("http://") || lowered.hasPrefix("https://") else {
                return "URL must start with http:// or https://"
            }
            if URL(string: value) == nil {
                return "Please enter a valid URL."
            }

        case .SECURE:
            // Minimum 8 characters + at least 1 digit
            if value.count < 8 {
                return "Must be at least 8 characters."
            }
            if !value.contains(where: \.isNumber) {
                return "Must contain at least 1 number."
            }

        case .PLAIN, .MULTILINE:
            // max_length is enforced at the input level; no extra rule needed here
            break
        }

        return nil
    }

    /// Sanitizes NUMBER field input — strips non-numeric characters (keeps digits and one decimal point).
    /// Called from TextFieldComponent on every keystroke for NUMBER subtype fields.
    func sanitizeNumberInput(for fieldId: String) {
        guard var raw = textValues[fieldId] else { return }

        // Remove everything except digits and dot
        raw = raw.filter { $0.isNumber || $0 == "." }

        // Allow only one decimal point
        let parts = raw.split(separator: ".", omittingEmptySubsequences: false)
        if parts.count > 2 {
            raw = parts[0] + "." + parts.dropFirst().joined()
        }

        textValues[fieldId] = raw
    }

    // MARK: - Submit

    /// Validates and submits the form. On success, builds a summary and shows an alert.
    func submit() {
        guard validate() else { return }

        var pairs: [(String, String)] = []

        for field in fields {
            switch field.type {
            case .TEXT:
                let value = textValues[field.id] ?? ""
                pairs.append((field.label, value))

            case .DROPDOWN:
                let selected = selectedValues[field.id] ?? []
                let labels = field.options?
                    .filter { selected.contains($0.id) }
                    .map(\.label) ?? []
                pairs.append((field.label, labels.joined(separator: ", ")))

            case .TOGGLE:
                let value = toggleValues[field.id] ?? false
                pairs.append((field.label, value ? "On" : "Off"))

            case .CHECKBOX:
                let value = checkboxValues[field.id] ?? false
                pairs.append((field.label, value ? "Checked" : "Unchecked"))

            case .unknown:
                break
            }
        }

        // Print to console
        print("✅ Form Submitted:")
        for (key, value) in pairs {
            print("  \(key): \(value)")
        }

        // Build summary for alert
        submittedSummary = pairs.map { "\($0): \($1)" }.joined(separator: "\n")
        showSuccessAlert = true
    }
}
