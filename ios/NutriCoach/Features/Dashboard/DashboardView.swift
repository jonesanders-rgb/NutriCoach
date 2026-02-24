import SwiftUI

struct DashboardView: View {
    let dependencies: DependencyContainer
    @State private var dailyData: DailyAnalyticsDTO?
    @State private var suggestions: [SuggestionDTO] = []
    @State private var todayEntries: [FoodEntryDTO] = []
    @State private var isLoading = true
    @State private var streak = 0

    private var today: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                // Header
                HStack {
                    VStack(alignment: .leading) {
                        Text("Today")
                            .font(Theme.Fonts.largeTitle)
                        Text(Date(), style: .date)
                            .font(Theme.Fonts.body)
                            .foregroundStyle(Theme.Colors.textSecondary)
                    }
                    Spacer()
                    if streak > 0 {
                        HStack(spacing: 4) {
                            Image(systemName: "flame.fill")
                                .foregroundStyle(Theme.Colors.secondary)
                            Text("\(streak)")
                                .font(Theme.Fonts.headline)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Theme.Colors.secondary.opacity(0.15))
                        .clipShape(Capsule())
                    }
                }
                .padding(.horizontal)

                // Calorie ring
                if let data = dailyData {
                    CalorieSummaryCard(data: data)
                        .padding(.horizontal)

                    // Macro bars
                    MacroBarChart(
                        protein: data.actual.totalProteinG ?? 0,
                        carbs: data.actual.totalCarbsG ?? 0,
                        fat: data.actual.totalFatG ?? 0,
                        proteinTarget: Double(data.targets?.proteinG ?? 150),
                        carbsTarget: Double(data.targets?.carbsG ?? 250),
                        fatTarget: Double(data.targets?.fatG ?? 67)
                    )
                    .padding(.horizontal)
                    .padding(.vertical, Theme.Spacing.sm)
                }

                // AI Suggestion banner
                if let suggestion = suggestions.first {
                    SuggestionBanner(suggestion: suggestion) {
                        Task {
                            try? await dependencies.suggestionService.dismiss(id: suggestion.id)
                            suggestions.removeAll { $0.id == suggestion.id }
                        }
                    }
                    .padding(.horizontal)
                }

                // Today's meals
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Today's Food")
                        .font(Theme.Fonts.headline)
                        .padding(.horizontal)

                    if todayEntries.isEmpty {
                        ContentUnavailableView(
                            "No food logged yet",
                            systemImage: "fork.knife",
                            description: Text("Tap the + button to log your first meal")
                        )
                        .frame(height: 150)
                    } else {
                        ForEach(todayEntries) { entry in
                            FoodEntryRow(entry: entry)
                                .padding(.horizontal)
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("")
        .refreshable { await loadData() }
        .task { await loadData() }
    }

    private func loadData() async {
        isLoading = true
        defer { isLoading = false }

        async let dailyTask: DailyAnalyticsDTO? = try? await dependencies.nutritionService.getDailySummary()
        async let suggestionsTask: [SuggestionDTO] = (try? await dependencies.suggestionService.fetchSuggestions()) ?? []
        async let entriesTask: [FoodEntryDTO] = (try? await dependencies.nutritionService.getEntries(for: today)) ?? []

        let (daily, _, entries) = await (dailyTask, suggestionsTask, entriesTask)
        dailyData = daily
        suggestions = dependencies.suggestionService.suggestions
        todayEntries = entries
    }
}

struct CalorieSummaryCard: View {
    let data: DailyAnalyticsDTO

    private var caloriesConsumed: Double { data.actual.totalCalories ?? 0 }
    private var calorieTarget: Double { Double(data.targets?.calories ?? 2000) }
    private var remaining: Double { max(0, calorieTarget - caloriesConsumed) }

    var body: some View {
        HStack(spacing: Theme.Spacing.lg) {
            NutrientRing(
                current: caloriesConsumed,
                target: calorieTarget,
                color: Theme.Colors.primary,
                label: "Calories",
                unit: "kcal",
                size: 100
            )

            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Consumed")
                            .font(Theme.Fonts.caption)
                            .foregroundStyle(Theme.Colors.textSecondary)
                        Text("\(Int(caloriesConsumed))")
                            .font(Theme.Fonts.macroValue)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("Remaining")
                            .font(Theme.Fonts.caption)
                            .foregroundStyle(Theme.Colors.textSecondary)
                        Text("\(Int(remaining))")
                            .font(Theme.Fonts.macroValue)
                            .foregroundStyle(remaining > 0 ? Theme.Colors.primary : Theme.Colors.destructive)
                    }
                }

                Text("Target: \(Int(calorieTarget)) kcal")
                    .font(Theme.Fonts.caption)
                    .foregroundStyle(Theme.Colors.textSecondary)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.lg))
    }
}

struct SuggestionBanner: View {
    let suggestion: SuggestionDTO
    let onDismiss: () -> Void

    private var iconName: String {
        switch suggestion.type {
        case "encouragement": return "hand.thumbsup.fill"
        case "warning": return "exclamationmark.triangle.fill"
        case "tip": return "lightbulb.fill"
        case "insight": return "chart.bar.fill"
        default: return "sparkles"
        }
    }

    private var accentColor: Color {
        switch suggestion.type {
        case "encouragement": return Theme.Colors.success
        case "warning": return Theme.Colors.warning
        case "tip": return Theme.Colors.accent
        default: return Theme.Colors.primary
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(systemName: iconName)
                .foregroundStyle(accentColor)
                .font(.title3)

            VStack(alignment: .leading, spacing: 4) {
                Text(suggestion.title)
                    .font(Theme.Fonts.headline)
                Text(suggestion.message)
                    .font(Theme.Fonts.body)
                    .foregroundStyle(Theme.Colors.textSecondary)
                    .lineLimit(3)
            }

            Spacer()

            Button { onDismiss() } label: {
                Image(systemName: "xmark")
                    .font(.caption)
                    .foregroundStyle(Theme.Colors.textSecondary)
            }
        }
        .padding(Theme.Spacing.md)
        .background(accentColor.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
    }
}

struct FoodEntryRow: View {
    let entry: FoodEntryDTO

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.name)
                    .font(Theme.Fonts.body)
                if let brand = entry.brand {
                    Text(brand)
                        .font(Theme.Fonts.caption)
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(entry.calories ?? 0)) kcal")
                    .font(Theme.Fonts.headline)
                HStack(spacing: 8) {
                    Text("P:\(Int(entry.proteinG ?? 0))")
                        .foregroundStyle(Theme.Colors.protein)
                    Text("C:\(Int(entry.carbsG ?? 0))")
                        .foregroundStyle(Theme.Colors.carbs)
                    Text("F:\(Int(entry.fatG ?? 0))")
                        .foregroundStyle(Theme.Colors.fat)
                }
                .font(.caption2)
            }
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.Colors.secondaryBackground)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.sm))
    }
}
