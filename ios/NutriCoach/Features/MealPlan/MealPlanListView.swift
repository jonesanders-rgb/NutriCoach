import SwiftUI

struct MealPlanListView: View {
    let mealPlanService: MealPlanService
    @State private var plans: [MealPlanDTO] = []
    @State private var isLoading = true
    @State private var isGenerating = false
    @State private var generatingPlanId: String?
    @State private var activePlan: MealPlanDTO?
    @State private var showPlanDetail = false

    var body: some View {
        Group {
            if isLoading {
                ProgressView("Loading plans...")
            } else if let plan = activePlan {
                MealPlanDetailView(plan: plan, mealPlanService: mealPlanService)
            } else if isGenerating {
                MealPlanGeneratingView(planId: generatingPlanId, mealPlanService: mealPlanService) { plan in
                    activePlan = plan
                    isGenerating = false
                }
            } else {
                VStack(spacing: Theme.Spacing.lg) {
                    Spacer()
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 64))
                        .foregroundStyle(Theme.Colors.primary.opacity(0.5))
                    Text("No Active Meal Plan")
                        .font(Theme.Fonts.title)
                    Text("Generate a personalized 7-day meal plan powered by AI")
                        .font(Theme.Fonts.body)
                        .foregroundStyle(Theme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Theme.Spacing.xl)

                    Button {
                        Task { await generatePlan() }
                    } label: {
                        Label("Generate My Plan", systemImage: "sparkles")
                            .font(Theme.Fonts.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .background(Theme.Colors.primary)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
                    .padding(.horizontal, Theme.Spacing.xl)

                    if !plans.isEmpty {
                        Divider().padding(.horizontal)
                        Text("Previous Plans")
                            .font(Theme.Fonts.headline)
                        ForEach(plans) { plan in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(plan.name ?? "Meal Plan")
                                        .font(Theme.Fonts.body)
                                    Text(plan.status)
                                        .font(Theme.Fonts.caption)
                                        .foregroundStyle(Theme.Colors.textSecondary)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(Theme.Colors.textSecondary)
                            }
                            .padding(.horizontal, Theme.Spacing.xl)
                        }
                    }
                    Spacer()
                }
            }
        }
        .navigationTitle("Meal Plan")
        .task { await loadPlans() }
    }

    private func loadPlans() async {
        isLoading = true
        defer { isLoading = false }
        plans = (try? await mealPlanService.listPlans()) ?? []
        activePlan = plans.first { $0.status == "active" }
    }

    private func generatePlan() async {
        do {
            let response = try await mealPlanService.generatePlan()
            generatingPlanId = response.planId
            isGenerating = true
        } catch {
            // Handle error
        }
    }
}

struct MealPlanGeneratingView: View {
    let planId: String?
    let mealPlanService: MealPlanService
    let onComplete: (MealPlanDTO) -> Void

    @State private var progress: Double = 0
    @State private var statusMessage = "Analyzing your profile..."

    private let messages = [
        "Analyzing your profile...",
        "Calculating optimal macros...",
        "Finding recipes you'll love...",
        "Balancing nutrition across the week...",
        "Checking for allergens...",
        "Preparing your grocery list...",
        "Adding final touches...",
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Spacer()
            Image(systemName: "sparkles")
                .font(.system(size: 48))
                .foregroundStyle(Theme.Colors.primary)
                .symbolEffect(.pulse)

            Text("Generating Your Plan")
                .font(Theme.Fonts.title)

            ProgressView(value: progress)
                .tint(Theme.Colors.primary)
                .padding(.horizontal, Theme.Spacing.xl)

            Text(statusMessage)
                .font(Theme.Fonts.body)
                .foregroundStyle(Theme.Colors.textSecondary)
                .transition(.push(from: .bottom))

            Spacer()
        }
        .task { await animateProgress() }
    }

    private func animateProgress() async {
        for (index, message) in messages.enumerated() {
            statusMessage = message
            withAnimation(.easeInOut(duration: 0.5)) {
                progress = Double(index + 1) / Double(messages.count)
            }
            try? await Task.sleep(for: .seconds(2))
        }

        // Poll for completion
        guard let planId else { return }
        for _ in 0..<30 {
            if let plan = try? await mealPlanService.getPlan(id: planId), plan.status == "active" {
                onComplete(plan)
                return
            }
            try? await Task.sleep(for: .seconds(2))
        }
    }
}

struct MealPlanDetailView: View {
    let plan: MealPlanDTO
    let mealPlanService: MealPlanService

    @State private var selectedDay = 1

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                // Day selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: Theme.Spacing.sm) {
                        ForEach(1...7, id: \.self) { day in
                            Button {
                                selectedDay = day
                            } label: {
                                VStack(spacing: 4) {
                                    Text("Day")
                                        .font(.caption2)
                                    Text("\(day)")
                                        .font(Theme.Fonts.headline)
                                }
                                .frame(width: 50, height: 50)
                                .background(selectedDay == day ? Theme.Colors.primary : Theme.Colors.secondaryBackground)
                                .foregroundStyle(selectedDay == day ? .white : Theme.Colors.textPrimary)
                                .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                // Targets
                if let cal = plan.dailyCalorieTarget {
                    HStack(spacing: Theme.Spacing.lg) {
                        NutrientRing(current: Double(cal), target: Double(cal), color: Theme.Colors.primary, label: "Calories", unit: "kcal", size: 60)
                        NutrientRing(current: Double(plan.dailyProteinG ?? 0), target: Double(plan.dailyProteinG ?? 150), color: Theme.Colors.protein, label: "Protein", unit: "g", size: 60)
                        NutrientRing(current: Double(plan.dailyCarbsG ?? 0), target: Double(plan.dailyCarbsG ?? 250), color: Theme.Colors.carbs, label: "Carbs", unit: "g", size: 60)
                        NutrientRing(current: Double(plan.dailyFatG ?? 0), target: Double(plan.dailyFatG ?? 67), color: Theme.Colors.fat, label: "Fat", unit: "g", size: 60)
                    }
                    .padding(.horizontal)
                }

                // Meals for selected day
                let dayMeals = (plan.meals ?? []).filter { $0.dayNumber == selectedDay }
                ForEach(dayMeals) { meal in
                    PlannedMealCard(meal: meal)
                        .padding(.horizontal)
                }

                if dayMeals.isEmpty {
                    ContentUnavailableView(
                        "No meals for this day",
                        systemImage: "fork.knife",
                        description: Text("Your plan is still being prepared")
                    )
                }

                // Grocery list
                if let groceries = plan.groceryList, !groceries.isEmpty {
                    DisclosureGroup("Grocery List") {
                        ForEach(groceries, id: \.item) { item in
                            HStack {
                                Text(item.item)
                                Spacer()
                                Text(item.quantity)
                                    .foregroundStyle(Theme.Colors.textSecondary)
                            }
                            .font(Theme.Fonts.body)
                        }
                    }
                    .padding(.horizontal)
                }

                // Insights
                if let insights = plan.insights, !insights.isEmpty {
                    DisclosureGroup("Personalized Insights") {
                        ForEach(insights, id: \.self) { insight in
                            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                                Image(systemName: "lightbulb.fill")
                                    .foregroundStyle(Theme.Colors.secondary)
                                    .font(.caption)
                                Text(insight)
                                    .font(Theme.Fonts.body)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
    }
}

struct PlannedMealCard: View {
    let meal: PlannedMealDTO

    var mealIcon: String {
        switch meal.mealType {
        case "breakfast": return "sunrise.fill"
        case "lunch": return "sun.max.fill"
        case "dinner": return "moon.fill"
        default: return "carrot.fill"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Image(systemName: mealIcon)
                    .foregroundStyle(Theme.Colors.secondary)
                Text(meal.mealType.capitalized)
                    .font(Theme.Fonts.caption)
                    .foregroundStyle(Theme.Colors.textSecondary)
                Spacer()
                if let time = meal.prepTimeMinutes {
                    Label("\(time) min", systemImage: "clock")
                        .font(Theme.Fonts.caption)
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
            }

            Text(meal.name)
                .font(Theme.Fonts.headline)

            if let desc = meal.description {
                Text(desc)
                    .font(Theme.Fonts.body)
                    .foregroundStyle(Theme.Colors.textSecondary)
                    .lineLimit(2)
            }

            HStack(spacing: 16) {
                Text("\(Int(meal.calories ?? 0)) kcal").bold()
                Text("P:\(Int(meal.proteinG ?? 0))g").foregroundStyle(Theme.Colors.protein)
                Text("C:\(Int(meal.carbsG ?? 0))g").foregroundStyle(Theme.Colors.carbs)
                Text("F:\(Int(meal.fatG ?? 0))g").foregroundStyle(Theme.Colors.fat)
            }
            .font(.caption)
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
    }
}
