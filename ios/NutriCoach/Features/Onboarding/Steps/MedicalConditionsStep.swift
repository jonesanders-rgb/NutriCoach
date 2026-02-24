import SwiftUI

struct MedicalConditionsStep: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Medical Conditions")
                    .font(Theme.Fonts.title)
                    .padding(.top, Theme.Spacing.lg)

                // Disclaimer
                if !viewModel.acceptedMedicalDisclaimer {
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(Theme.Colors.warning)
                            Text("Important Disclaimer")
                                .font(Theme.Fonts.headline)
                        }
                        Text("NutriCoach is not a medical service. Our suggestions do not replace professional medical advice, diagnosis, or treatment. Always consult your healthcare provider before making dietary changes related to medical conditions.")
                            .font(Theme.Fonts.body)
                            .foregroundStyle(Theme.Colors.textSecondary)

                        Button("I Understand") {
                            viewModel.acceptedMedicalDisclaimer = true
                        }
                        .font(Theme.Fonts.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(Theme.Colors.primary)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))
                    }
                    .padding(Theme.Spacing.md)
                    .background(Theme.Colors.warning.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
                }

                if viewModel.acceptedMedicalDisclaimer {
                    Text("Select any conditions that apply")
                        .font(Theme.Fonts.body)
                        .foregroundStyle(Theme.Colors.textSecondary)

                    FlowLayout(spacing: 8) {
                        ForEach(MedicalCondition.allCases) { condition in
                            ChipToggle(
                                title: condition.displayName,
                                isSelected: viewModel.medicalConditions.contains(condition)
                            ) {
                                if viewModel.medicalConditions.contains(condition) {
                                    viewModel.medicalConditions.remove(condition)
                                } else {
                                    viewModel.medicalConditions.insert(condition)
                                    if condition == .eatingDisorderHistory {
                                        viewModel.hasEatingDisorderHistory = true
                                    }
                                }
                            }
                        }
                    }

                    TextField("Medications & supplements (optional)", text: $viewModel.medications, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(3...6)

                    TextField("Healthcare provider guidelines (optional)", text: $viewModel.providerGuidelines, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(3...6)

                    if viewModel.hasEatingDisorderHistory {
                        HStack {
                            Image(systemName: "heart.fill")
                                .foregroundStyle(Theme.Colors.primary)
                            Text("We'll focus on nourishment and variety instead of calories and restriction.")
                                .font(Theme.Fonts.caption)
                                .foregroundStyle(Theme.Colors.textSecondary)
                        }
                        .padding(Theme.Spacing.md)
                        .background(Theme.Colors.primary.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }
}
