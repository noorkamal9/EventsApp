# Events App: SwiftUI screens

These files are SwiftUI code for both flows in the design:

**Events (user)**
1. `EventsListView`: featured card, filter chips and the Upcoming list
2. `EventDetailView`: hero image, Date/Time/Entry tiles, About, Who's going and Join Event
3. `EventJoinedView`: "You're going!", Add to Calendar (system sheet) and Back to Events
4. `EventFullSheet`: "This event is full" sheet with Join Waitlist

**Listing Approvals (admin)**
1. `ListingApprovalsView`: stats, Pending/Approved/Rejected tabs and the list waiting for review
2. `ReviewListingView`: listing preview, review checklist, Reject and Approve
3. `RejectionSheet`: reason radio list, message to the provider and Send & Reject
4. `ListingApprovedView`: "Listing Approved", View in Discover and Next Listing (n left)

## Setup (Xcode 15 or later, iOS 17 or later)
1. In Xcode, choose File → New → Project → iOS → App. Name it `EventsApp`, set Interface to SwiftUI and Language to Swift.
2. Delete the `ContentView.swift` and `EventsAppApp.swift` files that Xcode created.
3. Drag the `App`, `Shared`, `Events` and `Approvals` folders into the project. Check "Copy items if needed" and "Create groups".
4. Set the deployment target to iOS 17.0, then press Run (⌘R).

## Photos
Each event has an `imageName` (`heritage-fort`, `beach-cleanup`, `food-market`, `pottery`).
Add images with those names to `Assets.xcassets` and they replace the gradient placeholders automatically.

## Hooking up a backend
All data lives in `EventStore` and `ApprovalStore`. Replace the `samples` arrays and the `// TODO: call your API` lines.
