import Foundation

enum GameType: String, CaseIterable, Identifiable, Codable {
    case matrix, nBack, digitSpan, speed, spatial, sequences

    var id: String { rawValue }

    var title: String {
        switch self {
        case .matrix: return "Матрицы Равена"
        case .nBack: return "N-back"
        case .digitSpan: return "Память на цифры"
        case .speed: return "Скорость обработки"
        case .spatial: return "Пространственное мышление"
        case .sequences: return "Числовые ряды"
        }
    }

    var symbol: String {
        switch self {
        case .matrix: return "square.grid.3x3.fill"
        case .nBack: return "square.stack.3d.up.fill"
        case .digitSpan: return "number"
        case .speed: return "bolt.fill"
        case .spatial: return "rotate.right.fill"
        case .sequences: return "chart.line.uptrend.xyaxis"
        }
    }

    var instructions: String {
        switch self {
        case .matrix:
            return "Какой фрагмент завершает матрицу? Следи за цветом, поворотом и количеством. В задачах с точками оставляй те, что есть только в одной из двух клеток. 10 вопросов, до 60 секунд на каждый."
        case .nBack:
            return "Запоминай позиции букв. Нажимай «Совпадение», только когда клетка та же, что N шагов назад. Сами буквы не важны. После разминки будет 20 проверок по 2 секунды."
        case .digitSpan:
            return "Запомни цифры и набери их по порядку. После верного ответа ряд станет длиннее. Две ошибки подряд завершают игру."
        case .speed:
            return "По очереди находи одинаковую пару или лишнюю фигуру. Учитывай и форму, и цвет. Ответь на 15 заданий как можно быстрее."
        case .spatial:
            return "Мысленно поверни линию на 90°, 180° или 270°. Выбери точную копию без отражения. Точка отмечает начало. 10 заданий за 60 секунд."
        case .sequences:
            return "Выбери следующее число. Ищи общий шаг, множитель, сумму соседей, квадраты или чередование двух правил. 10 вопросов без ограничения времени."
        }
    }
}
