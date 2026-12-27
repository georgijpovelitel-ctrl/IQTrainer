import SwiftUI

struct SessionView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @State private var model: SessionViewModel
    @State private var lastTick = ContinuousClock.now
    @State private var pulse = 0
    @State private var warning: String?
    let save: ([GameResult]) -> String?

    init(route: SessionRoute, save: @escaping ([GameResult]) -> String?) {
        _model = State(initialValue: SessionViewModel(route: route))
        self.save = save
    }

    var body: some View {
        ZStack {
            Design.background.ignoresSafeArea()
            switch model.phase {
            case .intro:
                introduction
            case .playing:
                playScreen
            case .paused:
                pauseScreen
            case .results:
                GameResultView(results: model.results, warning: warning, done: { dismiss() })
            }
        }
        .background(HapticSurface(pulse: pulse, error: model.feedback == .wrong))
        .interactiveDismissDisabled()
        .task(id: scenePhase) { @MainActor in
            guard scenePhase == .active else {
                model.pause()
                return
            }
            lastTick = .now
            while !Task.isCancelled {
                do {
                    try await Task.sleep(nanoseconds: model.phase == .playing ? 40_000_000 : 150_000_000)
                } catch { return }
                if model.phase == .playing { synchronize() }
            }
        }
    }

    private var introduction: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HStack {
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").font(.title).foregroundStyle(.secondary)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Закрыть")
                }
                Image(systemName: model.daily ? "play.circle.fill" : model.kind.symbol)
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundStyle(model.daily ? Color.indigo : model.kind.tint)
                Text(model.daily ? "Ежедневная сессия" : model.kind.title)
                    .font(.largeTitle.bold())
                if model.daily {
                    Text("По 50 секунд на игру. Решай столько заданий, сколько успеешь. Экраны сменятся автоматически. Максимум за сессию — 600 баллов.")
                        .foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(GameType.allCases) { type in
                            HStack(spacing: 12) {
                                Image(systemName: type.symbol).foregroundStyle(type.tint).frame(width: 24)
                                Text(type.title).font(.subheadline.weight(.semibold))
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18).card()
                } else {
                    Text(model.kind.instructions).font(.title3).lineSpacing(4).foregroundStyle(.secondary)
                }
                if model.kind == .nBack || model.daily {
                    Text("N-back · N = \(model.route.n). Точность выше 80 % повышает N в следующей сессии, вплоть до 10.")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
                if model.kind == .digitSpan || model.daily {
                    Toggle("Цифры в обратном порядке", isOn: $model.reverse).padding(16).card()
                }
                ActionButton(title: "Начать", icon: "play.fill") {
                    model.start()
                    lastTick = .now
                }
            }
            .padding(22)
            .frame(maxWidth: 500)
        }
    }

    private var playScreen: some View {
        VStack(spacing: 8) {
            header
            ScrollView {
                VStack(spacing: 14) {
                    if model.daily {
                        ProgressView(value: model.elapsed, total: SessionViewModel.dailySeconds)
                            .tint(model.kind.tint)
                    }
                    gameContent
                        .allowsHitTesting(!model.locked)
                        .id(model.round)
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 8)
                .frame(maxWidth: 440)
            }
            .id(model.round)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if model.locked { feedbackPanel }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            if model.daily {
                HStack {
                    Text("Игра \(model.round + 1) из 6")
                    Spacer()
                    Text("До конца  " + Design.clock(model.remainingSession))
                }
                .font(.caption.weight(.semibold)).foregroundStyle(.secondary).monospacedDigit()
            }
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(model.kind.title)
                        .font(.headline)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                    Text(model.game.caption).font(.caption).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                if let remaining = model.remaining {
                    Text(Design.clock(remaining)).font(.headline).monospacedDigit()
                        .foregroundStyle(remaining <= 10 ? Color.red : Color.primary)
                }
                Button {
                    synchronize()
                    model.pause()
                } label: {
                    Image(systemName: "pause.fill").frame(width: 44, height: 44).card(14)
                }
                .accessibilityLabel("Пауза")
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 12)
        .frame(maxWidth: 500)
    }

    @ViewBuilder private var gameContent: some View {
        switch model.game {
        case let game as MatrixViewModel:
            MatrixView(model: game, locked: model.locked, answer: answer)
        case let game as NBackViewModel:
            NBackView(model: game, answer: answer)
        case let game as DigitSpanViewModel:
            DigitSpanView(model: game, answer: answer)
        case let game as SpeedViewModel:
            SpeedView(model: game, locked: model.locked, answer: answer)
        case let game as SpatialViewModel:
            SpatialView(model: game, locked: model.locked, answer: answer)
        case let game as SequencesViewModel:
            SequencesView(model: game, locked: model.locked, answer: answer)
        default:
            EmptyView()
        }
    }

    private var feedbackPanel: some View {
        let good = model.feedback == .correct
        return HStack(spacing: 10) {
            Image(systemName: good ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(good ? Color.green : Color.red).font(.title2)
            Text(good ? "Верно!" : "Ответ · " + model.game.solution)
                .font(.subheadline.weight(.semibold))
                .lineLimit(3).minimumScaleFactor(0.7)
            Spacer()
        }
        .padding(14).card(16).padding(.horizontal, 18).padding(.bottom, 6)
        .frame(maxWidth: 440)
    }

    private var pauseScreen: some View {
        VStack(spacing: 20) {
            Image(systemName: "pause.circle.fill").font(.system(size: 62)).foregroundStyle(.indigo)
            Text("Пауза").font(.largeTitle.bold())
            Text("Время остановлено. Если выйти сейчас, незавершённая сессия не сохранится.")
                .multilineTextAlignment(.center).foregroundStyle(.secondary)
            ActionButton(title: "Продолжить", icon: "play.fill") {
                lastTick = .now
                model.resume()
            }
            Button("Выйти без сохранения", role: .destructive) { dismiss() }
                .frame(minHeight: 44)
        }
        .padding(24).frame(maxWidth: 440)
    }

    private func answer(_ value: Int) {
        guard !model.locked && model.phase == .playing else { return }
        let round = model.round
        let stimulus = (model.game as? NBackViewModel)?.index
        synchronize()
        guard model.round == round, (model.game as? NBackViewModel)?.index == stimulus else { return }
        let response = model.submitAnswer(value)
        if response != .ignored { pulse += 1 }
    }

    private func synchronize() {
        guard model.phase == .playing else { return }
        let now = ContinuousClock.now
        let parts = lastTick.duration(to: now).components
        lastTick = now
        model.advance(by: Double(parts.seconds) + Double(parts.attoseconds) / 1e18)
        if model.phase == .results { warning = save(model.results) }
    }
}
