import SwiftUI
import UIKit

extension GameType {
    var tint: Color {
        switch self {
        case .matrix: return .indigo
        case .nBack: return .teal
        case .digitSpan: return .purple
        case .speed: return .orange
        case .spatial: return .blue
        case .sequences: return .pink
        }
    }
}

enum Design {
    static let background = Color(uiColor: .systemGroupedBackground)
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)
    static let accent = Color(red: 0.30, green: 0.24, blue: 0.82)
    static let colors: [Color] = [.blue, .orange, .purple, .green, .pink, .cyan]
    static let names = ["синий", "оранжевый", "фиолетовый", "зелёный", "розовый", "голубой"]
    static let two = Array(repeating: GridItem(.flexible(), spacing: 12), count: 2)
    static let three = Array(repeating: GridItem(.flexible(), spacing: 9), count: 3)

    static func clock(_ interval: TimeInterval) -> String {
        let seconds = Int(ceil(max(0, interval)))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    static func percent(_ value: Double) -> String {
        "\(Int((100 * value).rounded())) %"
    }
}

extension View {
    func card(_ radius: CGFloat = 22) -> some View {
        background(Design.surface, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
    }

    func reveal(_ key: Int) -> some View {
        id(key)
            .transition(.scale(scale: 0.92).combined(with: .opacity))
            .animation(.spring(response: 0.32, dampingFraction: 0.82), value: key)
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .opacity(configuration.isPressed ? 0.83 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let action: () -> Void
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 55)
                .foregroundStyle(.white)
                .background(Design.accent.opacity(enabled ? 1 : 0.45), in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(PressStyle())
    }
}

struct OptionCard<Content: View>: View {
    let number: Int?
    let selected: Bool
    let correct: Bool
    let revealed: Bool
    let action: () -> Void
    @ViewBuilder let content: () -> Content

    private var outline: Color {
        if revealed && correct { return .green }
        if selected { return revealed ? .red : .indigo }
        return .clear
    }

    var body: some View {
        Button(action: action) {
            content()
                .frame(maxWidth: .infinity)
                .background(outline.opacity(0.10))
                .card(16)
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(outline, lineWidth: 3)
                }
                .overlay(alignment: .topLeading) {
                    if let number {
                        Text("\(number)").font(.caption2.weight(.bold)).foregroundStyle(.secondary).padding(7)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
    }
}

struct HapticSurface: UIViewRepresentable {
    let pulse: Int
    let error: Bool

    final class Surface: UIView {
        var lastPulse = 0
    }

    func makeUIView(context: Context) -> Surface {
        let view = Surface()
        view.isUserInteractionEnabled = false
        view.lastPulse = pulse
        return view
    }

    func updateUIView(_ uiView: Surface, context: Context) {
        guard pulse != uiView.lastPulse else { return }
        uiView.lastPulse = pulse
        let style: UIImpactFeedbackGenerator.FeedbackStyle = error ? .rigid : .light
        #if compiler(>=6.0)
        if #available(iOS 17.5, *) {
            UIImpactFeedbackGenerator(style: style, view: uiView).impactOccurred()
        } else {
            UIImpactFeedbackGenerator(style: style).impactOccurred()
        }
        #else
        UIImpactFeedbackGenerator(style: style).impactOccurred()
        #endif
    }
}
