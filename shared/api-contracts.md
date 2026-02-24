# NutriCoach API Contracts

Base URL: `http://localhost:3000`

## Authentication

All authenticated endpoints require: `Authorization: Bearer <access_token>`

### POST /auth/register
```json
// Request
{ "email": "string", "password": "string (min 8)", "displayName": "string?" }
// Response 201
{ "user": { "id": "uuid", "email": "string" }, "accessToken": "string", "refreshToken": "string" }
```

### POST /auth/login
```json
// Request
{ "email": "string", "password": "string" }
// Response 200
{ "user": { "id": "uuid", "email": "string" }, "accessToken": "string", "refreshToken": "string", "onboardingCompleted": "boolean" }
```

### POST /auth/refresh
```json
// Request
{ "refreshToken": "string" }
// Response 200
{ "accessToken": "string", "refreshToken": "string" }
```

### POST /auth/logout (authenticated)
```json
// Request
{ "refreshToken": "string" }
// Response 200
{ "success": true }
```

## Profile

### GET /profile (authenticated)
Returns full profile object.

### POST /profile/onboarding (authenticated)
```json
// Request: OnboardingRequest (all 8 sections)
{
  "primaryGoal": "eat_healthier|lose_weight|build_muscle|manage_condition",
  "secondaryGoals": ["string"],
  "gender": "string",
  "age": "number",
  "heightCm": "number",
  "weightKg": "number",
  "activityLevel": "sedentary|lightly_active|moderately_active|very_active|athlete",
  "dietaryPreferences": ["string"],
  "dislikedFoods": ["string"],
  "allergies": [{ "name": "string", "severity": "strict|avoid" }],
  "medicalConditions": ["string"],
  "medications": "string?",
  "providerGuidelines": "string?",
  "hasEatingDisorderHistory": "boolean",
  "fitnessObjective": "lose_fat|build_muscle|recomp|performance|maintain|null",
  "targetWeightKg": "number?",
  "trainingTypes": ["string"],
  "trainingHoursPerWeek": "number?",
  "mealStructure": "string?",
  "cookingSkill": "string?",
  "cookingTimeMinutes": "number?",
  "budgetPreference": "string?",
  "kitchenEquipment": ["string"],
  "waterIntakeMl": "number?",
  "snackingPattern": "string?",
  "planStyle": "string?",
  "typicalBreakfast": "string?",
  "typicalLunch": "string?",
  "typicalDinner": "string?"
}
// Response 200: Profile object with calculated TDEE and macro targets
```

### PUT /profile (authenticated)
Partial profile update. Recalculates TDEE/macros if body metrics change.

## Food Log

### POST /food-log/parse (authenticated)
```json
// Request
{ "text": "string (natural language)", "mealType": "breakfast|lunch|dinner|snack|null" }
// Response 200
{ "items": [{ "name": "string", "quantity": "number", "servingSize": "number", "servingUnit": "string", "calories": "number", "proteinG": "number", "carbsG": "number", "fatG": "number", "fiberG": "number", "source": "text", "needsConfirmation": "boolean" }] }
```

### POST /food-log/photo (authenticated)
Multipart upload or base64 image for Claude Vision analysis. Same response format as parse.

### GET /food-log/barcode/:code (authenticated)
Returns product nutrition data from OpenFoodFacts cache or live lookup.

### GET /food-log/search?q=query&limit=20 (authenticated)
Full-text food search against local database.

### POST /food-log/entries (authenticated)
```json
// Request
{ "name": "string", "brand": "string?", "servingSize": "number?", "servingUnit": "string?", "quantity": "number", "calories": "number?", "proteinG": "number?", "carbsG": "number?", "fatG": "number?", "fiberG": "number?", "sugarG": "number?", "sodiumMg": "number?", "source": "text|barcode|photo|manual", "barcode": "string?", "mealType": "breakfast|lunch|dinner|snack?", "loggedAt": "ISO8601?" }
// Response 201: Created food entry
```

### GET /food-log/entries?date=YYYY-MM-DD (authenticated)
Returns food entries for the given date.

### DELETE /food-log/entries/:id (authenticated)

## Meal Plans

### POST /meal-plans/generate (authenticated)
Returns 202 with `{ "planId": "uuid", "status": "generating" }`. Poll GET /meal-plans/:id for status.

### GET /meal-plans/:id (authenticated)
Returns plan with meals when status is "active".

### GET /meal-plans (authenticated)
Lists all user plans.

### POST /meal-plans/:planId/meals/:mealId/swap (authenticated)
Swaps a meal using Claude AI.

## Suggestions

### GET /suggestions (authenticated)
Returns undismissed suggestions.

### GET /suggestions/stream (authenticated)
SSE stream for real-time coaching suggestions.

### PUT /suggestions/:id/read (authenticated)
### PUT /suggestions/:id/dismiss (authenticated)
### PUT /suggestions/:id/acted (authenticated)

## Analytics

### GET /analytics/daily?date=YYYY-MM-DD (authenticated)
### GET /analytics/weekly (authenticated)
### GET /analytics/trends (authenticated) — 30-day data with averages
### GET /analytics/adherence (authenticated) — 7-day adherence score

## Sync

### POST /sync/push (authenticated)
```json
{ "deviceId": "string", "entries": [{ "clientId": "string", "name": "string", "calories": "number?", "proteinG": "number?", "carbsG": "number?", "fatG": "number?", "source": "string", "loggedAt": "ISO8601" }] }
```

### GET /sync/pull?deviceId=string&since=ISO8601 (authenticated)
Returns entries updated since timestamp.
