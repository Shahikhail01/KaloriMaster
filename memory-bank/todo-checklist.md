# 📝 TODO Checklist - Discovery Hub Pivot

**Last Updated:** October 26, 2023
**Status:** 2.0.0 Architecture Core Complete

---

## 🎯 Tier 1: CRITICAL REFACTOR (The Foundation)

### 1. Data Model Evolution (The "Brain")
- [x] **Update `NutritionInfo` Entity & Model**
  - [x] Add `healthGrade` (String: A-F)
  - [x] Add `aiVerdict` (String)
  - [x] Add `tags` (List<String>: e.g., "Keto", "High Sodium")
- [x] **Create `SavedMeal` Entity & Model**
  - [x] Fields: `id`, `name`, `nutritionInfo`, `userScore` (1-5), `userComment`, `restaurantId`, `timestamp`.
- [x] **Create `SavedRestaurant` Entity & Model**
  - [x] Fields: `id`, `name`, `location`, `averageHealthGrade`, `savedMealsCount`, `overallSentiment`.
- [x] **Hive Adapters**: Register new adapters for these models.

### 2. Business Logic (SOLID Services)
- [x] **Implement `HealthGradingService`**
  - [x] Logic for calculating A-F based on macros vs user goals.
- [x] **Implement `AIVerdictService`**
  - [x] Synthesis of nutritional data into a 1-sentence summary.
- [x] **Update `UserProfileCubit`**
  - [x] Add `healthFocus` field (Weight Loss, Muscle Gain, Low Sodium, etc.).

---

## 🚀 Tier 2: THE DISCOVERY UI (Modern & Hi-Tech)

### 1. The Discovery Hub (Home Redesign)
- [x] **Implement "Magic" Scan Button**
  - [x] Centered, glowing/pulsing animation.
- [x] **Implement Discovery Toggle**
  - [x] High-tech switch between "Best Meals" and "Top Restaurants".
- [x] **Horizontal Carousels**
  - [x] "AI Picks for You" (based on `healthFocus`).
  - [x] "Your Hall of Fame" (highest rated saved meals).
- [x] **Discovery Feed**
  - [x] List of `SavedMealCard` or `SavedRestaurantCard` with Glassmorphism.

### 2. The Verdict Detail Page
- [x] **Macro Radial Chart**: 3D-style gradient chart.
- [x] **Verdict Card**: Neon-bordered container with the AI summary.
- [x] **Sentiment Input**: High-tech star slider and comment field.

### 3. The Vault Analytics (NEW)
- [x] **Weekly Average Grade**: Large display with colored grading.
- [x] **Grade Distribution**: Bar chart (A-F).
- [x] **Health Trends**: `fl_chart` line graph showing 7-day trajectory.

---

## 🔧 Tier 3: STABILITY & COMPLIANCE (Non-Negotiable)

- [ ] **Fix Android Signing** (Generate Keystore).
- [ ] **Fix iOS Signing** (Certificates).
- [ ] **Firebase Configuration** (Connect App Store/Play Store IDs).
- [ ] **Privacy Policy Hosting** (Required for AI features).

---

## 📅 Pivot Sprint Timeline

### Week 1: The Brain (DONE)
- [x] Refactor Entities & Hive Models.
- [x] Implement Health Grading Logic.
- [x] Migrate legacy `MealLog` data to `SavedMeal`.

### Week 2: The Face (DONE)
- [x] Build Discovery Hub UI Components (Glassmorphism library).
- [x] Implement AI Verdict Detail Page.
- [x] Integrated Sentiment Scoring.

### Week 3: The Insights (DONE)
- [x] Implement "The Vault" Analytics Dashboard.
- [x] Add 7-day Health Trend visualizations.

---

## 📊 Progress Tracker

| Category | Tasks | Status |
|----------|-------|--------|
| **Data Layer** | 4 | 100% |
| **Logic/AI** | 3 | 100% |
| **UI/UX** | 9 | 100% |
| **Production** | 4 | 0% |

---

**Next Immediate Action**: Resolve signing and deployment configurations for production readiness.
