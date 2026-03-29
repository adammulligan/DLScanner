import SwiftUI

struct ResultsView: View {
    let license: DriversLicense
    let onScanAnother: () -> Void

    var body: some View {
        List {
            if !license.personalInfoFields.isEmpty {
                Section("Personal Information") {
                    ForEach(license.personalInfoFields, id: \.label) { field in
                        FieldRowView(label: field.label, value: field.value)
                    }
                }
            }

            if !license.licenseDetailFields.isEmpty {
                Section("License Details") {
                    ForEach(license.licenseDetailFields, id: \.label) { field in
                        if field.label == "Expiration Date" && license.isExpired {
                            FieldRowView(label: field.label, value: field.value, isExpired: true)
                        } else {
                            FieldRowView(label: field.label, value: field.value)
                        }
                    }
                }
            }

            if !license.addressFields.isEmpty {
                Section("Address") {
                    ForEach(license.addressFields, id: \.label) { field in
                        FieldRowView(label: field.label, value: field.value)
                    }
                }
            }

            if !license.otherFields.isEmpty {
                Section("Other Fields") {
                    ForEach(license.otherFields, id: \.id) { field in
                        let label = AAMVAFieldDefinitions.displayLabels[field.id] ?? field.id
                        FieldRowView(label: label, value: field.value)
                    }
                }
            }
        }
        .navigationTitle("Scan Results")
        .navigationBarBackButtonHidden(true)
        .safeAreaInset(edge: .bottom) {
            Button(action: onScanAnother) {
                Text("Scan Another")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
            .background(.bar)
        }
    }
}
