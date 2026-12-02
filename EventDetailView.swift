import SwiftUI

/// Screen 2 — Event detail with hero image, info tiles, about, who's going, Join button.
struct EventDetailView: View {
    let event: Event
    @Binding var path: [EventRoute]

    @EnvironmentObject private var store: EventStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var showFullSheet = false

    private var current: Event { store.latest(event) }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                hero
                content
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        UnevenRoundedRectangle(topLeadingRadius: 24, topTrailingRadius: 24, style: .continuous)
                            .fill(Color.white)
                    )
                    .padding(.top, -24)
            }
        }
        .ignoresSafeArea(edges: .top)
        .background(Color.white)
        .safeAreaInset(edge: .bottom) { bottomBar }
        .navigationBarBackButtonHidden()
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                CircleIconButton(systemName: "chevron.left") { dismiss() }
            }
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: "\(current.title) — \(Fmt.shortDay.string(from: current.start)), \(current.address)") {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.ink)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(.white))
                }
            }
        }
        .sheet(isPresented: $showFullSheet) {
            EventFullSheet(event: current)
                .presentationDetents([.height(330)])
                .presentationCornerRadius(28)
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: Sections

    private var hero: some View {
        ArtworkView(colors: current.colors, symbol: current.symbol, imageName: current.imageName, symbolSize: 60)
            .frame(height: 340)
            .frame(maxWidth: .infinity)
            .clipped()
            .overlay(alignment: .bottom) {
                HStack(spacing: 5) {
                    Capsule().fill(.white).frame(width: 16, height: 5)
                    Circle().fill(.white.opacity(0.6)).frame(width: 5, height: 5)
                    Circle().fill(.white.opacity(0.6)).frame(width: 5, height: 5)
                }
                .padding(.bottom, 36)
            }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 8) {
                Tag(text: current.category)
                Text(current.title)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Color.ink)
                Label(current.address, systemImage: "mappin.and.ellipse")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.muted)
            }

            HStack(spacing: 10) {
                InfoTile(icon: "calendar", label: "Date", value: Fmt.shortDay.string(from: current.start))
                InfoTile(icon: "clock", label: "Time", value: Fmt.time.string(from: current.start))
                InfoTile(icon: "ticket", label: "Entry", value: current.entry)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("About").font(.system(size: 16, weight: .bold)).foregroundStyle(Color.ink)
                Text(current.about)
                    .font(.system(size: 14))
                    .foregroundStyle(Color.muted)
                    .lineSpacing(3)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Who's going").font(.system(size: 16, weight: .bold)).foregroundStyle(Color.ink)
                HStack(spacing: 10) {
                    AvatarStack(attendees: current.attendees)
                    let others = max(0, current.goingCount - min(4, current.attendees.count))
                    Text("+\(others) people are going")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.muted)
                }
            }
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 12) {
            Button(action: openMaps) {
                Image(systemName: "mappin.and.ellipse")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.brand)
                    .frame(width: 50, height: 50)
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Color.line))
            }
            .buttonStyle(.plain)

            if store.isJoined(current) {
                Button { path.append(.joined(current)) } label: {
                    Label("You're going", systemImage: "checkmark")
                }
                .buttonStyle(PrimaryButtonStyle(color: .success))
            } else if current.isFull {
                Button { showFullSheet = true } label: {
                    Label("Event full · Join waitlist", systemImage: "list.bullet.clipboard")
                }
                .buttonStyle(PrimaryButtonStyle())
            } else {
                Button {
                    store.join(current)
                    path.append(.joined(current))
                } label: {
                    Label("Join Event", systemImage: "plus")
                }
                .buttonStyle(PrimaryButtonStyle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(Color.white.shadow(.drop(color: .black.opacity(0.05), radius: 8, y: -2)))
    }

    private func openMaps() {
        let q = current.address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "http://maps.apple.com/?q=\(q)") { openURL(url) }
    }
}

// MARK: - Pieces

struct InfoTile: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(label, systemImage: icon)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(Color.muted)
            Text(value)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct AvatarStack: View {
    let attendees: [Attendee]

    var body: some View {
        HStack(spacing: -8) {
            ForEach(Array(attendees.prefix(4).enumerated()), id: \.offset) { _, a in
                Text(a.initials)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(a.color))
                    .overlay(Circle().stroke(Color.white, lineWidth: 2))
            }
        }
    }
}

#Preview {
    NavigationStack {
        EventDetailView(event: Event.samples[0], path: .constant([]))
    }
    .environmentObject(EventStore())
}
