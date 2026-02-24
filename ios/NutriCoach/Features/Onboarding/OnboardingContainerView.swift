import SwiftUI

struct OnboardingContainerView: View {
    let apiClient: APIClient
    let appState: AppState
    @State private var viewModel = OnboardingViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // Progress bar
            ProgressView(value: viewModel.progress)
                .tint(Theme.Colors.primary)
                .padding(.horizontal)
                .padding(.top, 8)

            Text("Step \(viewModel.currentStep + 1) of \(viewModel.totalSteps)")
                .font(Theme.Fonts.caption)
                .foregroundStyle(Theme.Colors.textSecondary)
                .padding(.top, 4)

            // Step content
            TabView(selection: $viewModel.currentStep) {
                GoalSelectionStep(viewModel: viewModel).tag(0)
                PersonalInfoStep(viewModel: viewModel).tag(1)
                DietaryPreferencesStep(viewModel: viewModel).tag(2)
                AllergiesStep(viewModel: viewModel).tag(3)
                MedicalConditionsStep(viewModel: viewModel).tag(4)
                FitnessGoalsStep(viewModel: viewModel).tag(5)
                LifestyleStep(viewModel: viewModel).tag(6)
                CurrentHabitsStep(viewModel: viewModel).tag(7)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.3), value: viewModel.currentStep)

            // Navigation buttons
            HStack(spacing: Theme.Spacing.md) {
                if viewModel.currentStep > 0 {
                    Button("Back") {
                        viewModel.previousStep()
                    }
                    .font(Theme.Fonts.headline)
                    .foregroundStyle(Theme.Colors.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Theme.Colors.secondaryBackground)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
                }

                Button {
                    if viewModel.currentStep == viewModel.totalSteps - 1 {
                        Task { await viewModel.submit(apiClient: apiClient, appState: appState) }
                    } else {
                        viewModel.nextStep()
                    }
                } label: {
                    if viewModel.isSubmitting {
                        ProgressView().tint(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    } else {
                        Text(viewModel.currentStep == viewModel.totalSteps - 1 ? "Generate My Plan" : "Continue")
                            .font(Theme.Fonts.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                }
                .background(Theme.Colors.primary)
                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
                .disabled(viewModel.isSubmitting)
            }
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.bottom, Theme.Spacing.md)
        }
    }
}
