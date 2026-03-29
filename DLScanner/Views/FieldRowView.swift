import SwiftUI

struct FieldRowView: View {
    let label: String
    let value: String
    var isExpired: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack {
                Text(value)
                    .font(.body)
                    .foregroundStyle(isExpired ? .red : .primary)

                if isExpired {
                    Text("Expired")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red)
                        .clipShape(Capsule())
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}
