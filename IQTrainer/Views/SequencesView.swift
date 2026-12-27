import SwiftUI

struct SequencesView: View {
    let model: SequencesViewModel
    let locked: Bool
    let answer: (Int) -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Какое число следующее?").font(.headline)
            LazyVGrid(columns: Design.three, spacing: 10) {
                ForEach(0..<(model.puzzle.visible.count + 1), id: \.self) { i in
                    let missing = i == model.puzzle.visible.count
                    Text(missing ? "?" : String(model.puzzle.visible[i]))
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .lineLimit(1).minimumScaleFactor(0.55)
                        .foregroundStyle(missing ? Color.indigo : Color.primary)
                        .frame(maxWidth: .infinity, minHeight: 70)
                        .background(missing ? Color.indigo.opacity(0.12) : Design.surface,
                                    in: RoundedRectangle(cornerRadius: 16))
                }
            }
            Text("Читай слева направо, затем по второй строке")
                .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
            LazyVGrid(columns: Design.two, spacing: 12) {
                ForEach(0..<4, id: \.self) { i in
                    OptionCard(number: nil, selected: model.picked == i,
                               correct: model.puzzle.answer == i, revealed: locked,
                               action: { answer(i) }) {
                        Text(String(model.puzzle.choices[i]))
                            .font(.title2.bold()).frame(height: 75)
                    }
                }
            }
        }
        .reveal(model.questionIndex)
    }
}
