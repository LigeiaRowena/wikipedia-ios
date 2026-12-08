//
//  CustomLocationView.swift
//  Places
//
//  Created by Francesca Corsini on 08/12/2026.
//

import SwiftUI

struct CustomLocationView: View {
    let onOpen: (URL) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var input = CustomLocationInput()
    @FocusState private var focusedField: Field?

    private enum Field {
        case latitude, longitude
    }

    init(initialInput: CustomLocationInput = CustomLocationInput(), onOpen: @escaping (URL) -> Void) {
        _input = State(initialValue: initialInput)
        self.onOpen = onOpen
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LabeledContent("Latitude") {
                        TextField("", text: $input.latitudeText)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numbersAndPunctuation)
                            .focused($focusedField, equals: .latitude)
                            .submitLabel(.next)
                            .onSubmit { focusedField = .longitude }
                            .accessibilityLabel("Latitude")
                            .accessibilityHint("Between -90 and 90")
                            .accessibilityIdentifier("latitudeField")
                    }
                    if input.isLatitudeInvalid {
                        Text("Latitude must be a number between -90 and 90.")
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }

                    LabeledContent("Longitude") {
                        TextField("", text: $input.longitudeText)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numbersAndPunctuation)
                            .focused($focusedField, equals: .longitude)
                            .submitLabel(.go)
                            .onSubmit(openIfValid)
                            .accessibilityLabel("Longitude")
                            .accessibilityHint("Between -180 and 180")
                            .accessibilityIdentifier("longitudeField")
                    }
                    if input.isLongitudeInvalid {
                        Text("Longitude must be a number between -180 and 180.")
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                } footer: {
                    Text("Decimal degrees, e.g. 52.3547 and 4.8339 for Amsterdam.")
                }
            }
            .navigationTitle("Custom location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Open", action: openIfValid)
                        .disabled(input.wikipediaURL == nil)
                }
            }
            .onAppear { focusedField = .latitude }
        }
    }

    private func openIfValid() {
        guard let url = input.wikipediaURL else { return }
        dismiss()
        onOpen(url)
    }
}


#Preview {
    CustomLocationView(
        initialInput: CustomLocationInput(latitudeText: "52.3547", longitudeText: "4.8339")
    ) { _ in }
}

