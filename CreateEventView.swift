import SwiftUI

struct CreateEventView: View {
    var onCreate: (Event) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var type: EventType = .church
    @State private var hasDate = false
    @State private var date = Date()
    @State private var hasTime = false
    @State private var time = Date()
    @State private var location = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    field("What are you planning?") {
                        TextField("e.g. Spring Potluck Fellowship", text: $title)
                            .textFieldStyle(CleanFieldStyle())
                    }

                    VStack(alignment: .leading, spacing: 7) {
                        labelText("Type of gathering")
                        VStack(spacing: 9) {
                            ForEach(EventType.allCases) { t in
                                typeOption(t)
                            }
                        }
                    }

                    field("Location") {
                        TextField("e.g. Fellowship Hall", text: $location)
                            .textFieldStyle(CleanFieldStyle())
                    }

                    Toggle(isOn: $hasDate.animation()) {
                        labelText("Set a date")
                    }
                    .tint(Theme.ink)
                    if hasDate {
                        DatePicker("Date", selection: $date, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                            .tint(Theme.ink)
                    }

                    Toggle(isOn: $hasTime.animation()) {
                        labelText("Set a time")
                    }
                    .tint(Theme.ink)
                    if hasTime {
                        DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }

                    Button {
                        var e = Event()
                        e.title = title.trimmingCharacters(in: .whitespaces)
                        e.type = type
                        e.date = hasDate ? date : nil
                        e.time = hasTime ? time : nil
                        e.location = location.trimmingCharacters(in: .whitespaces)
                        onCreate(e)
                        dismiss()
                    } label: {
                        Label("Create Gathering", systemImage: "sparkles")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                    .opacity(title.trimmingCharacters(in: .whitespaces).isEmpty ? 0.35 : 1)
                    .padding(.top, 4)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("New Gathering")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }.tint(Theme.muted)
                }
            }
        }
    }

    // MARK: Helpers

    private func typeOption(_ t: EventType) -> some View {
        let selected = type == t
        return Button {
            type = t
        } label: {
            HStack(spacing: 9) {
                Image(systemName: t.symbol)
                    .font(.system(size: 16))
                Text(t.label)
                    .font(.system(size: 14, weight: .medium))
                Spacer()
            }
            .foregroundStyle(selected ? .white : Theme.muted)
            .padding(.vertical, 13)
            .padding(.horizontal, 14)
            .background(selected ? Theme.ink : Theme.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(selected ? Theme.ink : Theme.line2, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }

    private func field<Content: View>(_ label: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            labelText(label)
            content()
        }
    }

    private func labelText(_ s: String) -> some View {
        Text(s).font(.system(size: 13, weight: .medium)).foregroundStyle(Theme.ink)
    }
}

/// Bordered text-field style matching the web inputs.
struct CleanFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(.system(size: 15))
            .padding(.vertical, 11)
            .padding(.horizontal, 13)
            .background(Theme.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 9)
                    .stroke(Theme.line2, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 9))
    }
}
