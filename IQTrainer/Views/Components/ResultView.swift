import SwiftUI

struct GameResultView: View {
    let results: [GameResult]
    let warning: String?
    let done: () -> Void

    private var total: Int { results.reduce(0) { $0 + $1.score } }
    private var maximum: Int { max(1, results.count) * 100 }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                Text(results.count > 1 ? "Сессия завершена" : "Результат")
                    .font(.largeTitle.bold()).multilineTextAlignment(.center)
                ProgressRing(value: Double(total) / Double(maximum), text: String(total), label: "из \(maximum) баллов")
                ForEach(results) { result in
                    VStack(spacing: 12) {
                        HStack(spacing: 10) {
                            Image(systemName: result.game.symbol).foregroundStyle(result.game.tint)
                            Text(result.game.title).font(.headline)
                            Spacer()
                            if results.count > 1 {
                                Text("\(result.score) / 100").font(.subheadline.bold()).monospacedDigit()
                            }
                        }
                        Divider()
                        row("Точность", Design.percent(result.accuracy))
                        row("Правильно", "\(result.correct) из \(result.trials)")
                        row("Время", Design.clock(result.duration))
                        details(result)
                    }
                    .padding(18).card()
                }
                if let warning {
                    Label(warning, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.orange).font(.footnote)
                }
                ActionButton(title: "На главную", icon: "house.fill", action: done)
            }
            .padding(20).padding(.top, 12).frame(maxWidth: 480)
        }
    }

    @ViewBuilder private func details(_ result: GameResult) -> some View {
        let metrics = result.metrics
        if let n = metrics.n {
            row("Уровень", "\(n)-back")
            row("Верные совпадения", String(metrics.hits ?? 0))
            row("Пропуски", String(metrics.misses ?? 0))
            row("Ложные тревоги", String(metrics.falseAlarms ?? 0))
            if result.accuracy > 0.8 && n < 10 {
                row("Следующая игра", "\(n + 1)-back")
            }
        }
        if let span = metrics.span {
            row("Максимум цифр", String(span))
            row("Порядок", metrics.reverse == true ? "Обратный" : "Прямой")
        }
        if let time = metrics.meanSeconds {
            row("Среднее время реакции", time.formatted(.number.precision(.fractionLength(2)).locale(Locale(identifier: "ru_RU"))) + " с")
        }
    }

    private func row(_ title: String, _ detail: String) -> some View {
        HStack {
            Text(title).foregroundStyle(.secondary)
            Spacer()
            Text(detail).fontWeight(.semibold).monospacedDigit()
        }
        .font(.subheadline)
    }
}
