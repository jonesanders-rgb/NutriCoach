interface OpenFoodFactsProduct {
  code: string;
  product_name: string;
  brands?: string;
  nutriments: {
    'energy-kcal_100g'?: number;
    proteins_100g?: number;
    carbohydrates_100g?: number;
    fat_100g?: number;
    fiber_100g?: number;
    sugars_100g?: number;
    sodium_100g?: number;
    [key: string]: number | undefined;
  };
  serving_size?: string;
  serving_quantity?: number;
}

const cache = new Map<string, { data: any; expiry: number }>();
const CACHE_TTL = 24 * 60 * 60 * 1000; // 24 hours

export async function lookupBarcode(barcode: string): Promise<OpenFoodFactsProduct | null> {
  // Check cache
  const cached = cache.get(barcode);
  if (cached && cached.expiry > Date.now()) {
    return cached.data;
  }

  try {
    const response = await fetch(
      `https://world.openfoodfacts.org/api/v2/product/${barcode}.json`,
      { headers: { 'User-Agent': 'NutriCoach/1.0' } }
    );

    if (!response.ok) return null;

    const data = await response.json() as any;
    if (data.status !== 1 || !data.product) return null;

    const product = data.product as OpenFoodFactsProduct;
    product.code = barcode;

    cache.set(barcode, { data: product, expiry: Date.now() + CACHE_TTL });
    return product;
  } catch {
    return null;
  }
}

export function normalizeProduct(product: OpenFoodFactsProduct) {
  const n = product.nutriments;
  return {
    barcode: product.code,
    name: product.product_name || 'Unknown Product',
    brand: product.brands || null,
    servingSize: product.serving_quantity || 100,
    servingUnit: 'g',
    calories: n['energy-kcal_100g'] || 0,
    proteinG: n.proteins_100g || 0,
    carbsG: n.carbohydrates_100g || 0,
    fatG: n.fat_100g || 0,
    fiberG: n.fiber_100g || 0,
    sugarG: n.sugars_100g || 0,
    sodiumMg: (n.sodium_100g || 0) * 1000,
    source: 'openfoodfacts' as const,
  };
}
