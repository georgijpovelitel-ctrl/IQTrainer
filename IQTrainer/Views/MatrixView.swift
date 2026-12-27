import SwiftUI

struct MatrixView: View {
    let model: MatrixViewModel
    let locked: Bool
    let answer: (Int) -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("Какой фрагмент пропущен?").font(.headline)
            LazyVGrid(columns: Design.three, spacing: 9) {
                ForEach(0..<9, id: \.self) { i in
                    Group {
                        if i < 8 {
                            MatrixGlyph(cell: model.puzzle.cells[i])
                        } else {
                            Text("?").font(.largeTitle.bold()).foregroundStyle(.indigo)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 65, maxHeight: 74)
                    .background(i == 8 ? Color.indigo.opacity(0.13) : Design.surface,
                                in: RoundedRectangle(cornerRadius: 15))
                }
            }
            Text(model.puzzle.cells[0].dots == 0 ? "Выбери один вариант" : "Точки в обеих клетках исчезают")
                .foregroundStyle(.secondary).font(.subheadline)
            LazyVGrid(columns: Design.three, spacing: 9) {
                ForEach(0..<6, id: \.self) { i in
                    OptionCard(number: i + 1, selected: model.picked == i,
                               correct: model.puzzle.answer == i, revealed: locked,
                               action: { answer(i) }) {
                        MatrixGlyph(cell: model.puzzle.choices[i]).padding(.top, 9).frame(height: 76)
                    }
                }
            }
        }
        .reveal(model.questionIndex)
    }
}

private struct MatrixGlyph: View {
    let cell: MatrixCell
    private var color: Color { Design.colors[cell.color] }
    private var description: String {
        let turns = ["вверх", "вправо", "вниз", "влево"]
        var label = "Цвет \(Design.names[cell.color]), стрелок \(cell.count), направление \(turns[cell.rotation])"
        if cell.dots > 0 {
            let places = (0..<4).filter { cell.dots & (1 << $0) != 0 }
            label += ", точки по строкам " + places.map { String($0 + 1) }.joined(separator: ", ")
        }
        return label
    }

    var body: some View {
        HStack(spacing: 3) {
            if cell.dots > 0 {
                VStack(spacing: 3) {
                    ForEach(0..<2, id: \.self) { row in
                        HStack(spacing: 3) {
                            ForEach(0..<2, id: \.self) { col in
                                let present = cell.dots & (1 << (row * 2 + col)) != 0
                                Circle()
                                    .fill(present ? Color.primary : Color.secondary.opacity(0.17))
                                    .frame(width: 10, height: 10)
                            }
                        }
                    }
                }
            }
            ForEach(0..<cell.count, id: \.self) { _ in
                Image(systemName: "arrow.up")
                    .resizable().scaledToFit().fontWeight(.bold)
                    .frame(maxWidth: cell.count == 1 ? 27 : 21, maxHeight: cell.count == 1 ? 27 : 21)
                    .aspectRatio(1, contentMode: .fit)
                    .foregroundStyle(color)
                    .rotationEffect(.degrees(Double(cell.rotation * 90)))
            }
        }
        .padding(.horizontal, 6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(description)
    }
}
