# 🏗️ Architecture & Concepts - Discovery Hub Refactor

**Last Updated:** October 26, 2023
**Architecture Pattern:** Clean Architecture + BLoC Pattern + SOLID Principles

---

## 📊 High-Level Discovery Architecture - 2.0.0

The app has successfully transitioned from a **passive tracker** to an **active curation platform**.

```
┌─────────────────────────────────────────────────────────────┐
│                    DISCOVERY UI LAYER                        │
│ (Discovery Hub, The Vault, AI Verdicts, Analytics)           │
├─────────────────────────────────────────────────────────────┤
│                     INTELLIGENCE LAYER                       │
│ (Health Grading, AI Synthesis, Vault Analytics)              │
├─────────────────────────────────────────────────────────────┤
│                     DATA & PERSISTENCE                        │
│ (Hive: SavedMeals, SavedRestaurants, UserProfile)            │
└─────────────────────────────────────────────────────────────┘
```

---

## 💎 SOLID Principle Implementation

### 1. Single Responsibility Principle (SRP)
- **`HealthGradingService`**: Responsible *only* for interpreting raw macros into a "Health Grade" based on user goals.
- **`DiscoveryCubit`**: Manages the state of the Discovery Hub and calculates Vault Analytics.
- **`ScannerCubit`**: Focuses strictly on OCR and raw data extraction with AI Verdict integration.

### 2. Open-Closed Principle (OCP)
- UI components (like `KMGradeBadge`) are designed to accept any `Gradeable` entity, allowing us to add new types of scannable items (like packaged snacks) without modifying existing badges.

### 3. Liskov Substitution Principle (LSP)
- All AI Analysis providers (Gemini, OpenAI, MiniMax, etc.) implement a common `IAIProvider` interface, ensuring they can be swapped without breaking the `NutritionRepository`.

### 4. Interface Segregation Principle (ISP)
- Instead of one massive `MenuRepository`, we split interfaces into `IMenuScanner`, `IMealCuration`, and `IRestaurantScoring`.

### 5. Dependency Inversion Principle (DIP)
- High-level Discovery logic depends on abstractions (Interfaces), not low-level Hive or API implementations. Injected via `GetIt`.

---

## 🤖 AI & Intelligence Concepts

### 1. The Health Grading Algorithm (A-F)
The app calculates a "Health Grade" using a proprietary formula:
- **Positive Factors**: Protein Density, Fiber-to-Carb ratio.
- **Negative Factors**: Sodium-per-calorie, Added Sugars, Saturated Fat.
- **Goal weighting**: If a user's goal is "Muscle Gain," protein carries more weight in the grade.

### 2. The "AI Verdict"
A synthesized, human-readable summary of why a meal is good or bad. 
*Example:* "High in healthy fats and protein, making it an excellent Keto choice, but contains 80% of your daily sodium."

### 3. Vault Analytics
A sophisticated analytics engine that processes the user's saved items to provide:
- **Weekly Average Grade**: A weighted average of health grades from the last 7 days.
- **Grade Distribution**: A breakdown of A-F grades across the collection.
- **Health Trends**: A 7-day trajectory score based on the daily average grade.

---

## 🧩 Modular Feature Structure

### 1. `features/discovery`
- **Focus**: The primary entry point. Orchestrates the "Top Meals", "Top Restaurants", and "Vault Analytics" views.
- **UI**: High-tech dashboard with toggles and horizontal carousels.

### 2. `features/menu_display`
- **Focus**: Detailed analysis of scanned items.
- **Entities**: `NutritionInfo`, `SavedMeal`, `SavedRestaurant`.
- **UI**: AI Verdict Detail page with sentiment input and macro radial charts.

### 3. `features/scanner`
- **Focus**: The "Magic" entry point. Handles OCR and initial AI processing.

---

## 🎨 Design Language: Obsidian Green Palette

### Elements:
- **Glassmorphism**: Transparent, blurred containers (`KMGlassCard`) for all UI elements.
- **Obsidian Green Palette**: 
  - **Mint (#00E5A3)**: The primary success/healthy color (Grade A).
  - **Amber (#F59E0B)**: The caution/neutral color (Grade C).
  - **Indigo (#6366F1)**: The primary accent and interactive color.
- **Micro-animations**: Pulsing "KMPulsingFAB" and animated grade indicators.
- **Analytics Charts**: `fl_chart` powered trend lines and distribution bars.

---

## 🔄 Pivot Data Flow

1. **Capture**: User scans menu → `ScannerCubit` extracts raw text.
2. **Analyze**: `ScannerCubit` (via AI) converts text to `NutritionInfo` + `HealthGrade` + `Verdict`.
3. **Curate**: User saves meal to **The Vault** with a custom score/comment.
4. **Aggregate**: `DiscoveryCubit` calculates the total "Health Density" of the restaurant and overall vault analytics.
5. **Discover**: Home screen re-ranks local options and displays weekly health trends.

---

**Next Implementation Step:** Resolve signing and deployment configurations for production readiness.
