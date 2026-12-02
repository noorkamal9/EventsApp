import SwiftUI

@main
struct EventsApp: App {
    @StateObject private var eventStore = EventStore()
    @StateObject private var approvalStore = ApprovalStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(eventStore)
                .environmentObject(approvalStore)
                .tint(.brand)
        }
    }
}

/// Two tabs so both flows from the design can be run side by side.
/// Remove the Admin tab (or move it into a separate admin target) for the public app.
struct RootView: View {
    var body: some View {
        TabView {
            EventsListView()
                .tabItem { Label("Events", systemImage: "calendar") }

            ListingApprovalsView()
                .tabItem { Label("Admin", systemImage: "checkmark.shield") }
        }
    }
}

#Preview {
    RootView()
        .environmentObject(EventStore())
        .environmentObject(ApprovalStore())
}
