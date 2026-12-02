import SwiftUI

/// Admin screen 3 — "Reason for rejection" bottom sheet.
struct RejectionSheet: View {
    var onSend: (RejectionReason, String) -> Void

    @State private var reason: RejectionReason = .priceOrSchedule
    @State private var note: String = RejectionReason.priceOrSchedule.suggestion
    @FocusState private var noteFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Reason for rejection")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color.ink)
                Text("The provider will see this message.")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.muted)
            }

            VStack(spacing: 0) {
                ForEach(RejectionReason.allCases) { r in
                    Button { select(r) } label: {
                        HStack {
                            Text(r.rawValue)
                                .font(.system(size: 14))
                                .foregroundStyle(Color.ink)
                            Spacer()
                            RadioDot(isOn: r == reason)
                        }
                        .padding(.vertical, 12)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    if r != RejectionReason.allCases.last { Divider() }
                }
            }

            TextField("Message to the provider", text: $note, axis: .vertical)
                .lineLimit(2...5)
                .font(.system(size: 14))
                .focused($noteFocused)
                .padding(12)
                .background(Color.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(noteFocused ? Color.brand : Color.line))

            Button("Send & Reject") {
                onSend(reason, note.trimmingCharacters(in: .whitespacesAndNewlines))
            }
            .buttonStyle(PrimaryButtonStyle(color: .danger))
            .disabled(note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(24)
    }

    /// Swap in the reason's suggested text unless the admin wrote their own message.
    private func select(_ r: RejectionReason) {
        let isUntouched = note.isEmpty || RejectionReason.allCases.contains { $0.suggestion == note }
        reason = r
        if isUntouched { note = r.suggestion }
    }
}

struct RadioDot: View {
    let isOn: Bool

    var body: some View {
        ZStack {
            Circle()
                .stroke(isOn ? Color.brand : Color.line, lineWidth: 2)
                .frame(width: 20, height: 20)
            if isOn {
                Circle().fill(Color.brand).frame(width: 10, height: 10)
            }
        }
        .animation(.snappy, value: isOn)
    }
}

#Preview {
    Text("Review").sheet(isPresented: .constant(true)) {
        RejectionSheet { _, _ in }
            .presentationDetents([.height(500)])
    }
}
