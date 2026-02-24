import SwiftUI

@Observable
final class OnboardingViewModel {
    // Step tracking
    var currentStep = 0
    let totalSteps = 8
    var isSubmitting = false
    var errorMessage: String?

    // Section 1: Goals
    var primaryGoal: GoalType?
    var secondaryGoals: Set<String> = []

    // Section 2: Personal Info
    var gender = "female"
    var age = 30
    var heightCm: Double = 170
    var weightKg: Double = 70
    var activityLevel: ActivityLevel = .moderatelyActive
    var useImperial = false

    // Section 3: Dietary
    var dietaryPreferences: Set<DietaryPreference> = []
    var dislikedFoods: [String] = []
    var dislikedFoodText = ""

    // Section 4: Allergies
    var hasAllergies = false
    var allergies: Set<CommonAllergen> = []
    var intolerances: Set<String> = []

    // Section 5: Medical
    var hasMedicalConditions = false
    var medicalConditions: Set<MedicalCondition> = []
    var medications = ""
    var providerGuidelines = ""
    var hasEatingDisorderHistory = false
    var acceptedMedicalDisclaimer = false

    // Section 6: Fitness
    var fitnessObjective: FitnessObjective?
    var targetWeightKg: Double?
    var trainingTypes: Set<String> = []
    var trainingHoursPerWeek: Double = 0

    // Section 7: Lifestyle
    var mealStructure = "3_meals"
    var cookingSkill: CookingSkill = .intermediate
    var cookingTimeMinutes = 30
    var budgetPreference: BudgetPreference = .moderate
    var kitchenEquipment: Set<String> = []

    // Section 8: Current habits
    var typicalBreakfast = ""
    var typicalLunch = ""
    var typicalDinner = ""
    var waterIntakeMl = 2000
    var snackingPattern = "moderate"
    var planStyle: PlanStyle = .flexible

    // Computed
    var showFitnessSection: Bool {
        primaryGoal == .buildMuscle || primaryGoal == .loseWeight
    }

    var showMedicalSection: Bool {
        primaryGoal == .manageCondition || hasMedicalConditions
    }

    var progress: Double {
        Double(currentStep + 1) / Double(totalSteps)
    }

    var heightFeet: Int {
        get { Int(heightCm / 30.48) }
        set { heightCm = Double(newValue) * 30.48 + Double(heightInches) * 2.54 }
    }

    var heightInches: Int {
        get { Int((heightCm - Double(heightFeet) * 30.48) / 2.54) }
        set { heightCm = Double(heightFeet) * 30.48 + Double(newValue) * 2.54 }
    }

    var weightLbs: Double {
        get { weightKg * 2.20462 }
        set { weightKg = newValue / 2.20462 }
    }

    func nextStep() {
        // Skip fitness section if not relevant
        if currentStep == 4 && !showFitnessSection {
            currentStep = 6
        } else if currentStep == 3 && !showMedicalSection && !showFitnessSection {
            currentStep = 6
        } else if currentStep == 3 && !showMedicalSection {
            currentStep = 5
        } else {
            currentStep = min(currentStep + 1, totalSteps - 1)
        }
    }

    func previousStep() {
        if currentStep == 6 && !showFitnessSection && !showMedicalSection {
            currentStep = 3
        } else if currentStep == 6 && !showFitnessSection {
            currentStep = 4
        } else if currentStep == 5 && !showMedicalSection {
            currentStep = 3
        } else {
            currentStep = max(currentStep - 1, 0)
        }
    }

    func buildRequest() -> OnboardingRequest {
        let allergyDTOs = allergies.map { AllergyDTO(name: $0.rawValue, severity: "strict") }
            + intolerances.map { AllergyDTO(name: $0, severity: "avoid") }

        // Auto-check wheat allergy if gluten-free is selected
        var finalAllergies = allergyDTOs
        if dietaryPreferences.contains(.glutenFree) && !allergies.contains(.wheat) {
            finalAllergies.append(AllergyDTO(name: "wheat", severity: "strict"))
        }

        return OnboardingRequest(
            primaryGoal: primaryGoal?.rawValue ?? "eat_healthier",
            secondaryGoals: Array(secondaryGoals),
            gender: gender,
            age: age,
            heightCm: heightCm,
            weightKg: weightKg,
            activityLevel: activityLevel.rawValue,
            dietaryPreferences: dietaryPreferences.map(\.rawValue),
            dislikedFoods: dislikedFoods,
            allergies: finalAllergies,
            medicalConditions: medicalConditions.map(\.rawValue),
            medications: medications.isEmpty ? nil : medications,
            providerGuidelines: providerGuidelines.isEmpty ? nil : providerGuidelines,
            hasEatingDisorderHistory: hasEatingDisorderHistory,
            fitnessObjective: fitnessObjective?.rawValue,
            targetWeightKg: targetWeightKg,
            trainingTypes: Array(trainingTypes),
            trainingHoursPerWeek: trainingHoursPerWeek > 0 ? trainingHoursPerWeek : nil,
            mealStructure: mealStructure,
            cookingSkill: cookingSkill.rawValue,
            cookingTimeMinutes: cookingTimeMinutes,
            budgetPreference: budgetPreference.rawValue,
            kitchenEquipment: Array(kitchenEquipment),
            waterIntakeMl: waterIntakeMl,
            snackingPattern: snackingPattern,
            planStyle: planStyle.rawValue,
            typicalBreakfast: typicalBreakfast.isEmpty ? nil : typicalBreakfast,
            typicalLunch: typicalLunch.isEmpty ? nil : typicalLunch,
            typicalDinner: typicalDinner.isEmpty ? nil : typicalDinner
        )
    }

    func submit(apiClient: APIClient, appState: AppState) async {
        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            let request = buildRequest()
            let _: ProfileDTO = try await apiClient.post("/profile/onboarding", body: request)
            await MainActor.run {
                appState.isOnboardingCompleted = true
            }
        } catch {
            errorMessage = "Failed to save profile: \(error.localizedDescription)"
        }
    }
}
