import SwiftUI
import Charts

struct ProgressView: View {
    let dependencies: DependencyContainer
    @State private var trends: TrendsDTO?
    @State private var adherence: AdherenceDTO?
    @State private var weeklyData: [DailyLogDTO] = []
    @State private var isLoading = true
    @State private var selectedChart = 0

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.lg) {
                // Adherence card
                if let adherence {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Weekly Adherence")
                                .font(Theme.Fonts.headline)
                            Text("\(adherence.daysLogged)/\(adherence.totalDays) days logged")
                                .font(Theme.Fonts.caption)
                                .foregroundStyle(Theme.Colors.textSecondary)
                        }
                        Spacer()
                        ZStack {
                            Circle()
                                .stroke(Theme.Colors.primary.opacity(0.2), lineWidth: 8)
                            Circle()
                                .trim(from: 0, to: Double(adherence.adherenceScore) / 100)
                                .stroke(Theme.Colors.primary, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            Text("\(adherence.adherenceScore)%")
                                .font(Theme.Fonts.macroValue)
                        }
                        .frame(width: 70, height: 70)
                    }
                    .padding(Theme.Spacing.md)
                    .background(Theme.Colors.secondaryBackground)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.lg))
                    .padding(.horizontal)
                }

                // Chart selector
                Picker("Chart", selection: $selectedChart) {
                    Text("Calories").tag(0)
                    Text("Macros").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // Charts
                if let trends, !trends.days.isEmpty {
                    if selectedChart == 0 {
                        CalorieChart(days: trends.days, target: trends.averages.calories)
                            .frame(height: 250)
                            .padding(.horizontal)
                    } else {
                        MacroChart(days: trends.days)
                            .frame(height: 250)
                            .padding(.horizontal)
                    }

                    // Averages
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("30-Day Averages")
                            .font(Theme.Fonts.headline)
                        HStack(spacing: Theme.Spacing.lg) {
                            StatBlock(label: "Calories", value: "\(trends.averages.calories)", color: Theme.Colors.primary)
                            StatBlock(label: "Protein", value: "\(trends.averages.proteinG)g", color: Theme.Colors.protein)
                            StatBlock(label: "Carbs", value: "\(trends.averages.carbsG)g", color: Theme.Colors.carbs)
                            StatBlock(label: "Fat", value: "\(trends.averages.fatG)g", color: Theme.Colors.fat)
                        }
                    }
                    .padding(.horizontal)
                } else if !isLoading {
                    ContentUnavailableView(
                        "No Data Yet",
                        systemImage: "chart.line.uptrend.xyaxis",
                        description: Text("Start logging food to see your progress")
                    )
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Progress")
        .task { await loadData() }
        .refreshable { await loadData() }
    }

    private func loadData() async {
        isLoading = true
        defer { isLoading = false }
        async let t = try? await dependencies.nutritionService.getTrends()
        async let a = try? await dependencies.nutritionService.getAdherence()
        trends = await t
        adherence = await a
    }
}

struct CalorieChart: View {
    let days: [DailyLogDTO]
    let target: Int

    var body: some View {
        Chart {
            ForEach(days) { day in
                BarMark(
                    x: .value("Date", day.date.suffix(5)),
                    y: .value("Calories", day.totalCalories ?? 0)
                )
                .foregroundStyle(Theme.Colors.primary.gradient)
            }

            RuleMark(y: .value("Target", target))
                .foregroundStyle(Theme.Colors.destructive.opacity(0.5))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 3]))
                .annotation(position: .top, alignment: .trailing) {
                    Text("Target")
                        .font(.caption2)
                        .foregroundStyle(Theme.Colors.destructive)
                }
        }
        .chartYAxisLabel("kcal")
    }
}

struct MacroChart: View {
    let days: [DailyLogDTO]

    var body: some View {
        Chart {
            ForEach(days) { day in
                LineMark(
                    x: .value("Date", day.date.suffix(5)),
                    y: .value("Protein", day.totalProteinG ?? 0),
                    series: .value("Macro", "Protein")
                )
                .foregroundStyle(Theme.Colors.protein)

                LineMark(
                    x: .value("Date", day.date.suffix(5)),
                    y: .value("Carbs", day.totalCarbsG ?? 0),
                    series: .value("Macro", "Carbs")
                )
                .foregroundStyle(Theme.Colors.carbs)

                LineMark(
                    x: .value("Date", day.date.suffix(5)),
                    y: .value("Fat", day.totalFatG ?? 0),
                    series: .value("Macro", "Fat")
                )
                .foregroundStyle(Theme.Colors.fat)
            }
        }
        .chartYAxisLabel("grams")
        .chartForegroundStyleScale([
            "Protein": Theme.Colors.protein,
            "Carbs": Theme.Colors.carbs,
            "Fat": Theme.Colors.fat,
        ])
    }
}

struct StatBlock: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(Theme.Fonts.macroValue)
                .foregroundStyle(color)
            Text(label)
                .font(Theme.Fonts.caption)
                .foregroundStyle(Theme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}
