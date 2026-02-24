import { db } from './index.js';
import { foodDatabase } from './schema.js';

// Common foods with USDA-sourced nutrition data (per 100g)
const commonFoods = [
  { name: 'Chicken Breast, cooked', calories: 165, proteinG: 31, carbsG: 0, fatG: 3.6, fiberG: 0, sugarG: 0, sodiumMg: 74, source: 'usda', fdcId: '171077' },
  { name: 'Brown Rice, cooked', calories: 123, proteinG: 2.7, carbsG: 25.6, fatG: 1, fiberG: 1.6, sugarG: 0.4, sodiumMg: 4, source: 'usda', fdcId: '169704' },
  { name: 'Broccoli, raw', calories: 34, proteinG: 2.8, carbsG: 6.6, fatG: 0.4, fiberG: 2.6, sugarG: 1.7, sodiumMg: 33, source: 'usda', fdcId: '170379' },
  { name: 'Salmon, Atlantic, cooked', calories: 208, proteinG: 20, carbsG: 0, fatG: 13, fiberG: 0, sugarG: 0, sodiumMg: 59, source: 'usda', fdcId: '175167' },
  { name: 'Egg, whole, cooked', calories: 155, proteinG: 13, carbsG: 1.1, fatG: 11, fiberG: 0, sugarG: 1.1, sodiumMg: 124, source: 'usda', fdcId: '172183' },
  { name: 'Banana, raw', calories: 89, proteinG: 1.1, carbsG: 22.8, fatG: 0.3, fiberG: 2.6, sugarG: 12.2, sodiumMg: 1, source: 'usda', fdcId: '173944' },
  { name: 'Sweet Potato, cooked', calories: 90, proteinG: 2, carbsG: 20.7, fatG: 0.2, fiberG: 3.3, sugarG: 6.5, sodiumMg: 27, source: 'usda', fdcId: '168482' },
  { name: 'Greek Yogurt, plain, nonfat', calories: 59, proteinG: 10, carbsG: 3.6, fatG: 0.4, fiberG: 0, sugarG: 3.2, sodiumMg: 36, source: 'usda', fdcId: '170903' },
  { name: 'Oats, rolled, dry', calories: 379, proteinG: 13.2, carbsG: 67.7, fatG: 6.5, fiberG: 10.1, sugarG: 1, sodiumMg: 6, source: 'usda', fdcId: '173904' },
  { name: 'Avocado, raw', calories: 160, proteinG: 2, carbsG: 8.5, fatG: 14.7, fiberG: 6.7, sugarG: 0.7, sodiumMg: 7, source: 'usda', fdcId: '171705' },
  { name: 'Almonds, raw', calories: 579, proteinG: 21.2, carbsG: 21.7, fatG: 49.9, fiberG: 12.5, sugarG: 4.4, sodiumMg: 1, source: 'usda', fdcId: '170567' },
  { name: 'Spinach, raw', calories: 23, proteinG: 2.9, carbsG: 3.6, fatG: 0.4, fiberG: 2.2, sugarG: 0.4, sodiumMg: 79, source: 'usda', fdcId: '170416' },
  { name: 'Quinoa, cooked', calories: 120, proteinG: 4.4, carbsG: 21.3, fatG: 1.9, fiberG: 2.8, sugarG: 0.9, sodiumMg: 7, source: 'usda', fdcId: '168917' },
  { name: 'Turkey Breast, cooked', calories: 135, proteinG: 30, carbsG: 0, fatG: 1, fiberG: 0, sugarG: 0, sodiumMg: 46, source: 'usda', fdcId: '171082' },
  { name: 'Cottage Cheese, 2% fat', calories: 86, proteinG: 11.8, carbsG: 4.3, fatG: 2.3, fiberG: 0, sugarG: 4, sodiumMg: 321, source: 'usda', fdcId: '172179' },
  { name: 'Lentils, cooked', calories: 116, proteinG: 9, carbsG: 20.1, fatG: 0.4, fiberG: 7.9, sugarG: 1.8, sodiumMg: 2, source: 'usda', fdcId: '172421' },
  { name: 'Whole Wheat Bread', calories: 247, proteinG: 13, carbsG: 41, fatG: 3.4, fiberG: 7, sugarG: 6, sodiumMg: 400, source: 'usda', fdcId: '168013' },
  { name: 'Apple, raw', calories: 52, proteinG: 0.3, carbsG: 13.8, fatG: 0.2, fiberG: 2.4, sugarG: 10.4, sodiumMg: 1, source: 'usda', fdcId: '171688' },
  { name: 'Peanut Butter, smooth', calories: 588, proteinG: 25, carbsG: 20, fatG: 50, fiberG: 6, sugarG: 9.2, sodiumMg: 459, source: 'usda', fdcId: '172470' },
  { name: 'Tofu, firm', calories: 144, proteinG: 15.6, carbsG: 2.3, fatG: 8.7, fiberG: 1.2, sugarG: 0.6, sodiumMg: 14, source: 'usda', fdcId: '174272' },
  { name: 'White Rice, cooked', calories: 130, proteinG: 2.7, carbsG: 28.2, fatG: 0.3, fiberG: 0.4, sugarG: 0, sodiumMg: 1, source: 'usda', fdcId: '169756' },
  { name: 'Olive Oil', calories: 884, proteinG: 0, carbsG: 0, fatG: 100, fiberG: 0, sugarG: 0, sodiumMg: 2, source: 'usda', fdcId: '171413' },
  { name: 'Milk, whole', calories: 61, proteinG: 3.2, carbsG: 4.8, fatG: 3.3, fiberG: 0, sugarG: 5, sodiumMg: 43, source: 'usda', fdcId: '171265' },
  { name: 'Cheddar Cheese', calories: 403, proteinG: 25, carbsG: 1.3, fatG: 33, fiberG: 0, sugarG: 0.5, sodiumMg: 621, source: 'usda', fdcId: '171241' },
  { name: 'Black Beans, cooked', calories: 132, proteinG: 8.9, carbsG: 23.7, fatG: 0.5, fiberG: 8.7, sugarG: 0.3, sodiumMg: 1, source: 'usda', fdcId: '173735' },
];

async function seed() {
  console.log('Seeding food database...');

  for (const food of commonFoods) {
    await db.insert(foodDatabase).values({
      ...food,
      servingSize: 100,
      servingUnit: 'g',
    }).onConflictDoNothing();
  }

  console.log(`Seeded ${commonFoods.length} common foods`);
  process.exit(0);
}

seed().catch((err) => {
  console.error('Seed failed:', err);
  process.exit(1);
});
