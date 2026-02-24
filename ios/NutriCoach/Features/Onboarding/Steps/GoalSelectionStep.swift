import SwiftUI

struct GoalSelectionStep: View {
    @Bindable var viewModel: OnboardingViewModel

    private let secondaryGoalOptions = [
        "Better energy", "Reduce sugar", "Stress eating",
        "Learn to cook", "Save money on food"
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text("What's your main goal?")
                    .font(Theme.Fonts.title)
                    .padding(.top, Theme.Spacing.lg)

                ForEach(GoalType.allCases) { goal in
                    Button {
                        viewModel.primaryGoal = goal
                    } label: {
                        HStack(spacing: Theme.Spacing.md) {
                            Image(systemName: goal.icon)
                                .font(.title2)
                                .foregroundStyle(viewModel.primaryGoal == goal ? .white : Theme.Colors.primary)
                                .frame(width: 44, height: 44)
                                .background(viewModel.primaryGoal == goal ? Theme.Colors.primary : Theme.Colors.primary.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))

                            Text(goal.displayName)
                                .font(Theme.Fonts.headline)
                                .foregroundStyle(Theme.Colors.textPrimary)

                            Spacer()

                            if viewModel.primaryGoal == goal {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Theme.Colors.primary)
                            }
                        }
                        .padding(Theme.Spacing.md)
                        .background(viewModel.primaryGoal == goal ? Theme.Colors.primary.opacity(0.1) : Theme.Colors.secondaryBackground)
                        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
                    }
                }

                if viewModel.primaryGoal != nil {
                    Text("Any secondary goals?")
                        .font(Theme.Fonts.headline)
                        .padding(.top, Theme.Spacing.md)

                    FlowLayout(spacing: 8) {
                        ForEach(secondaryGoalOptions, id: \.self) { goal in
                            ChipToggle(
                                title: goal,
                                isSelected: viewModel.secondaryGoals.contains(goal)
                            ) {
                                if viewModel.secondaryGoals.contains(goal) {
                                    viewModel.secondaryGoals.remove(goal)
                                } else {
                                    viewModel.secondaryGoals.insert(goal)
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

// MARK: - Reusable Components

struct ChipToggle: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Fonts.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(isSelected ? Theme.Colors.primary.opacity(0.2) : Theme.Colors.secondaryBackground)
                .foregroundStyle(isSelected ? Theme.Colors.primary : Theme.Colors.textPrimary)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(isSelected ? Theme.Colors.primary : Color.clear, lineWidth: 1))
        }
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }

        return (CGSize(width: maxWidth, height: y + rowHeight), positions)
    }
}
