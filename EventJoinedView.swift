import SwiftUI
import EventKit
import EventKitUI

/// Screen 3 — "You're going!" confirmation.
struct EventJoinedView: View {
    let event: Event
    @Binding var path: [EventRoute]
    @State private var showCalendar = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            SuccessBadge()

            Text("You're going!")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color.ink)
                .padding(.top, 20)

            Text("We'll remind you one day before the event.")
                .font(.system(size: 14))
                .foregroundStyle(Color.muted)
                .padding(.top, 6)

            VStack(alignment: .leading, spacing: 10) {
                Text(event.title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.ink)
                DetailLine(icon: "calendar", text: Fmt.longDay.string(from: event.start))
                DetailLine(icon: "clock", text: "\(Fmt.time.string(from: event.start)) – \(Fmt.time.string(from: event.end))")
                DetailLine(icon: "mappin.and.ellipse", text: event.address)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .cardStyle()
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.line))
            .padding(.top, 28)

            Spacer()
            Spacer()

            VStack(spacing: 12) {
                Button { showCalendar = true } label: {
                    Label("Add to Calendar", systemImage: "calendar.badge.plus")
                }
                .buttonStyle(OutlineButtonStyle())

                Button("Back to Events") { path.removeAll() }
                    .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding(20)
        .background(Color.white)
        .navigationBarBackButtonHidden()
        .sheet(isPresented: $showCalendar) {
            AddToCalendarSheet(event: event) { showCalendar = false }
                .ignoresSafeArea()
        }
    }
}

struct DetailLine: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundStyle(Color.brand)
                .frame(width: 18)
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(Color.muted)
        }
    }
}

/// System "New Event" editor, pre-filled. On iOS 17+ this needs no calendar permission.
struct AddToCalendarSheet: UIViewControllerRepresentable {
    let event: Event
    let onDone: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onDone: onDone) }

    func makeUIViewController(context: Context) -> EKEventEditViewController {
        let eventStore = EKEventStore()
        let ek = EKEvent(eventStore: eventStore)
        ek.title = event.title
        ek.startDate = event.start
        ek.endDate = event.end
        ek.timeZone = .bahrain
        ek.location = event.address
        ek.notes = event.about
        ek.addAlarm(EKAlarm(relativeOffset: -86_400)) // 1 day before

        let vc = EKEventEditViewController()
        vc.eventStore = eventStore
        vc.event = ek
        vc.editViewDelegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ uiViewController: EKEventEditViewController, context: Context) {}

    final class Coordinator: NSObject, EKEventEditViewDelegate {
        let onDone: () -> Void
        init(onDone: @escaping () -> Void) { self.onDone = onDone }

        func eventEditViewController(_ controller: EKEventEditViewController,
                                     didCompleteWith action: EKEventEditViewAction) {
            onDone()
        }
    }
}

#Preview {
    NavigationStack {
        EventJoinedView(event: Event.samples[0], path: .constant([]))
    }
}
