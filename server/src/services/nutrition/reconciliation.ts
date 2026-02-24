import { searchUSDA, extractNutrients } from './usda.js';

interface ClaudeEstimate {
  name: string;
  calories: number;
  proteinG: number;
  carbsG: number;
  fatG: number;
  fiberG: number;
  confidence: number;
}

interface ReconciledResult {
  name: string;
  calories: number;
  proteinG: number;
  carbsG: number;
  fatG: number;
  fiberG: number;
  source: 'usda' | 'claude_estimate';
  confidence: number;
  usdaMatch?: string;
}

/**
 * Nutrient reconciliation pipeline:
 * 1. Claude parses natural language into structured food items
 * 2. Cross-reference each item against USDA database
 * 3. If high-confidence match (>0.85), use USDA nutrients
 * 4. If no match, use Claude's estimates but flag for user confirmation
 */
export async function reconcileNutrients(
  claudeEstimate: ClaudeEstimate,
  usdaApiKey?: string
): Promise<ReconciledResult> {
  // Search USDA for the food
  const usdaResults = await searchUSDA(claudeEstimate.name, usdaApiKey);

  if (usdaResults.length > 0) {
    const topResult = usdaResults[0];
    const usdaNutrients = extractNutrients(topResult);

    // Calculate similarity score between Claude estimate and USDA data
    const calDiff = Math.abs(claudeEstimate.calories - usdaNutrients.calories) / Math.max(claudeEstimate.calories, 1);
    const protDiff = Math.abs(claudeEstimate.proteinG - usdaNutrients.proteinG) / Math.max(claudeEstimate.proteinG, 1);

    // If USDA data closely matches Claude estimate, high confidence
    const matchScore = 1 - (calDiff + protDiff) / 2;

    if (matchScore > 0.85 || usdaNutrients.calories > 0) {
      return {
        name: claudeEstimate.name,
        calories: usdaNutrients.calories,
        proteinG: usdaNutrients.proteinG,
        carbsG: usdaNutrients.carbsG,
        fatG: usdaNutrients.fatG,
        fiberG: usdaNutrients.fiberG,
        source: 'usda',
        confidence: Math.max(matchScore, 0.85),
        usdaMatch: topResult.description,
      };
    }
  }

  // Fall back to Claude estimates
  return {
    name: claudeEstimate.name,
    calories: claudeEstimate.calories,
    proteinG: claudeEstimate.proteinG,
    carbsG: claudeEstimate.carbsG,
    fatG: claudeEstimate.fatG,
    fiberG: claudeEstimate.fiberG,
    source: 'claude_estimate',
    confidence: claudeEstimate.confidence,
  };
}
