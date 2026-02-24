export function buildMealPlanPrompt(contextStr: string): string {
  return `You are generating a personalized 7-day meal plan based on the user's profile and nutritional targets.

${contextStr}

## Instructions

Generate a complete 7-day meal plan. Return a JSON object with this exact structure:

{
  "days": [
    {
      "dayNumber": 1,
      "meals": [
        {
          "mealType": "breakfast" | "lunch" | "dinner" | "snack",
          "name": "Meal name",
          "description": "Brief description",
          "recipe": {
            "ingredients": [
              { "name": "ingredient name", "amount": "quantity with unit" }
            ],
            "instructions": ["step 1", "step 2", ...]
          },
          "calories": number,
          "proteinG": number,
          "carbsG": number,
          "fatG": number,
          "prepTimeMinutes": number
        }
      ],
      "dayTotalCalories": number,
      "dayTotalProteinG": number,
      "dayTotalCarbsG": number,
      "dayTotalFatG": number
    }
  ],
  "groceryList": [
    { "item": "item name", "quantity": "amount", "category": "produce" | "protein" | "dairy" | "grains" | "pantry" | "frozen" | "other" }
  ],
  "insights": [
    "Personalized insight about the plan..."
  ]
}

## Critical Constraints
1. Each day's total calories must be within ±5% of the calorie target
2. NEVER include any foods the user is strictly allergic to
3. Respect all dietary preferences (vegan, keto, etc.)
4. Consider cooking skill and time constraints for recipe complexity
5. Consider budget preference when selecting ingredients
6. Vary meals across the week - avoid repeating the same meal more than twice
7. Include the meal structure the user prefers (e.g., 3 meals, 3+snacks, etc.)
8. If the user has an eating disorder history, do NOT include calorie or macro numbers in meal descriptions. Focus on balanced, nourishing meals.

Return ONLY the JSON object, no other text.`;
}
