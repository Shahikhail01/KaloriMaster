Tier 1 — Core Value Features (Highest User Retention)
1. Scan History & Restaurant Library
Save every scanned menu with restaurant name, date, and thumbnail
Swipe-to-delete, rename restaurant, re-open any past scan
"Visited Before" badge when scanning the same restaurant again
Hive/SQLite local storage, no cloud required
2. Daily Meal Log + Calorie Budget
The single most-liked feature in every competing app:

Add any item (from scan or manual lookup) to Breakfast / Lunch / Dinner / Snacks
A daily ring/progress bar showing calories consumed vs. goal
Remaining macro tiles (protein, carbs, fat left for the day)
Persisted per day with a calendar view to scroll back
3. Enhanced Item Detail Card
The current card shows basic macros. Additions that test extremely well:

Addition	Why Users Love It
Macro pie/donut chart (fat/protein/carbs)	Visual — instantly scannable
% of Daily Value (e.g. "32% of your daily fat")	Personalised context
Health Score badge (1–10, colour-coded)	Quick pass/fail signal
Diet compatibility chips — Keto / Vegan / High-Protein / Low-Carb	Lifestyle filtering
Allergen warning row — Nuts / Dairy / Gluten / Eggs	Safety-critical, very popular
Calorie density bar (kcal per 100g vs average dish)	Portion intelligence
"Add to today's log" button	Conversion to daily use
4. User Profile & Smart Goals
Height, weight, age, activity level → auto-calculated TDEE
Goal selector: Lose weight / Maintain / Gain muscle
Personalised daily calorie and macro targets
BMI + ideal weight range display
Tier 2 — Differentiation Features
5. AI "Best Pick" on Menu Results Page
After scanning a menu, use the already-fetched nutrition data to:

Highlight the top 3 healthiest dishes with a green crown icon
Show a "Worst pick" warning on the highest-calorie item
Filter buttons: "Under 500 cal", "High Protein", "Keto-friendly"
6. Side-by-Side Item Comparison
Long-press two items on the results page → full-screen comparison table. Popular in restaurant review apps.

7. Share as Image
Generate a styled card (like a recipe card) from the detail page — shareable to WhatsApp/Instagram. Very high social engagement driver.

8. Portion Size Slider
On the detail card, a slider ×0.5 → ×1 → ×1.5 → ×2 that scales all macros live. This is the #1 requested feature in MyFitnessPal reviews.

9. Water Intake Tracker
Simple +250ml tap buttons on the home page, daily target bar. Low effort, very high retention impact.

Tier 3 — Premium / Power User
10. Barcode Scanner Tab
Scan packaged food barcodes using the Open Food Facts free API — complements the restaurant scanner perfectly and adds massive food database coverage.

11. Weekly Trends Dashboard
Charts (fl_chart) showing:

Daily calorie intake vs. goal over 7/30 days
Macro distribution over time
Most scanned restaurants
12. Menu Language Auto-Detect & Translate
If OCR detects non-English text, call a translation step before nutrition lookup. Enables use abroad.

Quick Wins on the Existing Detail Card (Minimal Code)
These require only adding fields to NutritionInfo and updating the MiniMax prompt:

Sugar (nf_sugars) — already in Nutritionix schema, just not requested
Sodium — major health concern, users want it
Cholesterol
Saturated Fat vs Total Fat split
Estimated cooking method (grilled / fried / steamed) — MiniMax can infer this