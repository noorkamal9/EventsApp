import SwiftUI

/// Admin screen 2 — Review a single listing with a checklist, Reject / Approve.
struct ReviewListingView: View {
    let listing: Listing
    @Binding var path: [ApprovalRoute]

    @EnvironmentObject private var store: ApprovalStore
    @State private var checklist: [ChecklistItem]
    @State private var showReject = false

    init(listing: Listing, path: Binding<[ApprovalRoute]>) {
        self.listing = listing
        self._path = path
        self._checklist = State(initialValue: listing.checklist)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ZStack(alignment: .topLeading) {
                    ArtworkView(colors: listing.colors, symbol: listing.symbol, symbolSize: 40)
                        .frame(height: 170)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                    Label(listing.status == .pending ? "Pending review" : listing.status.title,
                          systemImage: listing.status.icon)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(listing.status == .pending ? Color(hex: 0x8A5A00) : listing.status.tint)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color(hex: 0xFFF4D6), in: Capsule())
                        .padding(12)
                }

                Tag(text: listing.category)

                VStack(alignment: .leading, spacing: 4) {
                    Text(listing.title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Color.ink)
                    Text("by \(listing.provider) · \(listing.area)")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.muted)
                }

                Text(listing.summary)
                    .font(.system(size: 14))
                    .foregroundStyle(Color.muted)
                    .lineSpacing(3)

                checklistCard

                if listing.status == .rejected, let note = listing.rejectionNote {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(listing.rejectionReason?.rawValue ?? "Rejected")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Color.danger)
                        Text(note).font(.system(size: 13)).foregroundStyle(Color.ink)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(14)
                    .background(Color.dangerSoft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
            .padding(20)
        }
        .background(Color.white)
        .navigationTitle("Review Listing")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            if listing.status == .pending { actionBar }
        }
        .sheet(isPresented: $showReject) {
            RejectionSheet { reason, note in
                store.reject(listing.id, reason: reason, note: note)
                showReject = false
                path.removeLast()
            }
            .presentationDetents([.height(500), .large])
            .presentationCornerRadius(28)
            .presentationDragIndicator(.visible)
        }
    }

    private var checklistCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Review checklist")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.ink)

            ForEach($checklist) { $item in
                Button {
                    item.done.toggle()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: item.done ? "checkmark.square.fill" : "square")
                            .font(.system(size: 18))
                            .foregroundStyle(item.done ? Color.brand : Color.muted.opacity(0.6))
                        Text(item.title)
                            .font(.system(size: 13))
                            .foregroundStyle(Color.ink)
                        Spacer()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(listing.status != .pending)
            }
        }
        .padding(16)
        .background(Color.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var actionBar: some View {
        HStack(spacing: 12) {
            Button { showReject = true } label: {
                Label("Reject", systemImage: "xmark")
            }
            .buttonStyle(OutlineButtonStyle(color: .danger))

            Button {
                store.approve(listing.id, checklist: checklist)
                path.append(.approved(listing.id))
            } label: {
                Label("Approve", systemImage: "checkmark")
            }
            .buttonStyle(PrimaryButtonStyle(color: .success))
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(Color.white)
    }
}

#Preview {
    NavigationStack {
        ReviewListingView(listing: Listing.samples[0], path: .constant([]))
    }
    .environmentObject(ApprovalStore())
}
