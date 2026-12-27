import SwiftUI

struct SpatialView: View {
    let model: SpatialViewModel
    let locked: Bool
    let answer: (Int) -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("Где та же линия после поворота?").font(.headline).multilineTextAlignment(.center)
            LineDrawing(figure: model.puzzle.source)
                .frame(height: 150)
                .frame(maxWidth: .infinity)
                .card()
            LazyVGrid(columns: Design.two, spacing: 12) {
                ForEach(0..<4, id: \.self) { i in
                    OptionCard(number: i + 1, selected: model.picked == i,
                               correct: model.puzzle.answer == i, revealed: locked,
                               action: { answer(i) }) {
                        LineDrawing(figure: model.puzzle.choices[i])
                            .frame(height: 110)
                            .padding(6)
                    }
                }
            }
            Text("Начни с точки и проследи за поворотами.")
                .font(.footnote).foregroundStyle(.secondary)
        }
        .reveal(model.questionIndex)
    }
}

private struct LineDrawing: View {
    let figure: Polyline

    var body: some View {
        Canvas { context, size in
            var point = CGPoint.zero
            var points = [point]
            let dx: [CGFloat] = [1, 0, -1, 0]
            let dy: [CGFloat] = [0, 1, 0, -1]
            for direction in figure.segments {
                point.x += dx[direction]
                point.y += dy[direction]
                points.append(point)
            }
            let xs = points.map(\.x), ys = points.map(\.y)
            let left = xs.min() ?? 0, top = ys.min() ?? 0
            let width = (xs.max() ?? 1) - left
            let height = (ys.max() ?? 1) - top
            let unit = min(size.width / (width + 1.25), size.height / (height + 1.25))
            let centerX = size.width / 2, centerY = size.height / 2
            let pathPoints = points.map { p in
                CGPoint(x: centerX + (p.x - left - width / 2) * unit,
                        y: centerY + (p.y - top - height / 2) * unit)
            }
            var line = Path()
            line.addLines(pathPoints)
            let thickness = max(3.5, unit * 0.14)
            let style = StrokeStyle(lineWidth: thickness, lineCap: .round, lineJoin: .round)
            context.stroke(line, with: .color(.primary), style: style)
            let start = pathPoints[0]
            let radius = thickness * 1.25
            let dot = CGRect(x: start.x - radius, y: start.y - radius, width: radius * 2, height: radius * 2)
            context.fill(Path(ellipseIn: dot), with: .color(.blue))
            let end = pathPoints[pathPoints.count - 1]
            let last = figure.segments.last ?? 0
            var head = Path()
            for sign: CGFloat in [-1, 1] {
                head.move(to: end)
                head.addLine(to: CGPoint(x: end.x - (dx[last] + sign * dy[last]) * unit * 0.22,
                                         y: end.y - (dy[last] - sign * dx[last]) * unit * 0.22))
            }
            context.stroke(head, with: .color(.primary), style: style)
        }
        .accessibilityLabel(figure.segments.map { ["вправо", "вниз", "влево", "вверх"][$0] }.joined(separator: ", "))
    }
}
