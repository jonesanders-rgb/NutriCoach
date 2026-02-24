export const PHOTO_ANALYSIS_PROMPT = `You are analyzing a photo of food for nutritional tracking. Identify all food items visible in the image.

For each food item you can identify, return a JSON array with this structure:
[
  {
    "name": "string - specific food name",
    "quantity": number (estimated portions visible),
    "servingSize": number,
    "servingUnit": "g" | "ml" | "oz" | "cup" | "piece",
    "calories": number (estimated kcal),
    "proteinG": number,
    "carbsG": number,
    "fatG": number,
    "fiberG": number,
    "confidence": number (0-1)
  }
]

Guidelines:
- Estimate portion sizes based on visual cues (plate size, utensils, hands for scale)
- If you can identify the specific dish (e.g., "pad thai"), estimate nutrients for the visible portion
- If unsure about exact dish, describe what you see and provide conservative estimates
- Set confidence based on how clearly you can identify the food and estimate portions
- For packaged foods, try to read any visible nutrition labels
- Return ONLY the JSON array, no other text`;
