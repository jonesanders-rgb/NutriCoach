import SwiftUI

struct CurrentHabitsStep: View {
    @Bindable var viewModel: OnboardingViewModel

    private let snackOptions = [
        ("rarely", "Rarely"),
        ("moderate", "1-2 times/day"),
        ("frequent", "3+ times/day"),
        ("stress", "Stress/Emotional"),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Current Habits")
                    .font(Theme.Fonts.title)
                    .padding(.top, Theme.Spacing.lg)

                Text("Tell us about your typical day")
                    .font(Theme.Fonts.body)
                    .foregroundStyle(Theme.Colors.textSecondary)

                // Typical meals
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Typical Breakfast")
                        .font(Theme.Fonts.headline)
                    TextField("e.g., toast with eggs, coffee...", text: $viewModel.typicalBreakfast, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(2...4)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Typical Lunch")
                        .font(Theme.Fonts.headline)
                    TextField("e.g., sandwich, salad...", text: $viewModel.typicalLunch, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(2...4)
                }

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Typical Dinner")
                        .font(Theme.Fonts.headline)
                    TextField("e.g., chicken and rice, pasta...", text: $viewModel.typicalDinner, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(2...4)
                }

                // Water intake
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Daily water intake: \(String(format: "%.1f", Double(viewModel.waterIntakeMl) / 1000))L")
                        .font(Theme.Fonts.headline)
                    Slider(value: .init(get: { Double(viewModel.waterIntakeMl) }, set: { viewModel.waterIntakeMl = Int($0) }), in: 500...5000, step: 250)
                        .tint(Theme.Colors.accent)
                }

                // Snacking
                Text("Snacking Pattern")
                    .font(Theme.Fonts.headline)
                ForEach(snackOptions, id: \.0) { (value, label) in
                    Button {
                        viewModel.snackingPattern = value
                    } label: {
                        HStack {
                            Text(label).foregroundStyle(Theme.Colors.textPrimary)
                            Spacer()
                            if viewModel.snackingPattern == value {
                                Image(systemName: "checkmark").foregroundStyle(Theme.Colors.primary)
                            }
                        }
                        .padding(Theme.Spacing.sm)
                        .background(viewModel.snackingPattern == value ? Theme.Colors.primary.opacity(0.1) : .clear)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))
                    }
                }

                // Plan style
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("How should we present your plan?")
                        .font(Theme.Fonts.headline)
                    Picker("Style", selection: $viewModel.planStyle) {
                        ForEach(PlanStyle.allCases) { style in
                            Text(style.displayName).tag(style)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }
}
