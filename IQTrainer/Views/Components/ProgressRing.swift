import SwiftUI

struct ProgressRing: View {
    let value: Double
    let text: String
    let label: String
    @State private var visible = false

    var body: some View {
        ZStack {
            Circle().stroke(Color.indigo.opacity(0.13), lineWidth: 12)
            Circle()
                .trim(from: 0, to: visible ? CGFloat(min(1, max(0, value))) : 0)
                .stroke(AngularGradient(colors: [.indigo, .purple, .blue, .indigo], center: .center),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.8, dampingFraction: 0.9), value: visible)
            VStack(spacing: 1) {
                Text(text).font(.system(size: 40, weight: .bold, design: .rounded)).monospacedDigit()
                Text(label).font(.caption.weight(.medium)).foregroundStyle(.secondary)
            }
        }
        .frame(width: 140, height: 140)
        .padding(8)
        .onAppear { visible = true }
        .accessibilityElement(children: .combine)
    }
}
