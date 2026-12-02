import SwiftUI

/// Screen 1 — Events list (featured card, filter chips, upcoming list).
/// Tapping a full event shows the "This event is full" sheet (screen 4).
struct EventsListView: View {
    @EnvironmentObject private var store: EventStore
    @State private var path: [EventRoute] = []
    @State private var filter: EventFilter = .thisWeek
    @State private var fullEvent: Event?

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let featured = store.featured {
                        Button { open(featured) } label: { FeaturedEventCard(event: featured) }
                            .buttonStyle(.plain)
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(EventFilter.allCases) { f in
                                Chip(title: f.title, isSelected: f == filter) {
                                    withAnimation(.snappy) { filter = f }
                                }
                            }
                        }
                    }

                    SectionHeader(title: "Upcoming")

                    VStack(spacing: 12) {
                        ForEach(store.events(for: filter)) { event in
                            Button { open(event) } label: { EventRow(event: event) }
                                .buttonStyle(.plain)
                        }
                    }
                }
                .padding(20)
            }
            .background(Color.surface)
            .navigationTitle("Events")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: EventRoute.self) { route in
                switch route {
                case .detail(let event): EventDetailView(event: event, path: $path)
                case .joined(let event): EventJoinedView(event: event, path: $path)
                }
            }
            .sheet(item: $fullEvent) { event in
                EventFullSheet(event: event)
                    .presentationDetents([.height(330)])
                    .presentationCornerRadius(28)
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private func open(_ event: Event) {
        let event = store.latest(event)
        if event.isFull && !store.isJoined(event) {
            fullEvent = event
        } else {
            path.append(.detail(event))
        }
    }
}

// MARK: - Featured card

struct FeaturedEventCard: View {
    let event: Event

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            ArtworkView(colors: event.colors, symbol: event.symbol, imageName: event.imageName, symbolSize: 44)
                .frame(height: 170)
                .frame(maxWidth: .infinity)
                .clipped()

            LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .center, endPoint: .bottom)

            VStack(alignment: .leading, spacing: 6) {
                Tag(text: "Featured", foreground: .white, background: .danger)
                Text(event.title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                Text("\(Fmt.shortDay.string(from: event.start)) · \(Fmt.time.string(from: event.start)) · \(event.entry == "Free" ? "Free entry" : event.entry)")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .padding(16)
        }
        .frame(height: 170)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

// MARK: - Row

struct EventRow: View {
    let event: Event

    var body: some View {
        HStack(spacing: 12) {
            DateTile(date: event.start)

            ArtworkView(colors: event.colors, symbol: event.symbol, imageName: event.imageName, symbolSize: 18)
                .frame(width: 44, height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                Text("\(event.venue) · \(Fmt.time.string(from: event.start))")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.muted)
                AttendanceLabel(event: event)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.muted)
        }
        .padding(12)
        .cardStyle()
    }
}

struct DateTile: View {
    let date: Date

    var body: some View {
        VStack(spacing: 0) {
            Text(Fmt.month.string(from: date).uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color.danger)
            Text(Fmt.day.string(from: date))
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.ink)
        }
        .frame(width: 40, height: 44)
        .background(Color.surface, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

struct AttendanceLabel: View {
    let event: Event

    var body: some View {
        let (text, color): (String, Color) = {
            if event.isFull { return ("Full · join the waitlist", .danger) }
            if let left = event.spotsLeft, left <= 10 { return ("\(left) spots left", .warning) }
            return ("\(event.goingCount) going", .brand)
        }()

        Label(text, systemImage: "person.2.fill")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(color)
            .labelStyle(.titleAndIcon)
    }
}

#Preview {
    EventsListView().environmentObject(EventStore())
}
