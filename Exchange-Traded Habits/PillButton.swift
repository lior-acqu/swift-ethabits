//
//  PillButton.swift
//  Exchange-Traded Habits
//
//  The capsule buttons and badges in the sidebar: a dark fill in the
//  button's hue, a thin border in the same hue and light tinted text.
//  The border brightens on hover; a selected button (e.g. "Done" when the
//  habit is done today) gets a bright border and a soft glow.
//  Like a styled <button> with :hover and an .is-selected class in CSS.
//

import SwiftUI

extension View {
    /// The pointing-hand cursor while hovering, like `cursor: pointer` in
    /// CSS. Disabled controls keep the normal arrow.
    func pointerCursor(enabled: Bool = true) -> some View {
        pointerStyle(enabled ? .link : nil)
    }
}

/// The shared look of pill buttons and badges.
private struct PillBackground: ViewModifier {
    let tint: Color
    var isSelected = false
    var isHovered = false

    func body(content: Content) -> some View {
        let shape = Capsule()
        content
            .foregroundStyle(tint.mix(with: .white, by: 0.72))
            .background(tint.opacity(0.22), in: shape)
            .overlay {
                shape.strokeBorder(borderColor, lineWidth: isSelected ? 1.5 : 1)
            }
            .shadow(color: isSelected ? tint.opacity(0.75) : .clear, radius: 7)
    }

    private var borderColor: Color {
        if isSelected { return tint.mix(with: .white, by: 0.6) }
        return tint.opacity(isHovered ? 0.85 : 0.45)
    }
}

extension View {
    /// The pill look without any interaction, e.g. for the change badge.
    func pillBackground(tint: Color) -> some View {
        modifier(PillBackground(tint: tint))
    }
}

/// A capsule button in the sidebar style:
/// `PillButton("Done", tint: Theme.positive, isSelected: true) { … }`.
///
/// The look is applied to this view, not inside a ButtonStyle. SwiftUI
/// doesn't always re-apply a ButtonStyle when only the style's own
/// properties change (like `isSelected`), which left Done/Missed showing
/// the old selection after the first click. A plain view always updates
/// when its inputs change, like a React component with new props.
struct PillButton: View {
    let title: String
    let tint: Color
    var isSelected = false
    var role: ButtonRole?
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovered = false

    init(_ title: String, tint: Color, isSelected: Bool = false, role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.title = title
        self.tint = tint
        self.isSelected = isSelected
        self.role = role
        self.action = action
    }

    var body: some View {
        Button(role: role, action: action) {
            PillLabel(title: title)
        }
        .buttonStyle(PressFeedbackStyle(tint: tint))
        .modifier(PillBackground(tint: tint, isSelected: isSelected, isHovered: isHovered && isEnabled))
        .opacity(isEnabled ? 1 : 0.4)
        .pointerCursor(enabled: isEnabled)
        .onHover { isHovered = $0 }
        .animation(.easeOut(duration: 0.15), value: isHovered)
        .animation(.easeOut(duration: 0.2), value: isSelected)
    }
}

/// A round pill button with an icon, e.g. the globe that opens a habit's
/// website. Same height and look as `PillButton`.
struct PillIconButton: View {
    let systemImage: String
    let tint: Color
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            // An invisible label sets the height, so the circle matches
            // the text buttons next to it.
            PillLabel(title: " ")
                .hidden()
                .overlay { Image(systemName: systemImage).font(.system(size: 14)) }
                .aspectRatio(1, contentMode: .fill)
                .fixedSize()
                .contentShape(Circle())
        }
        .buttonStyle(PressFeedbackStyle(tint: tint))
        .modifier(PillBackground(tint: tint, isHovered: isHovered && isEnabled))
        .opacity(isEnabled ? 1 : 0.4)
        .pointerCursor(enabled: isEnabled)
        .onHover { isHovered = $0 }
        .animation(.easeOut(duration: 0.15), value: isHovered)
    }
}

/// The text and size shared by all pill buttons, so they line up.
private struct PillLabel: View {
    let title: String

    var body: some View {
        Text(title)
            .sansFont(13)
            .lineLimit(1)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .contentShape(Capsule())
    }
}

/// The button for Apple Intelligence actions (Analyze, Suggest Habits):
/// the same size as the pill buttons, filled with a gradient from a light
/// positive blue to a light negative pink, with dark text and a soft grey
/// glow that gets a little stronger on hover.
struct AIButton: View {
    let title: String
    let action: () -> Void

    @Environment(\.isEnabled) private var isEnabled
    @State private var isHovered = false

    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    private static let gradient = LinearGradient(
        colors: [
            Theme.positive.mix(with: .white, by: 0.65),
            Theme.negative.mix(with: .white, by: 0.65),
        ],
        startPoint: .leading,
        endPoint: .trailing
    )

    var body: some View {
        Button(action: action) {
            PillLabel(title: title)
        }
        .buttonStyle(PressFeedbackStyle(tint: .black))
        .foregroundStyle(Theme.aiButtonText)
        .background(Self.gradient, in: Capsule())
        .shadow(color: Color.white.opacity(isEnabled ? (isHovered ? 0.45 : 0.28) : 0), radius: 7)
        .opacity(isEnabled ? 1 : 0.4)
        .pointerCursor(enabled: isEnabled)
        .onHover { isHovered = $0 }
        .animation(.easeOut(duration: 0.15), value: isHovered)
    }
}

/// Only the pressed effect: a slightly stronger fill while the mouse is
/// down. It depends on nothing but the press itself, so it can't go stale.
private struct PressFeedbackStyle: ButtonStyle {
    let tint: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(tint.opacity(configuration.isPressed ? 0.14 : 0), in: Capsule())
    }
}
