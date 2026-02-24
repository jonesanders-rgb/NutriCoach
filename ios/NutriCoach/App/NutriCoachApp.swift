import SwiftUI
import SwiftData

@main
struct NutriCoachApp: App {
    let container: ModelContainer
    @State private var appState = AppState()
    @State private var dependencies: DependencyContainer

    init() {
        let schema = Schema([
            UserProfileModel.self,
            FoodEntryModel.self,
            MealModel.self,
            DailyLogModel.self,
            NutritionPlanModel.self,
            SuggestionModel.self,
            ProgressSnapshotModel.self,
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
        let state = AppState()
        _appState = State(initialValue: state)
        _dependencies = State(initialValue: DependencyContainer(appState: state))
    }

    var body: some Scene {
        WindowGroup {
            AppRouter(appState: appState, dependencies: dependencies)
                .environment(appState)
                .environment(dependencies)
        }
        .modelContainer(container)
    }
}
