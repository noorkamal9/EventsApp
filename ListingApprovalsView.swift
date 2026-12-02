import SwiftUI

/// Admin screen 1 — Listing Approvals dashboard.
struct ListingApprovalsView: View {
    @EnvironmentObject private var store: ApprovalStore
    @State private var path: [ApprovalRoute] = []
    @State private var tab: ListingStatus = .pending

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header

                    HStack(spacing: 10) {
                        ForEach(ListingStatus.allCases) { status in
                            StatCard(status: status, value: store.count(status))
                        }
                    }

                    HStack(spacing: 8) {
                        ForEach(ListingStatus.allCases) { status in
                            Chip(title: status == .pending ? "Pending (\(store.count(.pending)))" : status.title,
                                 isSelected: status == tab) {
                                withAnimation(.snappy) { tab = status }
                            }
                        }
                    }

                    SectionHeader(title: tab.sectionTitle)

                    let items = store.listings(tab)
                    if items.isEmpty {
                        ContentUnavailableView("All caught up",
                                               systemImage: "checkmark.seal",
                                               description: Text("No listings here right now."))
                            .padding(.top, 20)
                    } else {
                        VStack(spacing: 12) {
                            ForEach(items) { listing in
                                Button { path.append(.review(listing.id)) } label: {
                                    ListingRow(listing: listing)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Color.surface)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: ApprovalRoute.self) { route in
                switch route {
                case .review(let id):
                    if let listing = store.listing(id) {
                        ReviewListingView(listing: listing, path: $path)
                    }
                case .approved(let id):
                    if let listing = store.listing(id) {
                        ListingApprovedView(listing: listing, path: $path)
                    }
                }
            }
        }
    }

    private var header: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text("ADMIN")
                    .font(.system(size: 11, weight: .heavy))
                    .tracking(1)
                    .foregroundStyle(Color.muted)
                Text("Listing Approvals")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Color.ink)
            }
            Spacer()
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(Color.ink, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
    }
}

// MARK: - Pieces

struct StatCard: View {
    let status: ListingStatus
    let value: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(status.title, systemImage: status.icon)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(status.tint)
            Text("\(value)")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color.ink)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.line))
    }
}

struct ListingRow: View {
    let listing: Listing

    var body: some View {
        HStack(spacing: 12) {
            ArtworkView(colors: listing.colors, symbol: listing.symbol, symbolSize: 18)
                .frame(width: 46, height: 46)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(listing.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                Text("\(listing.provider) · \(listing.category)")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.muted)
                Text(listing.submitted)
                    .font(.system(size: 11))
                    .foregroundStyle(Color.muted.opacity(0.8))
            }

            Spacer(minLength: 0)

            StatusPill(status: listing.status)
        }
        .padding(12)
        .cardStyle()
    }
}

struct StatusPill: View {
    let status: ListingStatus

    var body: some View {
        let (text, fg, bg): (String, Color, Color) = switch status {
        case .pending:  ("Review", .brand, .brandSoft)
        case .approved: ("Approved", .success, .successSoft)
        case .rejected: ("Rejected", .danger, .dangerSoft)
        }
        Text(text)
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(fg)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(bg, in: Capsule())
    }
}

#Preview {
    ListingApprovalsView().environmentObject(ApprovalStore())
}
