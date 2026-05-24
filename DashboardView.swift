import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var store: EventStore
    @State private var creating = false

    private let verse = Verses.ofDay()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    verseBanner

                    if store.events.isEmpty {
                        emptyState
                    } else {
                        list
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { brand }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { creating = true } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .tint(Theme.ink)
                }
            }
            .sheet(isPresented: $creating) {
                CreateEventView { newEvent in
                    store.add(newEvent)
                }
            }
        }
    }

    // MARK: Pieces

    private var brand: some View {
        HStack(spacing: 9) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Theme.ink)
                .frame(width: 30, height: 30)
                .overlay(Image(systemName: "sparkles")
                    .font(.system(size: 14))
                    .foregroundStyle(.white))
            VStack(alignment: .leading, spacing: 0) {
                Text("Faithful Gatherings")
                    .font(Theme.serif(17))
                    .foregroundStyle(Theme.ink)
            }
        }
    }

    private var verseBanner: some View {
        VStack(spacing: 8) {
            Image(systemName: "heart")
                .font(.system(size: 13))
                .foregroundStyle(Theme.faint)
            Text("\u{201C}\(verse.text)\u{201D}")
                .font(Theme.serif(20, weight: .regular))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text("— \(verse.reference)")
                .font(.system(size: 12.5))
                .foregroundStyle(Theme.faint)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
        .padding(.bottom, 28)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Theme.line).frame(height: 1)
        }
        .padding(.bottom, 28)
    }
    private var list: some View {
        VStack(spacing: 10) {
            ForEach(store.sorted) { event in
                NavigationLink {
                    EventDetailView(event: event)
                } label: {
                    EventCard(event: event)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 0) {
            Circle()
                .fill(Theme.raised)
                .frame(width: 60, height: 60)
                .overlay(Circle().stroke(Theme.line, lineWidth: 1))
                .overlay(Image(systemName: "party.popper")
                    .font(.system(size: 24))
                    .foregroundStyle(Theme.muted))
                .padding(.bottom, 20)
            Text("No gatherings yet")
                .font(Theme.serif(22))
                .padding(.bottom, 8)
            Text("Start planning your first event — a potluck, birthday, Bible study, or anything in between.")
                .font(.system(size: 14.5))
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 340)
                .padding(.bottom, 24)
            Button {
                creating = true
            } label: {
                Label("Plan your first gathering", systemImage: "plus")
            }
            .buttonStyle(PrimaryButtonStyle())
            .frame(maxWidth: 280)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}

// MARK: - Event card

struct EventCard: View {
    let event: Event

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 9) {
                HStack(spacing: 9) {
                    RoundedRectangle(cornerRadius: 7)
                        .fill(Theme.raised)
                        .frame(width: 28, height: 28)
                        .overlay(RoundedRectangle(cornerRadius: 7).stroke(Theme.line, lineWidth: 1))
                        .overlay(Image(systemName: event.type.symbol)
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.accent(for: event.type)))
                    Text(event.type.label.uppercased())
                        .font(.system(size: 11, weight: .medium))
                        .tracking(0.7)
                        .foregroundStyle(Theme.faint)
                }

                Text(event.title.isEmpty ? "Untitled gathering" : event.title)
                    .font(Theme.serif(18))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)

                if event.date != nil || !event.location.isEmpty {
                    HStack(spacing: 14) {
                        if event.date != nil {
                            Label(Fmt.date(event.date), systemImage: "calendar")
                        }
                        if !event.location.isEmpty {
                            Label(event.location, systemImage: "mappin.and.ellipse")
                        }
                    }
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.muted)
                }

                HStack(spacing: 16) {
                    Label("\(event.goingCount) going", systemImage: "person.2")
                    Label("\(event.tasksDone)/\(event.tasks.count) done", systemImage: "checkmark.square")
                }
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(Theme.faint)
            }

            Spacer(minLength: 8)

            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.line2)
                .padding(.top, 4)
        }
        .card(padding: 17)
    }
}
