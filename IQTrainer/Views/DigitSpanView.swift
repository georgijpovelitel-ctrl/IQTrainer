import SwiftUI

struct DigitSpanView: View {
    let model: DigitSpanViewModel
    let answer: (Int) -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text(model.reverse ? "Повтори в обратном порядке" : "Повтори в том же порядке")
                .font(.headline).multilineTextAlignment(.center)
            if model.presenting {
                VStack(spacing: 12) {
                    Text("Запоминай").foregroundStyle(.secondary)
                    Text("\(model.digits[model.position])")
                        .font(.system(size: 104, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.purple)
                        .reveal(model.position)
                    Text("\(model.position + 1) из \(model.digits.count)").font(.headline)
                }
                .frame(maxWidth: .infinity, minHeight: 270)
                .card()
            } else {
                Text(inputLine)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1).minimumScaleFactor(0.3)
                    .padding(.horizontal, 8)
                    .frame(maxWidth: .infinity, minHeight: 68)
                    .card()
                    .accessibilityLabel("Введено " + model.input.map(String.init).joined(separator: " "))
                LazyVGrid(columns: Design.three, spacing: 9) {
                    ForEach([1, 2, 3, 4, 5, 6, 7, 8, 9, DigitSpanViewModel.erase, 0, DigitSpanViewModel.confirm],
                            id: \.self) { key in
                        keyButton(key)
                    }
                }
            }
            Text("Ошибок подряд  \(model.errors) / 2")
                .font(.subheadline).foregroundStyle(.secondary)
        }
    }

    private var inputLine: String {
        let empty = Array(repeating: "·", count: max(0, model.digits.count - model.input.count))
        return (model.input.map(String.init) + empty).joined(separator: " ")
    }

    private func keyButton(_ key: Int) -> some View {
        let confirm = key == DigitSpanViewModel.confirm
        let erase = key == DigitSpanViewModel.erase
        let disabled = confirm ? model.input.count != model.digits.count :
            (erase ? model.input.isEmpty : model.input.count == model.digits.count)
        return Button { answer(key) } label: {
            Group {
                if confirm || erase {
                    Image(systemName: confirm ? "checkmark" : "delete.left")
                } else {
                    Text("\(key)")
                }
            }
            .font(.title2.bold())
            .frame(maxWidth: .infinity, minHeight: 56)
            .foregroundStyle(confirm ? Color.white : Color.primary)
            .background(confirm ? Design.accent : Design.surface, in: RoundedRectangle(cornerRadius: 15))
            .opacity(disabled ? 0.42 : 1)
        }
        .buttonStyle(PressStyle())
        .disabled(disabled)
        .accessibilityLabel(confirm ? "Проверить" : (erase ? "Стереть" : String(key)))
    }
}
