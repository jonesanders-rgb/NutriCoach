export function buildFoodAnalysisPrompt(contextStr: string, foodEntry: string): string {
  return `You are providing real-time nutritional coaching feedback after the user logged a food item.

${contextStr}

## Food Just Logged
${foodEntry}

## Instructions
Provide a brief, helpful coaching response (2-3 sentences max). Consider:

1. How this food fits into their remaining daily budget
2. Whether it aligns with their goals and dietary preferences
3. A constructive suggestion for the rest of the day

Guidelines:
- Be encouraging, not judgmental
- If the food is a good choice, say so briefly
- If it puts them over on a macro, suggest a balancing food for next meal
- If they have an eating disorder history, focus on variety and nourishment, not numbers
- Keep it conversational and supportive

Respond with a JSON object:
{
  "type": "encouragement" | "warning" | "tip" | "insight" | "adjustment",
  "priority": "low" | "medium" | "high",
  "title": "Short title (max 50 chars)",
  "message": "Your coaching response (2-3 sentences)"
}`;
}
