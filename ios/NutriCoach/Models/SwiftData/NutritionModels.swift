import SwiftData
import Foundation

@Model
final class UserProfileModel {
    @Attribute(.unique) var userId: String
    var displayName: String?
    var gender: String?
    var age: Int?
    var heightCm: Double?
    var weightKg: Double?
    var activityLevel: String?
    var primaryGoal: String?
    var secondaryGoals: [String]
    var dietaryPreferences: [String]
    var dislikedFoods: [String]
    var allergiesData: Data?  // JSON encoded
    var medicalConditions: [String]
    var hasEatingDisorderHistory: Bool
    var calorieTarget: Int?
    var proteinTargetG: Int?
    var carbTargetG: Int?
    var fatTargetG: Int?
    var onboardingCompleted: Bool
    var updatedAt: Date

    init(userId: String) {
        self.userId = userId
        self.secondaryGoals = []
        self.dietaryPreferences = []
        self.dislikedFoods = []
        self.medicalConditions = []
        self.hasEatingDisorderHistory = false
        self.onboardingCompleted = false
        self.updatedAt = Date()
    }
}

@Model
final class FoodEntryModel {
    var id: String
    var userId: String
    var mealId: String?
    var name: String
    var brand: String?
    var servingSize: Double?
    var servingUnit: String?
    var quantity: Double
    var calories: Double?
    var proteinG: Double?
    var carbsG: Double?
    var fatG: Double?
    var fiberG: Double?
    var sugarG: Double?
    var sodiumMg: Double?
    var source: String
    var barcode: String?
    var userConfirmed: Bool
    var syncStatus: String
    var loggedAt: Date
    var createdAt: Date

    init(name: String, source: FoodSource, userId: String) {
        self.id = UUID().uuidString
        self.userId = userId
        self.name = name
        self.quantity = 1
        self.source = source.rawValue
        self.userConfirmed = false
        self.syncStatus = SyncStatus.pending.rawValue
        self.loggedAt = Date()
        self.createdAt = Date()
    }
}

@Model
final class MealModel {
    var id: String
    var userId: String
    var mealType: String
    var name: String?
    var loggedAt: Date

    init(mealType: MealType, userId: String) {
        self.id = UUID().uuidString
        self.userId = userId
        self.mealType = mealType.rawValue
        self.loggedAt = Date()
    }
}

@Model
final class DailyLogModel {
    var id: String
    var userId: String
    @Attribute(.unique) var date: String
    var totalCalories: Double
    var totalProteinG: Double
    var totalCarbsG: Double
    var totalFatG: Double
    var totalFiberG: Double
    var waterMl: Int
    var adherenceScore: Double?
    var updatedAt: Date

    init(userId: String, date: String) {
        self.id = UUID().uuidString
        self.userId = userId
        self.date = date
        self.totalCalories = 0
        self.totalProteinG = 0
        self.totalCarbsG = 0
        self.totalFatG = 0
        self.totalFiberG = 0
        self.waterMl = 0
        self.updatedAt = Date()
    }
}

@Model
final class NutritionPlanModel {
    var id: String
    var userId: String
    var name: String?
    var status: String
    var startDate: String?
    var endDate: String?
    var dailyCalorieTarget: Int?
    var dailyProteinG: Int?
    var dailyCarbsG: Int?
    var dailyFatG: Int?
    var planDataJSON: Data?
    var groceryListJSON: Data?
    var insights: [String]
    var createdAt: Date

    init(userId: String) {
        self.id = UUID().uuidString
        self.userId = userId
        self.status = "generating"
        self.insights = []
        self.createdAt = Date()
    }
}

@Model
final class SuggestionModel {
    var id: String
    var userId: String
    var type: String
    var priority: String
    var title: String
    var message: String
    var isRead: Bool
    var isDismissed: Bool
    var actedOn: Bool
    var createdAt: Date

    init(userId: String, type: String, title: String, message: String) {
        self.id = UUID().uuidString
        self.userId = userId
        self.type = type
        self.priority = "medium"
        self.title = title
        self.message = message
        self.isRead = false
        self.isDismissed = false
        self.actedOn = false
        self.createdAt = Date()
    }
}

@Model
final class ProgressSnapshotModel {
    var id: String
    var userId: String
    var date: String
    var weightKg: Double?
    var bodyFatPercentage: Double?
    var notes: String?
    var createdAt: Date

    init(userId: String, date: String) {
        self.id = UUID().uuidString
        self.userId = userId
        self.date = date
        self.createdAt = Date()
    }
}
