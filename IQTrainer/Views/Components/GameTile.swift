import SwiftUI

struct GameTile: View {
    let game: GameType
    let level: Int
    let best: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: game.symbol)
                    .font(.system(size: 21, weight: .semibold))
                    .foregroundStyle(game.tint)
                    .frame(width: 40, height: 40)
                    .background(game.tint.opacity(0.13), in: RoundedRectangle(cornerRadius: 13))
                Spacer(minLength: 4)
                Text("Ур. \(level)")
                    .foregroundStyle(.secondary)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Text(game.title)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .lineLimit(2, reservesSpace: true)
                .minimumScaleFactor(0.65)
                .multilineTextAlignment(.leading)
            HStack(spacing: 5) {
                Image(systemName: "trophy.fill").foregroundStyle(game.tint)
                Text(best.map { "Рекорд \($0)" } ?? "Нет игр").foregroundStyle(.secondary)
            }
            .font(.caption.weight(.medium))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .card()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

struct DailyCard: View {
    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Ежедневная сессия").font(.title3.bold()).multilineTextAlignment(.leading)
                Label("6 игр  ·  5 минут", systemImage: "clock")
                    .font(.subheadline.weight(.medium)).opacity(0.9)
            }
            Spacer(minLength: 0)
            ZStack {
                ForEach(0..<6, id: \.self) { i in
                    Circle()
                        .trim(from: 0, to: 0.125)
                        .stroke(i == 0 ? Color.yellow : Color.white.opacity(0.65), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(Double(i * 60) - 84))
                }
                Image(systemName: "play.fill").font(.title3).offset(x: 2)
            }
            .frame(width: 55, height: 55)
            .accessibilityHidden(true)
        }
        .padding(20)
        .foregroundStyle(.white)
        .background(
            LinearGradient(colors: [Design.accent, Color(red: 0.38, green: 0.32, blue: 0.90)],
                           startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 25, style: .continuous)
        )
    }
}
