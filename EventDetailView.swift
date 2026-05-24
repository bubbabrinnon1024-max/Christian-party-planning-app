import SwiftUI

struct EventDetailView: View {
    @EnvironmentObject var store: EventStore
    @Environment(\.dismiss) private var dismiss

    @State var event: Event
    @State private var tab: Tab = .guests
    @State private var confirmDelete = false

    enum Tab: String, CaseIterable {
        case guests = "Guests"
        case tasks = "Checklist"
        case details = "Details"
        case budget = "Budget"
        case faith = "Scripture"

        var symbol: String {
            switch self {
            case .guests:  return "person.2"
            case .tasks:   return "checkmark.square"
            case .details: return "calendar"
            case .budget:  return "dollarsign.circle"
            case .faith:   return "book"
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                tabBar
                Group {
                    switch tab {
                    case .guests:  GuestsSection(event: $event)
                    case .tasks:   TasksSection(event: $event)
                    case .details: DetailsSection(event: $event)
                    case .budget:  BudgetSection(event: $event)
                    case .faith:   FaithSection(event: $event)
                    }
                }
                .padding(.top, 24)

                deleteArea
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.bg.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        // Save whenever the local event changes.
        .onChange(of: event) { _, newValue in
            store.update(newValue)
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            RoundedRectangle(cornerRadius: 10)
                .fill(Theme.raised)
                .frame(width: 40, height: 40)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.line, lineWidth: 1))
                .overlay(Image(systemName: event.type.symbol)
                    .font(.system(size: 18))
                    .foregroundStyle(Theme.accent(for: event.type)))
            VStack(alignment: .leading, spacing: 6) {
                Text(event.type.label.uppercased())
                    .font(.system(size: 11, weight: .medium))
                    .tracking(0.7)
                    .foregroundStyle(Theme.faint)
                Text(event.title.isEmpty ? "Untitled gathering" : event.title)
                    .font(Theme.serif(22))
                    .foregroundStyle(Theme.ink)
                metaRow
            }
            Spacer()
        }
        .padding(.top, 4)
        .padding(.bottom, 22)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Theme.line).frame(height: 1)
        }
    }

    @ViewBuilder
    private var metaRow: some View {
        let items = metaItems
        if !items.isEmpty {
            HStack(spacing: 14) {
                ForEach(items, id: \.0) { item in
                    Label(item.1, systemImage: item.0)
                }
            }
            .font(.system(size: 13))
            .foregroundStyle(Theme.muted)
            .padding(.top, 2)
        }
    }

    private var metaItems: [(String, String)] {
        var out: [(String, String)] = []
        if event.date != nil { out.append(("calendar", Fmt.date(event.date))) }
        if event.time != nil { out.append(("clock", Fmt.time(event.time))) }
        if !event.location.isEmpty { out.append(("mappin.and.ellipse", event.location)) }
        return out
    }

    // MARK: Tab bar

    private var tabBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                ForEach(Tab.allCases, id: \.self) { t in
                    Button {
                        tab = t
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: t.symbol).font(.system(size: 13))
                            Text(t.rawValue).font(.system(size: 13.5, weight: .medium))
                        }
                        .foregroundStyle(tab == t ? Theme.ink : Theme.faint)
                        .padding(.vertical, 11)
                        .padding(.horizontal, 12)
                        .overlay(alignment: .bottom) {
                            Rectangle()
                                .fill(tab == t ? Theme.ink : .clear)
                                .frame(height: 2)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .overlay(alignment: .bottom) {
            Rectangle().fill(Theme.line).frame(height: 1)
        }
        .padding(.top, 8)
    }

    // MARK: Delete

    private var deleteArea: some View {
        VStack(alignment: .leading) {
            if confirmDelete {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Delete this gathering permanently?")
                        .font(.system(size: 14))
                    HStack(spacing: 9) {
                        Button("Yes, delete") {
                            store.delete(event)
                            dismiss()
                        }
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.white)
                        .padding(.vertical, 9).padding(.horizontal, 15)
                        .background(Theme.red)
                        .clipShape(RoundedRectangle(cornerRadius: 9))

                        Button("Keep it") { confirmDelete = false }
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Theme.muted)
                            .padding(.vertical, 9).padding(.horizontal, 15)
                            .overlay(RoundedRectangle(cornerRadius: 9).stroke(Theme.line2, lineWidth: 1))
                    }
                }
            } else {
                Button {
                    confirmDelete = true
                } label: {
                    Label("Delete gathering", systemImage: "trash")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Theme.muted)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 22)
        .overlay(alignment: .top) {
            Rectangle().fill(Theme.line).frame(height: 1)
        }
        .padding(.top, 18)
    }
}
