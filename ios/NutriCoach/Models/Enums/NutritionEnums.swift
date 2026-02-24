import Foundation

enum GoalType: String, Codable, CaseIterable, Identifiable {
    case eatHealthier = "eat_healthier"
    case loseWeight = "lose_weight"
    case buildMuscle = "build_muscle"
    case manageCondition = "manage_condition"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .eatHealthier: "Eat Healthier"
        case .loseWeight: "Lose Weight"
        case .buildMuscle: "Build Muscle"
        case .manageCondition: "Manage a Health Condition"
        }
    }

    var icon: String {
        switch self {
        case .eatHealthier: "leaf.fill"
        case .loseWeight: "scalemass.fill"
        case .buildMuscle: "dumbbell.fill"
        case .manageCondition: "heart.text.square.fill"
        }
    }
}

enum ActivityLevel: String, Codable, CaseIterable, Identifiable {
    case sedentary
    case lightlyActive = "lightly_active"
    case moderatelyActive = "moderately_active"
    case veryActive = "very_active"
    case athlete

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .sedentary: "Sedentary"
        case .lightlyActive: "Lightly Active"
        case .moderatelyActive: "Moderately Active"
        case .veryActive: "Very Active"
        case .athlete: "Athlete"
        }
    }
}

enum MealType: String, Codable, CaseIterable, Identifiable {
    case breakfast, lunch, dinner, snack

    var id: String { rawValue }

    var displayName: String { rawValue.capitalized }

    var icon: String {
        switch self {
        case .breakfast: "sunrise.fill"
        case .lunch: "sun.max.fill"
        case .dinner: "moon.fill"
        case .snack: "carrot.fill"
        }
    }
}

enum FoodSource: String, Codable {
    case text, barcode, photo, manual
}

enum SyncStatus: String, Codable {
    case synced, pending, conflict
}

enum FitnessObjective: String, Codable, CaseIterable, Identifiable {
    case loseFat = "lose_fat"
    case buildMuscle = "build_muscle"
    case recomp
    case performance
    case maintain

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .loseFat: "Lose Fat"
        case .buildMuscle: "Build Muscle"
        case .recomp: "Body Recomposition"
        case .performance: "Athletic Performance"
        case .maintain: "Maintain"
        }
    }
}

enum DietaryPreference: String, Codable, CaseIterable, Identifiable {
    case vegetarian, vegan, pescatarian, keto, paleo, mediterranean
    case halal, kosher
    case glutenFree = "gluten_free"
    case dairyFree = "dairy_free"
    case lowSodium = "low_sodium"
    case lowFODMAP = "low_fodmap"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .vegetarian: "Vegetarian"
        case .vegan: "Vegan"
        case .pescatarian: "Pescatarian"
        case .keto: "Keto"
        case .paleo: "Paleo"
        case .mediterranean: "Mediterranean"
        case .halal: "Halal"
        case .kosher: "Kosher"
        case .glutenFree: "Gluten-Free"
        case .dairyFree: "Dairy-Free"
        case .lowSodium: "Low Sodium"
        case .lowFODMAP: "Low FODMAP"
        }
    }
}

enum CommonAllergen: String, Codable, CaseIterable, Identifiable {
    case milk, eggs, peanuts, treeNuts = "tree_nuts", wheat, soy, fish, shellfish, sesame

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .milk: "Milk"
        case .eggs: "Eggs"
        case .peanuts: "Peanuts"
        case .treeNuts: "Tree Nuts"
        case .wheat: "Wheat/Gluten"
        case .soy: "Soy"
        case .fish: "Fish"
        case .shellfish: "Shellfish"
        case .sesame: "Sesame"
        }
    }
}

enum MedicalCondition: String, Codable, CaseIterable, Identifiable {
    case type1Diabetes = "t1d"
    case type2Diabetes = "t2d"
    case heartDisease = "heart_disease"
    case hypertension
    case pcos
    case ibs
    case celiac
    case kidneyDisease = "kidney_disease"
    case gerd
    case eatingDisorderHistory = "eating_disorder"
    case pregnancy
    case thyroid

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .type1Diabetes: "Type 1 Diabetes"
        case .type2Diabetes: "Type 2 Diabetes"
        case .heartDisease: "Heart Disease"
        case .hypertension: "Hypertension"
        case .pcos: "PCOS"
        case .ibs: "IBS"
        case .celiac: "Celiac Disease"
        case .kidneyDisease: "Kidney Disease"
        case .gerd: "GERD"
        case .eatingDisorderHistory: "Eating Disorder History"
        case .pregnancy: "Pregnancy"
        case .thyroid: "Thyroid Condition"
        }
    }
}

enum CookingSkill: String, Codable, CaseIterable, Identifiable {
    case beginner, intermediate, advanced

    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }
}

enum BudgetPreference: String, Codable, CaseIterable, Identifiable {
    case budget, moderate, premium

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .budget: "Budget-Friendly"
        case .moderate: "Moderate"
        case .premium: "Premium/No Limit"
        }
    }
}

enum PlanStyle: String, Codable, CaseIterable, Identifiable {
    case precise, flexible, simple

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .precise: "Precise Macros"
        case .flexible: "Flexible Guidelines"
        case .simple: "Simple Visual"
        }
    }
}
