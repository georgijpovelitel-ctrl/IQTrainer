import SwiftUI

struct NBackView: View {
    let model: NBackViewModel
    let answer: (Int) -> Void

    var body: some View {
        VStack(spacing: 17) {
            Text("Сравни с клеткой \(model.n) \(model.n < 5 ? "шага" : "шагов") назад")
                .font(.headline).multilineTextAlignment(.center)
            Text("Важна клетка, буква может быть другой")
                .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
            LazyVGrid(columns: Design.three, spacing: 9) {
                ForEach(0..<9, id: \.self) { cell in
                    let active = cell == model.current.cell
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(active ? Design.accent : Design.surface)
                        .aspectRatio(1.12, contentMode: .fit)
                        .overlay {
                            if active {
                                Text(model.current.letter)
                                    .font(.system(size: 39, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .id(model.index)
                                    .transition(.scale.combined(with: .opacity))
                            }
                        }
                }
            }
            .animation(.easeInOut(duration: 0.16), value: model.index)
            .frame(maxWidth: 345)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Клетка \(model.current.cell + 1)")
            ProgressView(value: model.fraction).tint(.teal)
            ActionButton(title: buttonTitle, icon: model.selected ? "checkmark" : "square.on.square") {
                answer(1)
            }
            .disabled(model.warmup || model.selected)
            Text("Если совпадения нет, дождись новой буквы.")
                .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
    }

    private var buttonTitle: String {
        if model.warmup { return "Запоминай позиции" }
        return model.selected ? "Ответ принят" : "Совпадение"
    }
}
