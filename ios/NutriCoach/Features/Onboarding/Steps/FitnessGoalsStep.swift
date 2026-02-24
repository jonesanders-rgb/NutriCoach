import SwiftUI

struct FitnessGoalsStep: View {
    @Bindable var viewModel: OnboardingViewModel

    private let trainingOptions = ["Weight Training", "Cardio", "HIIT", "Yoga", "Swimming", "Running", "Cycling", "Sports", "CrossFit", "Martial Arts"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Fitness Goals")
                    .font(Theme.Fonts.title)
                    .padding(.top, Theme.Spacing.lg)

                // Objective
                Text("What's your fitness objective?")
                    .font(Theme.Fonts.headline)

                ForEach(FitnessObjective.allCases) { objective in
                    Button {
                        viewModel.fitnessObjective = objective
                    } label: {
                        HStack {
                            Text(objective.displayName)
                                .foregroundStyle(Theme.Colors.textPrimary)
                            Spacer()
                            if viewModel.fitnessObjective == objective {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Theme.Colors.primary)
                            }
                        }
                        .padding(Theme.Spacing.sm)
                        .background(viewModel.fitnessObjective == objective ? Theme.Colors.primary.opacity(0.1) : Theme.Colors.secondaryBackground)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))
                    }
                }

                // Target weight
                if viewModel.fitnessObjective == .loseFat || viewModel.fitnessObjective == .buildMuscle {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Target Weight (optional)")
                            .font(Theme.Fonts.headline)
                        HStack {
                            TextField("kg", value: $viewModel.targetWeightKg, format: .number)
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.decimalPad)
                                .frame(width: 100)
                            Text("kg")
                                .foregroundStyle(Theme.Colors.textSecondary)
                        }
                    }
                }

                // Training types
                Text("Training Types")
                    .font(Theme.Fonts.headline)

                FlowLayout(spacing: 8) {
                    ForEach(trainingOptions, id: \.self) { training in
                        ChipToggle(
                            title: training,
                            isSelected: viewModel.trainingTypes.contains(training)
                        ) {
                            if viewModel.trainingTypes.contains(training) {
                                viewModel.trainingTypes.remove(training)
                            } else {
                                viewModel.trainingTypes.insert(training)
                            }
                        }
                    }
                }

                // Hours per week
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Training hours per week: \(String(format: "%.0f", viewModel.trainingHoursPerWeek))")
                        .font(Theme.Fonts.headline)
                    Slider(value: $viewModel.trainingHoursPerWeek, in: 0...20, step: 1)
                        .tint(Theme.Colors.primary)
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }
}
