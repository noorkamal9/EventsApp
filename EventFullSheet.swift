import SwiftUI

/// Screen 4 — bottom sheet shown when an event has no spots left.
struct EventFullSheet: View {
    let event: Event
    @EnvironmentObject private var store: EventStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let waitlisted = store.isWaitlisted(event)

        VStack(spacing: 12) {
            ZStack {
                Circle().fill(Color.dangerSoft).frame(width: 56, height: 56)
                Image(systemName: "person.crop.circle.badge.xmark")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color.danger)
            }
            .padding(.top, 8)

            Text("This event is full")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.ink)

            Text("All spots for \(event.title) are taken. Join the waitlist and we'll tell you if a spot opens.")
                .font(.system(size: 13))
                .foregroundStyle(Color.muted)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)

            Button {
                store.joinWaitlist(event)
            } label: {
                if waitlisted {
                    Label("You're on the waitlist", systemImage: "checkmark")
                } else {
                    Text("Join Waitlist")
                }
            }
            .buttonStyle(PrimaryButtonStyle(color: waitlisted ? .success : .brand))
            .disabled(waitlisted)
            .padding(.top, 6)

            Button("See other events") { dismiss() }
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.brand)
        }
        .padding(24)
        .animation(.snappy, value: waitlisted)
    }
}

#Preview {
    Text("List").sheet(isPresented: .constant(true)) {
        EventFullSheet(event: Event.samples[3])
            .presentationDetents([.height(330)])
            .environmentObject(EventStore())
    }
}
