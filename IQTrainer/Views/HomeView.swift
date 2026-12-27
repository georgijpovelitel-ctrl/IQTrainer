import SwiftUI

struct HomeView: View {
    @State private var home = HomeViewModel()
    @State private var route: SessionRoute?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Button { route = SessionRoute(game: nil, n: home.nextN) } label: { DailyCard() }
                        .buttonStyle(PressStyle())
                    HStack {
                        Text("Тренировки").font(.title2.bold())
                        Spacer()
                        NavigationLink {
                            StatsView(home: $home)
                        } label: {
                            Label("Статистика", systemImage: "chart.bar.fill")
                                .font(.subheadline.weight(.semibold))
                                .minimumScaleFactor(0.8)
                                .frame(minHeight: 44)
                        }
                    }
                    LazyVGrid(columns: Design.two, spacing: 12) {
                        ForEach(GameType.allCases) { game in
                            Button {
                                route = SessionRoute(game: game, n: home.nextN)
                            } label: {
                                GameTile(game: game, level: home.level(for: game), best: home.best(for: game))
                            }
                            .buttonStyle(PressStyle())
                        }
                    }
                    if let message = home.warning {
                        Label(message, systemImage: "exclamationmark.triangle")
                            .font(.footnote).foregroundStyle(.orange)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
                .frame(maxWidth: 530)
            }
            .background(Design.background.ignoresSafeArea())
            .navigationTitle("Тренажёр IQ")
        }
        .fullScreenCover(item: $route) { session in
            SessionView(route: session) { results in
                home.append(results)
                return home.warning
            }
        }
    }
}
