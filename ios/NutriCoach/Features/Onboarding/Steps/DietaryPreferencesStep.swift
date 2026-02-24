import SwiftUI

struct DietaryPreferencesStep: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Dietary Preferences")
                    .font(Theme.Fonts.title)
                    .padding(.top, Theme.Spacing.lg)

                Text("Select all that apply")
                    .font(Theme.Fonts.body)
                    .foregroundStyle(Theme.Colors.textSecondary)

                FlowLayout(spacing: 8) {
                    ForEach(DietaryPreference.allCases) { pref in
                        ChipToggle(
                            title: pref.displayName,
                            isSelected: viewModel.dietaryPreferences.contains(pref)
                        ) {
                            if viewModel.dietaryPreferences.contains(pref) {
                                viewModel.dietaryPreferences.remove(pref)
                            } else {
                                viewModel.dietaryPreferences.insert(pref)
                            }
                        }
                    }
                }

                Divider()

                Text("Foods you dislike")
                    .font(Theme.Fonts.headline)

                HStack {
                    TextField("e.g., mushrooms, olives...", text: $viewModel.dislikedFoodText)
                        .textFieldStyle(.roundedBorder)
                    Button("Add") {
                        let food = viewModel.dislikedFoodText.trimmingCharacters(in: .whitespaces)
                        if !food.isEmpty {
                            viewModel.dislikedFoods.append(food)
                            viewModel.dislikedFoodText = ""
                        }
                    }
                    .buttonStyle(.bordered)
                    .tint(Theme.Colors.primary)
                }

                FlowLayout(spacing: 8) {
                    ForEach(viewModel.dislikedFoods, id: \.self) { food in
                        HStack(spacing: 4) {
                            Text(food)
                                .font(Theme.Fonts.caption)
                            Button {
                                viewModel.dislikedFoods.removeAll { $0 == food }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.caption)
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.secondary.opacity(0.2))
                        .clipShape(Capsule())
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }
}
