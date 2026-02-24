import SwiftUI

struct MainTabView: View {
    let dependencies: DependencyContainer
    @State private var selectedTab = 0
    @State private var showFoodLogger = false

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Dashboard", systemImage: "house.fill", value: 0) {
                NavigationStack {
                    DashboardView(dependencies: dependencies)
                }
            }

            Tab("Meal Plan", systemImage: "calendar", value: 1) {
                NavigationStack {
                    MealPlanListView(mealPlanService: dependencies.mealPlanService)
                }
            }

            Tab("Log Food", systemImage: "plus.circle.fill", value: 2) {
                // Placeholder — tapping opens sheet
                Color.clear
                    .onAppear { showFoodLogger = true }
            }

            Tab("Progress", systemImage: "chart.line.uptrend.xyaxis", value: 3) {
                NavigationStack {
                    ProgressView(dependencies: dependencies)
                }
            }

            Tab("Settings", systemImage: "gearshape.fill", value: 4) {
                NavigationStack {
                    SettingsView(dependencies: dependencies)
                }
            }
        }
        .tint(Theme.Colors.primary)
        .sheet(isPresented: $showFoodLogger) {
            NavigationStack {
                FoodLoggerView(dependencies: dependencies)
            }
            .presentationDragIndicator(.visible)
        }
        .onChange(of: selectedTab) { oldVal, newVal in
            if newVal == 2 {
                showFoodLogger = true
                selectedTab = oldVal
            }
        }
    }
}
