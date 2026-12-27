import SwiftUI

struct SpeedView: View {
    let model: SpeedViewModel
    let locked: Bool
    let answer: (Int) -> Void
    private let symbols = ["circle.fill", "square.fill", "triangle.fill"]
    private let names = ["круг", "квадрат", "треугольник"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    var body: some View {
        VStack(spacing: 20) {
            Text(model.puzzle.pair ? "Найди две одинаковые фигуры" : "Найди лишнюю фигуру")
                .font(.headline).multilineTextAlignment(.center)
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(model.puzzle.symbols.indices, id: \.self) { i in
                    let code = model.puzzle.symbols[i]
                    OptionCard(number: nil, selected: model.picked.contains(i),
                               correct: model.puzzle.targets.contains(i), revealed: locked,
                               action: { answer(i) }) {
                        Color.clear.aspectRatio(1, contentMode: .fit)
                            .overlay {
                                Image(systemName: symbols[code % 3])
                                    .resizable().scaledToFit()
                                    .padding(15)
                                    .foregroundStyle(Design.colors[code / 3])
                                    .accessibilityLabel(Design.names[code / 3] + " " + names[code % 3])
                            }
                    }
                }
            }
            .reveal(model.questionIndex)
            Text(model.puzzle.pair ? "Должны совпасть форма и цвет" : "Одна фигура отличается формой или цветом")
                .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
    }
}
