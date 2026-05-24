//
//  EventStore.swift
//  Christian Party Planner
//
//  Created by timothy on 5/24/26.
//


import Foundation
import Combine

/// Holds all events and persists them to the app's Documents directory as JSON.
final class EventStore: ObservableObject {
    @Published var events: [Event] = [] {
        didSet { save() }
    }

    private let fileURL: URL = {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return dir.appendingPathComponent("faithful-gatherings.json")
    }()

    init() {
        load()
    }

    // MARK: Persistence

    private func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        if let decoded = try? JSONDecoder().decode([Event].self, from: data) {
            events = decoded
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(events) else { return }
        try? data.write(to: fileURL, options: [.atomic])
    }

    // MARK: Mutations

    func add(_ event: Event) {
        events.insert(event, at: 0)
    }

    func update(_ event: Event) {
        guard let i = events.firstIndex(where: { $0.id == event.id }) else { return }
        events[i] = event
    }

    func delete(_ event: Event) {
        events.removeAll { $0.id == event.id }
    }

    /// Events sorted by date, undated last.
    var sorted: [Event] {
        events.sorted {
            ($0.date ?? .distantFuture) < ($1.date ?? .distantFuture)
        }
    }
}