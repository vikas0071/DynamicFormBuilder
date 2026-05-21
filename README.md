# Dynamic Form Builder

A **server-driven UI** form builder for iOS, powered by SwiftUI. The app dynamically renders form screens from a JSON payload — supporting text fields, dropdowns, toggles, checkboxes, and graceful handling of unknown field types.

---

## 🏗 Architecture

### MVVM (Model-View-ViewModel)

```text
DynamicFormBuilder/
├── Models/
│   ├── FormPayload.swift          # Root model (theme + form_title + fields)
│   ├── FormField.swift            # Polymorphic field model with FieldType enum
│   ├── FormTheme.swift            # Theme model with hex color parsing
│   └── FieldOption.swift          # Dropdown option model
├── ViewModels/
│   └── FormViewModel.swift        # ObservableObject managing state & validation
├── Views/
│   ├── FormView.swift             # Main scrollable form screen
│   └── Components/
│       ├── TextFieldComponent.swift    # TEXT (PLAIN, MULTILINE, NUMBER, URI, SECURE)
│       ├── DropdownComponent.swift     # Single & multi-select dropdown
│       ├── ToggleComponent.swift       # Standard toggle switch
│       ├── CheckboxComponent.swift     # Custom checkbox with clickable links
│       └── UnknownComponent.swift      # Graceful fallback (EmptyView)
├── Resources/
│   ├── form.json                  # Baseline form payload
│   └── form_comprehensive.json    # Comprehensive edge-case test payload
├── Utilities/
│   └── ColorExtension.swift       # Hex String → SwiftUI Color
└── Tests/
    └── DynamicFormBuilderTests.swift   # XCTestCase unit tests
```

### Data Flow

```text
form.json → JSONDecoder → FormPayload → FormViewModel → FormView → Components
                                            ↕
                                   State Dictionaries
                              (textValues, toggleValues,
                               checkboxValues, selectedValues)
```

---

## 🧠 Approach

### 1. Polymorphic JSON Parsing

- `FieldType` is a custom enum (not `RawRepresentable`) with a `fallback to .unknown(String)` in `init(from:)` — unrecognized types like `COLOR_PICKER` decode without crashing.
- `AnyCodableValue` handles `default_value` being either `String` or `Bool`.

### 2. Server-Driven Rendering

- The `FormView` iterates over sorted fields and switches on `field.type` to render the correct component.
- Each component is self-contained, receiving only its field model, theme, binding, and error.

### 3. Validation

- On submit, `FormViewModel.validate()` checks all `required` fields.
- Uses `field.error_message` if present, otherwise falls back to a generic message.
- On failure, the form scrolls to the first error field automatically.

### 4. Focus Management

- `@FocusState` tracks the active text field.
- A keyboard toolbar provides **Previous / Next / Done** buttons to cycle through text fields in display order.

### 5. Rich Text Links

- `CheckboxComponent` parses `metadata` keys against the label string, converting matching substrings into tappable `AttributedString` links with `openURL`.

---

## 📋 Edge Cases Handled

| Edge Case | Handling |
|---|---|
| Unknown field type (e.g., `COLOR_PICKER`) | Decodes as `.unknown`, renders `EmptyView` |
| Empty dropdown options | Shows "No options available" disabled state |
| Default value exceeds `max_length` | Truncated to `max_length` on load |
| Missing required fields | Uses `error_message` if present, else generic |
| Trailing commas in JSON | JSON files are pre-cleaned |
| Null/missing `fields` array | Shows empty form with title + Submit |
| `allow_multiple` absent | Defaults to `false` (single select) |

---

## 🧪 Unit Tests

The test suite covers:

- ✅ TEXT field with all 5 subtypes (PLAIN, MULTILINE, NUMBER, URI, SECURE)
- ✅ DROPDOWN decodes options correctly
- ✅ Multi-select dropdown with `allow_multiple` and `default_values`
- ✅ Unknown type (`COLOR_PICKER`, `SLIDER`) maps to `.unknown` without crash
- ✅ Missing optional fields don't crash the decoder
- ✅ `default_value` correctly parses as String or Bool
- ✅ Full payload with theme and mixed field types
- ✅ Null `fields` array in payload

---

## 🚀 Running the App

1. Open `DynamicFormBuilder.xcodeproj` in Xcode
2. Select an iOS Simulator (iPhone 15 or later recommended)
3. Build and run (`⌘R`)
4. In DEBUG mode, use the segmented control at the top to switch between:
   - **Baseline** (`form.json`) — standard registration form
   - **Comprehensive** (`form_comprehensive.json`) — all edge cases + dark theme

---

## 📌 Tech Stack

- **Swift** + **SwiftUI**
- **iOS 16.0+** minimum deployment target
- Fully **offline** — no network calls
- **Codable** for polymorphic JSON parsing
- **MVVM** architecture
- Zero third-party dependencies

---

## Test Cases Results

```text
Test Suite 'FormFieldDecodingTests' started at 2026-05-21 09:47:50.447.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeAnotherUnknownType]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeAnotherUnknownType]' passed (0.001 seconds).
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeCheckboxWithMetadata]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeCheckboxWithMetadata]' passed (0.001 seconds).
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeDefaultValueAsBool]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeDefaultValueAsBool]' passed (0.000 seconds).
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeDefaultValueAsString]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeDefaultValueAsString]' passed (0.000 seconds).
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeDropdownWithOptions]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeDropdownWithOptions]' passed (0.000 seconds).
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeMissingOptionalFields]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeMissingOptionalFields]' passed (0.000 seconds).
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeMultilineTextField]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeMultilineTextField]' passed (0.000 seconds).
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeMultiSelectDropdown]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeMultiSelectDropdown]' passed (0.000 seconds).
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeNumberTextField]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeNumberTextField]' passed (0.000 seconds).
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodePlainTextField]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodePlainTextField]' passed (0.000 seconds).
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeSecureTextField]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeSecureTextField]' passed (0.000 seconds).
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeToggleField]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeToggleField]' passed (0.056 seconds).
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeUnknownTypeDoesNotCrash]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeUnknownTypeDoesNotCrash]' passed (0.001 seconds).
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeURITextField]' started.
Test Case '-[DynamicFormBuilderTests.FormFieldDecodingTests testDecodeURITextField]' passed (0.001 seconds).
Test Suite 'FormFieldDecodingTests' passed at 2026-05-21 09:47:50.514.
    Executed 14 tests, with 0 failures (0 unexpected) in 0.063 (0.067) seconds

Test Suite 'FormPayloadDecodingTests' started at 2026-05-21 09:47:50.519.
Test Case '-[DynamicFormBuilderTests.FormPayloadDecodingTests testDecodeFullPayload]' started.
Test Case '-[DynamicFormBuilderTests.FormPayloadDecodingTests testDecodeFullPayload]' passed (0.001 seconds).
Test Case '-[DynamicFormBuilderTests.FormPayloadDecodingTests testDecodePayloadWithMixedFieldTypes]' started.
Test Case '-[DynamicFormBuilderTests.FormPayloadDecodingTests testDecodePayloadWithMixedFieldTypes]' passed (0.001 seconds).
Test Case '-[DynamicFormBuilderTests.FormPayloadDecodingTests testDecodePayloadWithNullFields]' started.
Test Case '-[DynamicFormBuilderTests.FormPayloadDecodingTests testDecodePayloadWithNullFields]' passed (0.001 seconds).
Test Suite 'FormPayloadDecodingTests' passed at 2026-05-21 09:47:50.532.
    Executed 3 tests, with 0 failures (0 unexpected) in 0.002 (0.013) seconds
```