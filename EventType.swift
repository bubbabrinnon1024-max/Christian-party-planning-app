//
//  EventType.swift
//  Christian Party Planner
//
//  Created by timothy on 5/24/26.
//


import Foundation

// MARK: - Event type

enum EventType: String, Codable, CaseIterable, Identifiable {
    case church, party, study, other
    var id: String { rawValue }

    var label: String {
        switch self {
        case .church: return "Church Event"
        case .party:  return "Family Party"
        case .study:  return "Bible Study"
        case .other:  return "Other Gathering"
        }
    }

    var symbol: String {
        switch self {
        case .church: return "building.columns"
        case .party:  return "gift"
        case .study:  return "book"
        case .other:  return "party.popper"
        }
    }
}

// MARK: - RSVP

enum RSVP: String, Codable {
    case yes, no, pending
}

// MARK: - Sub-models

struct Guest: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var rsvp: RSVP = .pending
}

struct TaskItem: Identifiable, Codable, Hashable {
    var id = UUID()
    var text: String
    var done: Bool = false
}

struct BudgetItem: Identifiable, Codable, Hashable {
    var id = UUID()
    var item: String
    var amount: Double
}

struct Verse: Codable, Hashable {
    var text: String
    var reference: String
}

// MARK: - Event

struct Event: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String = ""
    var type: EventType = .church
    var date: Date? = nil
    var time: Date? = nil
    var location: String = ""
    var verse: Verse = Verses.random()
    var prayer: String = ""
    var guests: [Guest] = []
    var tasks: [TaskItem] = []
    var budget: [BudgetItem] = []

    var goingCount: Int { guests.filter { $0.rsvp == .yes }.count }
    var pendingCount: Int { guests.filter { $0.rsvp == .pending }.count }
    var noCount: Int { guests.filter { $0.rsvp == .no }.count }
    var tasksDone: Int { tasks.filter { $0.done }.count }
    var taskProgress: Double {
        tasks.isEmpty ? 0 : Double(tasksDone) / Double(tasks.count)
    }
    var budgetTotal: Double { budget.reduce(0) { $0 + $1.amount } }
}

// MARK: - Verses

enum Verses {
    static let all: [Verse] = [
        Verse(text: "For where two or three gather in my name, there am I with them.", reference: "Matthew 18:20"),
        Verse(text: "Above all, love each other deeply, because love covers over a multitude of sins.", reference: "1 Peter 4:8"),
        Verse(text: "Offer hospitality to one another without grumbling.", reference: "1 Peter 4:9"),
        Verse(text: "This is the day the Lord has made; let us rejoice and be glad in it.", reference: "Psalm 118:24"),
        Verse(text: "And let us consider how we may spur one another on toward love and good deeds.", reference: "Hebrews 10:24"),
        Verse(text: "Give thanks to the Lord, for he is good; his love endures forever.", reference: "Psalm 107:1")
    ]

    static func random() -> Verse {
        all.randomElement() ?? all[0]
    }

    /// A stable verse-of-the-day based on the calendar day.
    static func ofDay() -> Verse {
        let day = Calendar.current.component(.day, from: Date())
        return all[day % all.count]
    }
}