import SwiftUI

// MARK: - Guests

struct GuestsSection: View {
    @Binding var event: Event
    @State private var name = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                TextField("Add a guest's name…", text: $name)
                    .textFieldStyle(CleanFieldStyle())
                    .onSubmit(add)
                Button(action: add) {
                    Image(systemName: "plus").font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Theme.ink)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                }
            }
            .padding(.bottom, 16)

            HStack(spacing: 18) {
                Text("\(event.goingCount) going").foregroundStyle(Theme.green)
                Text("\(event.pendingCount) pending").foregroundStyle(Theme.amber)
                Text("\(event.noCount) can't make it").foregroundStyle(Theme.red)
            }
            .font(.system(size: 13, weight: .medium))
            .padding(.bottom, 16)

            if event.guests.isEmpty {
                emptyText("No guests added yet.")
            } else {
                VStack(spacing: 7) {
                    ForEach($event.guests) { $guest in
                        guestRow($guest)
                    }
                }
            }
        }
    }

    private func guestRow(_ guest: Binding<Guest>) -> some View {
        HStack(spacing: 12) {
            Text(guest.wrappedValue.name)
                .font(.system(size: 14.5, weight: .medium))
            Spacer()
            HStack(spacing: 3) {
                rsvpButton("Going", .yes, guest, Theme.green)
                rsvpButton("?", .pending, guest, Theme.amber)
                rsvpButton("No", .no, guest, Theme.red)
            }
            Button {
                event.guests.removeAll { $0.id == guest.wrappedValue.id }
            } label: {
                Image(systemName: "xmark").font(.system(size: 13)).foregroundStyle(Theme.faint)
            }
        }
        .card(padding: 11)
    }

    private func rsvpButton(_ label: String, _ value: RSVP, _ guest: Binding<Guest>, _ color: Color) -> some View {
        let active = guest.wrappedValue.rsvp == value
        return Button {
            guest.wrappedValue.rsvp = value
        } label: {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(active ? .white : Theme.muted)
                .padding(.vertical, 6).padding(.horizontal, 11)
                .background(active ? color : Theme.surface)
                .overlay(RoundedRectangle(cornerRadius: 7).stroke(active ? color : Theme.line2, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 7))
        }
        .buttonStyle(.plain)
    }

    private func add() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        event.guests.append(Guest(name: trimmed))
        name = ""
    }
}

// MARK: - Tasks

struct TasksSection: View {
    @Binding var event: Event
    @State private var text = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                TextField("Add a to-do…", text: $text)
                    .textFieldStyle(CleanFieldStyle())
                    .onSubmit(add)
                Button(action: add) {
                    Image(systemName: "plus").font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Theme.ink)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                }
            }
            .padding(.bottom, 16)

            if !event.tasks.isEmpty {
                HStack(spacing: 12) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Theme.line).frame(height: 6)
                            Capsule().fill(Theme.green)
                                .frame(width: geo.size.width * event.taskProgress, height: 6)
                        }
                    }
                    .frame(height: 6)
                    Text("\(Int(event.taskProgress * 100))% complete")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Theme.muted)
                        .fixedSize()
                }
                .padding(.bottom, 18)
            }

            if event.tasks.isEmpty {
                emptyText("No tasks yet. What needs doing?")
            } else {
                VStack(spacing: 7) {
                    ForEach($event.tasks) { $task in
                        taskRow($task)
                    }
                }
            }
        }
    }

    private func taskRow(_ task: Binding<TaskItem>) -> some View {
        HStack(spacing: 12) {
            Button {
                task.wrappedValue.done.toggle()
            } label: {
                RoundedRectangle(cornerRadius: 6)
                    .fill(task.wrappedValue.done ? Theme.green : Theme.surface)
                    .frame(width: 22, height: 22)
                    .overlay(RoundedRectangle(cornerRadius: 6)
                        .stroke(task.wrappedValue.done ? Theme.green : Theme.line2, lineWidth: 1.5))
                    .overlay(task.wrappedValue.done
                             ? Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
                             : nil)
            }
            .buttonStyle(.plain)

            Text(task.wrappedValue.text)
                .font(.system(size: 14.5))
                .strikethrough(task.wrappedValue.done, color: Theme.faint)
                .foregroundStyle(task.wrappedValue.done ? Theme.faint : Theme.ink)
            Spacer()
            Button {
                event.tasks.removeAll { $0.id == task.wrappedValue.id }
            } label: {
                Image(systemName: "xmark").font(.system(size: 13)).foregroundStyle(Theme.faint)
            }
        }
        .card(padding: 11)
    }

    private func add() {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        event.tasks.append(TaskItem(text: trimmed))
        text = ""
    }
}

// MARK: - Details

struct DetailsSection: View {
    @Binding var event: Event
    @State private var editing = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                stat(value: "\(event.goingCount)", label: "Guests going")
                stat(value: "\(event.tasksDone)/\(event.tasks.count)", label: "Tasks done")
                stat(value: Fmt.money(event.budgetTotal), label: "Budgeted")
            }
            .padding(.bottom, 22)

            VStack(alignment: .leading, spacing: 9) {
                Image(systemName: "book").font(.system(size: 16)).foregroundStyle(Theme.muted)
                Text("\u{201C}\(event.verse.text)\u{201D}")
                    .font(Theme.serif(17))
                    .foregroundStyle(Theme.ink)
                Text("— \(event.verse.reference)")
                    .font(.system(size: 12.5)).foregroundStyle(Theme.faint)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .background(Theme.raised)
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(Theme.line, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 11))
            .padding(.bottom, 18)

            Button {
                editing = true
            } label: {
                Label("Edit details", systemImage: "pencil")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Theme.muted)
                    .padding(.vertical, 9).padding(.horizontal, 15)
                    .overlay(RoundedRectangle(cornerRadius: 9).stroke(Theme.line2, lineWidth: 1))
            }
        }
        .sheet(isPresented: $editing) {
            EditDetailsView(event: $event)
        }
    }

    private func stat(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value).font(Theme.serif(22)).foregroundStyle(Theme.ink)
            Text(label).font(.system(size: 12)).foregroundStyle(Theme.faint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: 16)
    }
}

struct EditDetailsView: View {
    @Binding var event: Event
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var location = ""
    @State private var hasDate = false
    @State private var date = Date()
    @State private var hasTime = false
    @State private var time = Date()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    labeled("Title") {
                        TextField("Title", text: $title).textFieldStyle(CleanFieldStyle())
                    }
                    labeled("Location") {
                        TextField("Location", text: $location).textFieldStyle(CleanFieldStyle())
                    }
                    Toggle("Set a date", isOn: $hasDate.animation()).tint(Theme.ink)
                        .font(.system(size: 13, weight: .medium))
                    if hasDate {
                        DatePicker("Date", selection: $date, displayedComponents: .date)
                            .datePickerStyle(.graphical).tint(Theme.ink)
                    }
                    Toggle("Set a time", isOn: $hasTime.animation()).tint(Theme.ink)
                        .font(.system(size: 13, weight: .medium))
                    if hasTime {
                        DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Edit Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }.tint(Theme.muted)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        event.title = title.trimmingCharacters(in: .whitespaces)
                        event.location = location.trimmingCharacters(in: .whitespaces)
                        event.date = hasDate ? date : nil
                        event.time = hasTime ? time : nil
                        dismiss()
                    }
                    .tint(Theme.ink)
                    .fontWeight(.semibold)
                }
            }
            .onAppear {
                title = event.title
                location = event.location
                if let d = event.date { hasDate = true; date = d }
                if let t = event.time { hasTime = true; time = t }
            }
        }
    }

    private func labeled<Content: View>(_ label: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(label).font(.system(size: 13, weight: .medium)).foregroundStyle(Theme.ink)
            content()
        }
    }
}

// MARK: - Budget

struct BudgetSection: View {
    @Binding var event: Event
    @State private var item = ""
    @State private var amount = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                TextField("Item (e.g. cake, drinks)", text: $item)
                    .textFieldStyle(CleanFieldStyle())
                TextField("$", text: $amount)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(CleanFieldStyle())
                    .frame(width: 90)
                Button(action: add) {
                    Image(systemName: "plus").font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Theme.ink)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                }
            }
            .padding(.bottom, 16)

            if event.budget.isEmpty {
                emptyText("No budget items yet.")
            } else {
                VStack(spacing: 7) {
                    ForEach($event.budget) { $b in
                        HStack(spacing: 12) {
                            Text(b.item).font(.system(size: 14.5, weight: .medium))
                            Spacer()
                            Text(Fmt.money(b.amount)).font(Theme.serif(16))
                            Button {
                                event.budget.removeAll { $0.id == b.id }
                            } label: {
                                Image(systemName: "xmark").font(.system(size: 13)).foregroundStyle(Theme.faint)
                            }
                        }
                        .card(padding: 11)
                    }
                }

                HStack {
                    Text("Total").font(.system(size: 14, weight: .medium)).foregroundStyle(Theme.muted)
                    Spacer()
                    Text(Fmt.money(event.budgetTotal)).font(Theme.serif(22))
                }
                .padding(15)
                .background(Theme.raised)
                .overlay(RoundedRectangle(cornerRadius: 11).stroke(Theme.line, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 11))
                .padding(.top, 14)
            }
        }
    }

    private func add() {
        let trimmed = item.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        let value = Double(amount) ?? 0
        event.budget.append(BudgetItem(item: trimmed, amount: value))
        item = ""; amount = ""
    }
}

// MARK: - Faith

struct FaithSection: View {
    @Binding var event: Event

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 9) {
                Image(systemName: "book").font(.system(size: 18)).foregroundStyle(Theme.muted)
                Text("\u{201C}\(event.verse.text)\u{201D}")
                    .font(Theme.serif(20))
                    .foregroundStyle(Theme.ink)
                Text("— \(event.verse.reference)")
                    .font(.system(size: 12.5)).foregroundStyle(Theme.faint)
                Button {
                    event.verse = Verses.random()
                } label: {
                    Label("New verse", systemImage: "sparkles")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Theme.muted)
                        .padding(.vertical, 8).padding(.horizontal, 13)
                        .overlay(RoundedRectangle(cornerRadius: 9).stroke(Theme.line2, lineWidth: 1))
                }
                .padding(.top, 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
            .background(Theme.raised)
            .overlay(RoundedRectangle(cornerRadius: 11).stroke(Theme.line, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 11))
            .padding(.bottom, 22)

            Text("Prayer & intentions")
                .font(.system(size: 13, weight: .medium)).foregroundStyle(Theme.ink)
                .padding(.bottom, 7)
            TextEditor(text: $event.prayer)
                .font(.system(size: 14.5))
                .frame(minHeight: 140)
                .padding(8)
                .scrollContentBackground(.hidden)
                .background(Theme.surface)
                .overlay(RoundedRectangle(cornerRadius: 9).stroke(Theme.line2, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 9))
                .overlay(alignment: .topLeading) {
                    if event.prayer.isEmpty {
                        Text("Write prayers, intentions, or things to give thanks for…")
                            .font(.system(size: 14.5))
                            .foregroundStyle(Theme.faint)
                            .padding(.horizontal, 13).padding(.vertical, 16)
                            .allowsHitTesting(false)
                    }
                }
        }
    }
}

// MARK: - Shared

func emptyText(_ s: String) -> some View {
    Text(s)
        .font(.system(size: 14))
        .foregroundStyle(Theme.faint)
        .padding(.vertical, 14)
}
