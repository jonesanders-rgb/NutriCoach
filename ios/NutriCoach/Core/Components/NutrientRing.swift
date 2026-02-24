import SwiftUI

struct NutrientRing: View {
    let current: Double
    let target: Double
    let color: Color
    let label: String
    let unit: String
    var size: CGFloat = 80

    private var progress: Double {
        guard target > 0 else { return 0 }
        return min(current / target, 1.0)
    }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 6)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(color, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 0.5), value: progress)
                VStack(spacing: 0) {
                    Text("\(Int(current))")
                        .font(Theme.Fonts.macroValue)
                        .foregroundStyle(Theme.Colors.textPrimary)
                    Text(unit)
                        .font(.caption2)
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
            }
            .frame(width: size, height: size)

            Text(label)
                .font(Theme.Fonts.caption)
                .foregroundStyle(Theme.Colors.textSecondary)
        }
    }
}
