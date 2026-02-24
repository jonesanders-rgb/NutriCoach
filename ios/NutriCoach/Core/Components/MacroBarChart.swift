import SwiftUI

struct MacroBarChart: View {
    let protein: Double
    let carbs: Double
    let fat: Double
    let proteinTarget: Double
    let carbsTarget: Double
    let fatTarget: Double

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            MacroBar(label: "Protein", current: protein, target: proteinTarget, color: Theme.Colors.protein)
            MacroBar(label: "Carbs", current: carbs, target: carbsTarget, color: Theme.Colors.carbs)
            MacroBar(label: "Fat", current: fat, target: fatTarget, color: Theme.Colors.fat)
        }
    }
}

struct MacroBar: View {
    let label: String
    let current: Double
    let target: Double
    let color: Color

    private var progress: Double {
        guard target > 0 else { return 0 }
        return min(current / target, 1.0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(label)
                    .font(Theme.Fonts.caption)
                    .foregroundStyle(Theme.Colors.textSecondary)
                Spacer()
                Text("\(Int(current))/\(Int(target))g")
                    .font(Theme.Fonts.caption)
                    .foregroundStyle(Theme.Colors.textPrimary)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.2))
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * progress, height: 8)
                        .animation(.easeInOut(duration: 0.5), value: progress)
                }
            }
            .frame(height: 8)
        }
    }
}
