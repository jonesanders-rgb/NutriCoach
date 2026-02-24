import Foundation

// MARK: - Auth
struct LoginRequest: Encodable {
    let email: String
    let password: String
}

struct RegisterRequest: Encodable {
    let email: String
    let password: String
    let displayName: String?
}

struct AuthResponse: Decodable {
    let user: UserDTO
    let accessToken: String
    let refreshToken: String
    let onboardingCompleted: Bool?
}

struct UserDTO: Decodable {
    let id: String
    let email: String
}

struct RefreshRequest: Encodable {
    let refreshToken: String
}

struct RefreshResponse: Decodable {
    let accessToken: String
    let refreshToken: String
}

// MARK: - Profile
struct ProfileDTO: Codable {
    let id: String?
    let userId: String?
    let displayName: String?
    let gender: String?
    let age: Int?
    let heightCm: Double?
    let weightKg: Double?
    let activityLevel: String?
    let primaryGoal: String?
    let calorieTarget: Int?
    let proteinTargetG: Int?
    let carbTargetG: Int?
    let fatTargetG: Int?
    let onboardingCompleted: Bool?
}

struct OnboardingRequest: Encodable {
    let primaryGoal: String
    let secondaryGoals: [String]
    let gender: String
    let age: Int
    let heightCm: Double
    let weightKg: Double
    let activityLevel: String
    let dietaryPreferences: [String]
    let dislikedFoods: [String]
    let allergies: [AllergyDTO]
    let medicalConditions: [String]
    let medications: String?
    let providerGuidelines: String?
    let hasEatingDisorderHistory: Bool
    let fitnessObjective: String?
    let targetWeightKg: Double?
    let trainingTypes: [String]
    let trainingHoursPerWeek: Double?
    let mealStructure: String?
    let cookingSkill: String?
    let cookingTimeMinutes: Int?
    let budgetPreference: String?
    let kitchenEquipment: [String]
    let waterIntakeMl: Int?
    let snackingPattern: String?
    let planStyle: String?
    let typicalBreakfast: String?
    let typicalLunch: String?
    let typicalDinner: String?
}

struct AllergyDTO: Codable {
    let name: String
    let severity: String
}

// MARK: - Food Log
struct FoodParseRequest: Encodable {
    let text: String
    let mealType: String?
}

struct FoodParseResponse: Decodable {
    let items: [ParsedFoodItem]
}

struct ParsedFoodItem: Decodable, Identifiable {
    var id: String { name + String(calories ?? 0) }
    let name: String
    let quantity: Double?
    let servingSize: Double?
    let servingUnit: String?
    let calories: Double?
    let proteinG: Double?
    let carbsG: Double?
    let fatG: Double?
    let fiberG: Double?
    let source: String?
    let needsConfirmation: Bool?
}

struct FoodEntryRequest: Encodable {
    let name: String
    let brand: String?
    let servingSize: Double?
    let servingUnit: String?
    let quantity: Double
    let calories: Double?
    let proteinG: Double?
    let carbsG: Double?
    let fatG: Double?
    let fiberG: Double?
    let sugarG: Double?
    let sodiumMg: Double?
    let source: String
    let barcode: String?
    let mealType: String?
    let loggedAt: String?
}

struct FoodEntryDTO: Decodable, Identifiable {
    let id: String
    let name: String
    let brand: String?
    let servingSize: Double?
    let servingUnit: String?
    let quantity: Double?
    let calories: Double?
    let proteinG: Double?
    let carbsG: Double?
    let fatG: Double?
    let fiberG: Double?
    let source: String
    let loggedAt: String?
}

struct BarcodeProductDTO: Decodable {
    let barcode: String?
    let name: String
    let brand: String?
    let servingSize: Double?
    let servingUnit: String?
    let calories: Double?
    let proteinG: Double?
    let carbsG: Double?
    let fatG: Double?
    let fiberG: Double?
}

// MARK: - Meal Plans
struct MealPlanGenerateResponse: Decodable {
    let planId: String
    let status: String
    let message: String?
}

struct MealPlanDTO: Decodable, Identifiable {
    let id: String
    let name: String?
    let status: String
    let startDate: String?
    let endDate: String?
    let dailyCalorieTarget: Int?
    let dailyProteinG: Int?
    let dailyCarbsG: Int?
    let dailyFatG: Int?
    let groceryList: [GroceryItemDTO]?
    let insights: [String]?
    let meals: [PlannedMealDTO]?
}

struct PlannedMealDTO: Decodable, Identifiable {
    let id: String
    let dayNumber: Int
    let mealType: String
    let name: String
    let description: String?
    let calories: Double?
    let proteinG: Double?
    let carbsG: Double?
    let fatG: Double?
    let prepTimeMinutes: Int?
}

struct GroceryItemDTO: Decodable {
    let item: String
    let quantity: String
    let category: String
}

// MARK: - Suggestions
struct SuggestionDTO: Decodable, Identifiable {
    let id: String
    let type: String
    let priority: String
    let title: String
    let message: String
    let read: Bool?
    let dismissed: Bool?
    let createdAt: String?
}

// MARK: - Analytics
struct DailyAnalyticsDTO: Decodable {
    let date: String
    let actual: DailyTotals
    let targets: MacroTargets?
}

struct DailyTotals: Decodable {
    let totalCalories: Double?
    let totalProteinG: Double?
    let totalCarbsG: Double?
    let totalFatG: Double?
}

struct MacroTargets: Decodable {
    let calories: Int?
    let proteinG: Int?
    let carbsG: Int?
    let fatG: Int?
}

struct WeeklyAnalyticsDTO: Decodable {
    let days: [DailyLogDTO]
}

struct DailyLogDTO: Decodable, Identifiable {
    let id: String
    let date: String
    let totalCalories: Double?
    let totalProteinG: Double?
    let totalCarbsG: Double?
    let totalFatG: Double?
    let waterMl: Int?
}

struct TrendsDTO: Decodable {
    let days: [DailyLogDTO]
    let averages: AveragesDTO
    let daysLogged: Int
}

struct AveragesDTO: Decodable {
    let calories: Int
    let proteinG: Int
    let carbsG: Int
    let fatG: Int
}

struct AdherenceDTO: Decodable {
    let adherenceScore: Int
    let daysLogged: Int
    let totalDays: Int
}

// MARK: - Sync
struct SyncPushRequest: Encodable {
    let deviceId: String
    let entries: [SyncEntryRequest]
}

struct SyncEntryRequest: Encodable {
    let clientId: String
    let name: String
    let calories: Double?
    let proteinG: Double?
    let carbsG: Double?
    let fatG: Double?
    let source: String
    let loggedAt: String
}

struct SyncPushResponse: Decodable {
    let synced: [SyncMapping]
    let serverTimestamp: String
}

struct SyncMapping: Decodable {
    let clientId: String
    let serverId: String
}

struct SyncPullResponse: Decodable {
    let entries: [FoodEntryDTO]
    let serverTimestamp: String
}

struct SuccessResponse: Decodable {
    let success: Bool
}
