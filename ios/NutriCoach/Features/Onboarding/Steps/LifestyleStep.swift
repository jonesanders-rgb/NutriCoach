import SwiftUI

struct LifestyleStep: View {
    @Bindable var viewModel: OnboardingViewModel

    private let mealOptions = [
        ("3_meals", "3 Meals"),
        ("3_meals_snacks", "3 Meals + Snacks"),
        ("2_meals_snacks", "2 Meals + Snacks"),
        ("grazing", "Grazing/Small Frequent"),
        ("intermittent_fasting", "Intermittent Fasting"),
    ]

    private let equipmentOptions = [
        "Oven", "Stovetop", "Microwave", "Air Fryer",
        "Blender", "Slow Cooker", "Instant Pot", "Grill"
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Lifestyle & Practical")
                    .font(Theme.Fonts.title)
                    .padding(.top, Theme.Spacing.lg)

                // Meal structure
                Text("Preferred meal structure")
                    .font(Theme.Fonts.headline)
                ForEach(mealOptions, id: \.0) { (value, label) in
                    Button {
                        viewModel.mealStructure = value
                    } label: {
                        HStack {
                            Text(label)
                                .foregroundStyle(Theme.Colors.textPrimary)
                            Spacer()
                            if viewModel.mealStructure == value {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Theme.Colors.primary)
                            }
                        }
                        .padding(Theme.Spacing.sm)
                        .background(viewModel.mealStructure == value ? Theme.Colors.primary.opacity(0.1) : .clear)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))
                    }
                }

                // Cooking skill
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Cooking Skill")
                        .font(Theme.Fonts.headline)
                    Picker("Cooking Skill", selection: $viewModel.cookingSkill) {
                        ForEach(CookingSkill.allCases) { skill in
                            Text(skill.displayName).tag(skill)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // Cooking time
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Max cooking time per meal: \(viewModel.cookingTimeMinutes) min")
                        .font(Theme.Fonts.headline)
                    Slider(value: .init(get: { Double(viewModel.cookingTimeMinutes) }, set: { viewModel.cookingTimeMinutes = Int($0) }), in: 5...120, step: 5)
                        .tint(Theme.Colors.primary)
                }

                // Budget
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Budget Preference")
                        .font(Theme.Fonts.headline)
                    Picker("Budget", selection: $viewModel.budgetPreference) {
                        ForEach(BudgetPreference.allCases) { budget in
                            Text(budget.displayName).tag(budget)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // Equipment
                Text("Kitchen Equipment")
                    .font(Theme.Fonts.headline)
                FlowLayout(spacing: 8) {
                    ForEach(equipmentOptions, id: \.self) { equipment in
                        ChipToggle(
                            title: equipment,
                            isSelected: viewModel.kitchenEquipment.contains(equipment)
                        ) {
                            if viewModel.kitchenEquipment.contains(equipment) {
                                viewModel.kitchenEquipment.remove(equipment)
                            } else {
                                viewModel.kitchenEquipment.insert(equipment)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }
}
