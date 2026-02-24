import SwiftUI

struct PersonalInfoStep: View {
    @Bindable var viewModel: OnboardingViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("About You")
                    .font(Theme.Fonts.title)
                    .padding(.top, Theme.Spacing.lg)

                // Gender
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Gender")
                        .font(Theme.Fonts.headline)
                    Picker("Gender", selection: $viewModel.gender) {
                        Text("Female").tag("female")
                        Text("Male").tag("male")
                        Text("Other").tag("other")
                    }
                    .pickerStyle(.segmented)
                }

                // Age
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Age: \(viewModel.age)")
                        .font(Theme.Fonts.headline)
                    Slider(value: .init(get: { Double(viewModel.age) }, set: { viewModel.age = Int($0) }), in: 13...100, step: 1)
                        .tint(Theme.Colors.primary)
                }

                // Unit toggle
                Toggle("Use Imperial Units", isOn: $viewModel.useImperial)
                    .tint(Theme.Colors.primary)

                // Height
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    if viewModel.useImperial {
                        Text("Height: \(viewModel.heightFeet)' \(viewModel.heightInches)\"")
                            .font(Theme.Fonts.headline)
                        HStack {
                            Stepper("Feet: \(viewModel.heightFeet)", value: $viewModel.heightFeet, in: 3...8)
                            Stepper("Inches: \(viewModel.heightInches)", value: $viewModel.heightInches, in: 0...11)
                        }
                    } else {
                        Text("Height: \(Int(viewModel.heightCm)) cm")
                            .font(Theme.Fonts.headline)
                        Slider(value: $viewModel.heightCm, in: 100...250, step: 1)
                            .tint(Theme.Colors.primary)
                    }
                }

                // Weight
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    if viewModel.useImperial {
                        Text("Weight: \(Int(viewModel.weightLbs)) lbs")
                            .font(Theme.Fonts.headline)
                        Slider(value: Binding(get: { viewModel.weightLbs }, set: { viewModel.weightLbs = $0 }), in: 60...600, step: 1)
                            .tint(Theme.Colors.primary)
                    } else {
                        Text("Weight: \(String(format: "%.1f", viewModel.weightKg)) kg")
                            .font(Theme.Fonts.headline)
                        Slider(value: $viewModel.weightKg, in: 30...250, step: 0.5)
                            .tint(Theme.Colors.primary)
                    }
                }

                // Activity level
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Activity Level")
                        .font(Theme.Fonts.headline)
                    ForEach(ActivityLevel.allCases) { level in
                        Button {
                            viewModel.activityLevel = level
                        } label: {
                            HStack {
                                Text(level.displayName)
                                    .foregroundStyle(Theme.Colors.textPrimary)
                                Spacer()
                                if viewModel.activityLevel == level {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(Theme.Colors.primary)
                                }
                            }
                            .padding(Theme.Spacing.sm)
                            .background(viewModel.activityLevel == level ? Theme.Colors.primary.opacity(0.1) : .clear)
                            .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.lg)
        }
    }
}
