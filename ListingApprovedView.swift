import SwiftUI

/// Admin screen 4 — "Listing Approved" confirmation.
struct ListingApprovedView: View {
    let listing: Listing
    @Binding var path: [ApprovalRoute]
    @EnvironmentObject private var store: ApprovalStore

    var body: some View {
        let remaining = store.count(.pending)

        VStack(spacing: 0) {
            Spacer()

            SuccessBadge()

            Text("Listing Approved")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color.ink)
                .padding(.top, 20)

            Text("\(Text(listing.title).bold().foregroundColor(Color.ink)) is now live in Discover. The provider has been notified.")
                .font(.system(size: 14))
                .foregroundStyle(Color.muted)
                .multilineTextAlignment(.center)
                .padding(.top, 6)
                .padding(.horizontal, 20)

            Spacer()
            Spacer()

            VStack(spacing: 12) {
                Button("View in Discover") {
                    // TODO: deep-link into the public Discover tab
                    path.removeAll()
                }
                .buttonStyle(OutlineButtonStyle())

                if let next = store.nextPending {
                    Button("Next Listing (\(remaining) left)") {
                        path = [.review(next.id)]
                    }
                    .buttonStyle(PrimaryButtonStyle())
                } else {
                    Button("Back to Approvals") { path.removeAll() }
                        .buttonStyle(PrimaryButtonStyle())
                }
            }
        }
        .padding(20)
        .background(Color.white)
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    NavigationStack {
        ListingApprovedView(listing: Listing.samples[0], path: .constant([]))
    }
    .environmentObject(ApprovalStore())
}
