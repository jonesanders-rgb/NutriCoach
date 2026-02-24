import SwiftUI

struct AllergiesStep: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("Allergies & Intolerances")
                    .font(Theme.Fonts.title)
                    .padding(.top, Theme.Spacing.lg)

                Toggle("I have food allergies or intolerances", isOn: $viewModel.hasAllergies)
                    .tint(Theme.Colors.primary)

                if viewModel.hasAllergies {
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        Text("Severe Allergies")
                            .font(Theme.Fonts.headline)
                        Text("These foods will NEVER appear in your plans")
                            .font(Theme.Fonts.caption)
                            .foregroundStyle(Theme.Colors.destructive)

                        FlowLayout(spacing: 8) {
                            ForEach(CommonAllergen.allCases) { allergen in
                                ChipToggle(
                                    title: allergen.displayName,
                                    isSelected: viewModel.allergies.contains(allergen)
                                ) {
                                    if viewModel.allergies.contains(allergen) {
                                        viewModel.allergies.remove(allergen)
                                    } else {
                                        viewModel.allergies.insert(allergen)
                                    }
                                }
                            }
                        }

                        Divider()

                        Text("Other Intolerances")
                            .font(Theme.Fonts.headline)
                        Text("We'll minimize these in your plans")
                            .font(Theme.Fonts.caption)
                            .foregroundStyle(Theme.Colors.textSecondary)

                        let intoleranOptions = ["Lactose", "Fructose", "Histamine", "Caffeine", "Sulfites", "MSG"]
                        FlowLayout(spacing: 8) {
                            ForEach(intoleranOptions, id: \.self) { item in
                                ChipToggle(
                                    title: item,
                                    isSelected: viewModel.intolerances.contains(item.lowercased())
                                ) {
                                    let key = item.lowercased()
                                    if viewModel.intolerances.contains(key) {
                                        viewModel.intolerances.remove(key)
                                    } else {
                                        viewModel.intolerances.insert(key)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }
}
