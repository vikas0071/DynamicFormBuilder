//
//  FormView.swift
//  DynamicFormBuilder
//
//  Created by Vikas Bishnoi on 20/05/26.
//

import SwiftUI

/// The main form screen that renders a server-driven form from JSON.
/// Uses `@FocusState` for dynamic focus management across text fields.
struct FormView: View {
    @StateObject private var viewModel = FormViewModel()
    @FocusState private var focusedFieldId: String?

    /// Toggle between form.json and form_comprehensive.json
    @State private var useComprehensive: Bool = false

    var body: some View {
        ZStack {
            // Background
            viewModel.theme.backgroundColor
                .ignoresSafeArea()

            if let error = viewModel.loadError {
                errorState(error)
            } else {
                formContent
            }
        }
        .onAppear {
            viewModel.loadForm(fileName: useComprehensive ? "form_comprehensive" : "form")
        }
        .alert("🎉 Form Submitted Successfully!", isPresented: $viewModel.showSuccessAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.submittedSummary)
        }
    }

    // MARK: - Form Content

    private var formContent: some View {
        ScrollViewReader { scrollProxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Header
                    headerSection

                    // JSON Switcher (DEBUG)
                    #if DEBUG
                    jsonSwitcher
                    #endif

                    // Fields
                    VStack(spacing: 20) {
                        ForEach(viewModel.fields) { field in
                            fieldView(for: field)
                                .id(field.id)
                        }
                    }
                    .padding(.horizontal, 20)

                    // Submit Button
                    submitButton(scrollProxy: scrollProxy)
                        .padding(.horizontal, 20)
                        .padding(.top, 32)
                        .padding(.bottom, 40)
                }
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                keyboardToolbar
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(viewModel.formTitle)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(viewModel.theme.textColor)

            Text("Please fill in all required fields marked with *")
                .font(.subheadline)
                .foregroundColor(viewModel.theme.textColor.opacity(0.5))
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 28)
    }

    // MARK: - JSON Switcher

    private var jsonSwitcher: some View {
        HStack {
            Text("Payload:")
                .font(.caption.weight(.medium))
                .foregroundColor(viewModel.theme.textColor.opacity(0.5))

            Picker("", selection: $useComprehensive) {
                Text("Baseline").tag(false)
                Text("Comprehensive").tag(true)
            }
            .pickerStyle(.segmented)
            .frame(width: 220)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
        .onChange(of: useComprehensive) { _, newValue in
            viewModel.validationErrors = [:]
            viewModel.showValidationErrors = false
            viewModel.loadForm(fileName: newValue ? "form_comprehensive" : "form")
        }
    }

    // MARK: - Field Router

    @ViewBuilder
    private func fieldView(for field: FormField) -> some View {
        switch field.type {
        case .TEXT:
            TextFieldComponent(
                field: field,
                theme: viewModel.theme,
                text: textBinding(for: field.id),
                errorMessage: viewModel.validationErrors[field.id],
                isFocused: focusedFieldId == field.id,
                onTap: { focusedFieldId = field.id },
                onValueChanged: { viewModel.validateField(field) },
                onSanitizeNumber: { viewModel.sanitizeNumberInput(for: field.id) }
            )
            .focused($focusedFieldId, equals: field.id)

        case .DROPDOWN:
            DropdownComponent(
                field: field,
                theme: viewModel.theme,
                selectedIds: dropdownBinding(for: field.id),
                errorMessage: viewModel.showValidationErrors ? viewModel.validationErrors[field.id] : nil
            )

        case .TOGGLE:
            ToggleComponent(
                field: field,
                theme: viewModel.theme,
                isOn: toggleBinding(for: field.id)
            )

        case .CHECKBOX:
            CheckboxComponent(
                field: field,
                theme: viewModel.theme,
                isChecked: checkboxBinding(for: field.id),
                errorMessage: viewModel.showValidationErrors ? viewModel.validationErrors[field.id] : nil
            )

        case .unknown:
            UnknownComponent()
        }
    }

    // MARK: - Submit Button

    private func submitButton(scrollProxy: ScrollViewProxy) -> some View {
        Button {
            let isValid = viewModel.validate()
            if isValid {
                viewModel.submit()
            } else {
                // Scroll to first error
                if let firstErrorId = viewModel.fields.first(where: { viewModel.validationErrors[$0.id] != nil })?.id {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        scrollProxy.scrollTo(firstErrorId, anchor: .center)
                    }
                }
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "paperplane.fill")
                    .font(.subheadline)
                Text("Submit")
                    .font(.headline.weight(.semibold))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [Color(hex: "#3B82F6"), Color(hex: "#2563EB")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: Color(hex: "#3B82F6").opacity(0.3), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Keyboard Toolbar (Focus Management)

    @ViewBuilder
    private var keyboardToolbar: some View {
        let ids = viewModel.textFieldIds
        let currentIndex = ids.firstIndex(of: focusedFieldId ?? "") ?? -1

        Button {
            if currentIndex > 0 {
                focusedFieldId = ids[currentIndex - 1]
            }
        } label: {
            Image(systemName: "chevron.up")
        }
        .disabled(currentIndex <= 0)

        Button {
            if currentIndex < ids.count - 1 {
                focusedFieldId = ids[currentIndex + 1]
            }
        } label: {
            Image(systemName: "chevron.down")
        }
        .disabled(currentIndex >= ids.count - 1)

        Spacer()

        Button("Done") {
            focusedFieldId = nil
        }
        .fontWeight(.semibold)
    }

    // MARK: - Bindings

    private func textBinding(for id: String) -> Binding<String> {
        Binding(
            get: { viewModel.textValues[id] ?? "" },
            set: { viewModel.textValues[id] = $0 }
        )
    }

    private func toggleBinding(for id: String) -> Binding<Bool> {
        Binding(
            get: { viewModel.toggleValues[id] ?? false },
            set: { viewModel.toggleValues[id] = $0 }
        )
    }

    private func checkboxBinding(for id: String) -> Binding<Bool> {
        Binding(
            get: { viewModel.checkboxValues[id] ?? false },
            set: { viewModel.checkboxValues[id] = $0 }
        )
    }

    private func dropdownBinding(for id: String) -> Binding<Set<String>> {
        Binding(
            get: { viewModel.selectedValues[id] ?? [] },
            set: { viewModel.selectedValues[id] = $0 }
        )
    }

    // MARK: - Error State

    private func errorState(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 48))
                .foregroundColor(.orange)
            Text("Failed to Load Form")
                .font(.title3.weight(.semibold))
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

// MARK: - Preview

#Preview {
    FormView()
}
