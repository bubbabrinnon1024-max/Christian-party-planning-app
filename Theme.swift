//
//  Theme.swift
//  Christian Party Planner
//
//  Created by timothy on 5/24/26.
//


import SwiftUI

/// Clean, minimal palette mirroring the web app.
enum Theme {
    static let bg      = Color(hex: 0xFFFFFF)
    static let surface = Color(hex: 0xFFFFFF)
    static let raised  = Color(hex: 0xFAFAFA)
    static let ink     = Color(hex: 0x1A1A1A)
    static let muted   = Color(hex: 0x6E6E6E)
    static let faint   = Color(hex: 0x9A9A9A)
    static let line    = Color(hex: 0xEBEBEB)
    static let line2   = Color(hex: 0xE0E0E0)

    static let green = Color(hex: 0x2E7D57)
    static let amber = Color(hex: 0xB5872A)
    static let red   = Color(hex: 0xB3402E)

    static let church = Color(hex: 0x2E6B7D)
    static let party  = Color(hex: 0xB5723A)
    static let study  = Color(hex: 0x6B4A78)
    static let other  = Color(hex: 0x5A6B3A)

    static func accent(for type: EventType) -> Color {
        switch type {
        case .church: return church
        case .party:  return party
        case .study:  return study
        case .other:  return other
        }
    }

    // Serif display font (system "New York"), sans body uses the default.
    static func serif(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red:   Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue:  Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

// MARK: - Reusable UI pieces

/// A bordered card container with the app's clean styling.
struct CardBackground: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Theme.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Theme.line, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

extension View {
    func card(padding: CGFloat = 16) -> some View {
        modifier(CardBackground(padding: padding))
    }
}

/// Primary filled button label style.
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(.white)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(configuration.isPressed ? Color(hex: 0x333333) : Theme.ink)
            .clipShape(RoundedRectangle(cornerRadius: 9))
    }
}

// MARK: - Formatting helpers

enum Fmt {
    static func date(_ d: Date?) -> String {
        guard let d else { return "" }
        let f = DateFormatter()
        f.dateFormat = "EEE, MMM d"
        return f.string(from: d)
    }

    static func time(_ d: Date?) -> String {
        guard let d else { return "" }
        let f = DateFormatter()
        f.timeStyle = .short
        f.dateStyle = .none
        return f.string(from: d)
    }

    static func money(_ v: Double) -> String {
        String(format: "$%.2f", v)
    }
}