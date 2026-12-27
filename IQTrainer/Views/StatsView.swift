import SwiftUI
import Charts

struct StatsView: View {
    @Binding var home: HomeViewModel
    @State private var game = GameType.matrix
    @State private var days = 7
    @State private var confirming = false

    private var stats: StatsViewModel {
        StatsViewModel(history: home.history, days: days, game: game)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                indexCard
                chartCard
                records
                if let warning = home.warning {
                    Text(warning).font(.footnote).foregroundStyle(.orange)
                }
                Button(role: .destructive) { confirming = true } label: {
                    Label("Сбросить статистику", systemImage: "trash").frame(minHeight: 48)
                }
                .disabled(home.history.isEmpty && !home.unreadable)
            }
            .padding(18)
            .frame(maxWidth: 520)
        }
        .background(Design.background.ignoresSafeArea())
        .navigationTitle("Статистика")
        .confirmationDialog("Удалить все результаты и рекорды?", isPresented: $confirming, titleVisibility: .visible) {
            Button("Удалить всё", role: .destructive) { home.reset() }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Сбросятся также уровни и значение N. Это действие нельзя отменить.")
        }
    }

    private var indexCard: some View {
        VStack(spacing: 12) {
            Text("IQ-индекс").font(.title2.bold())
            ProgressRing(value: Double(stats.index ?? 0) / 160,
                         text: stats.index.map(String.init) ?? "—", label: "из 160")
            Text("Среднее последних баллов по сыгранным играм, умноженное на 1,6.")
                .font(.footnote).foregroundStyle(.secondary)
            Text("Не является настоящим IQ-тестом.")
                .font(.footnote.weight(.semibold))
        }
        .multilineTextAlignment(.center)
        .padding(18).frame(maxWidth: .infinity).card()
    }

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Прогресс").font(.title2.bold())
            Picker("Игра", selection: $game) {
                ForEach(GameType.allCases) { type in
                    Text(type.title).tag(type)
                }
            }
            .pickerStyle(.menu)
            .tint(game.tint)
            Picker("Период", selection: $days) {
                Text("7 дней").tag(7)
                Text("30 дней").tag(30)
            }
            .pickerStyle(.segmented)
            if stats.series.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "chart.xyaxis.line").font(.largeTitle).foregroundStyle(game.tint)
                    Text("За этот период ещё нет игр").font(.subheadline).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 170)
            } else {
                Chart(stats.series) { point in
                    LineMark(x: .value("Дата", point.date), y: .value("Баллы", point.average))
                        .foregroundStyle(game.tint)
                    PointMark(x: .value("Дата", point.date), y: .value("Баллы", point.average))
                        .foregroundStyle(game.tint)
                }
                .chartYScale(domain: 0.0...100.0)
                .chartXScale(domain: stats.start...stats.end)
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: days == 7 ? 1 : 7)) { _ in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.day().month(.twoDigits))
                    }
                }
                .frame(height: 185)
                Text("Средний балл за каждый день с игрой")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(18).card()
    }

    private var records: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Личные рекорды").font(.title2.bold())
            ForEach(GameType.allCases) { type in
                HStack(spacing: 12) {
                    Image(systemName: type.symbol).foregroundStyle(type.tint).frame(width: 24)
                    Text(type.title).font(.subheadline)
                    Spacer(minLength: 4)
                    Text(home.best(for: type).map(String.init) ?? "—")
                        .font(.headline).monospacedDigit()
                }
            }
            if let span = home.history.compactMap({ $0.metrics.span }).max() {
                Divider()
                Text("Самый длинный ряд цифр · \(span)").font(.subheadline.weight(.semibold))
            }
        }
        .padding(18).card()
    }
}
