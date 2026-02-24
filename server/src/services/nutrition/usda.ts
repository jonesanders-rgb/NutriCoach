const USDA_API_BASE = 'https://api.nal.usda.gov/fdc/v1';

interface USDAFood {
  fdcId: number;
  description: string;
  brandName?: string;
  foodNutrients: {
    nutrientId: number;
    nutrientName: string;
    value: number;
    unitName: string;
  }[];
}

// USDA nutrient IDs
const NUTRIENT_IDS = {
  ENERGY: 1008,
  PROTEIN: 1003,
  CARBS: 1005,
  FAT: 1004,
  FIBER: 1079,
  SUGAR: 2000,
  SODIUM: 1093,
};

export async function searchUSDA(query: string, apiKey?: string): Promise<USDAFood[]> {
  const key = apiKey || 'DEMO_KEY';
  try {
    const response = await fetch(
      `${USDA_API_BASE}/foods/search?query=${encodeURIComponent(query)}&pageSize=5&api_key=${key}`,
      { headers: { 'User-Agent': 'NutriCoach/1.0' } }
    );

    if (!response.ok) return [];

    const data = await response.json() as any;
    return (data.foods || []) as USDAFood[];
  } catch {
    return [];
  }
}

export function extractNutrients(food: USDAFood) {
  const getNutrient = (id: number) => {
    const n = food.foodNutrients.find(fn => fn.nutrientId === id);
    return n?.value || 0;
  };

  return {
    fdcId: String(food.fdcId),
    name: food.description,
    brand: food.brandName || null,
    servingSize: 100,
    servingUnit: 'g',
    calories: getNutrient(NUTRIENT_IDS.ENERGY),
    proteinG: getNutrient(NUTRIENT_IDS.PROTEIN),
    carbsG: getNutrient(NUTRIENT_IDS.CARBS),
    fatG: getNutrient(NUTRIENT_IDS.FAT),
    fiberG: getNutrient(NUTRIENT_IDS.FIBER),
    sugarG: getNutrient(NUTRIENT_IDS.SUGAR),
    sodiumMg: getNutrient(NUTRIENT_IDS.SODIUM),
    source: 'usda' as const,
  };
}
