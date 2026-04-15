# 🚀 Strategic Roadmap - Discovery Hub Pivot

**Last Updated:** October 26, 2023
**Phase:** 2.0.0 Architecture Complete (Transitioning to Production)

---

## 🗺️ Roadmap Overview

```
Phase 1: The Brain (Oct 2023) ✅ DONE
├─ Refactor Nutrition Entities (Grades, Verdicts)
├─ Implement Health Grading Algorithm
└─ Goal-Aware AI Logic

Phase 2: The Vault (Oct 2023) ✅ DONE
├─ Saved Meals & Scoring UI
├─ Restaurant Hub Aggregation
└─ Sentiment Analysis (Comments/Stars)

Phase 3: The Discovery (Oct 2023) ✅ DONE
├─ Glassmorphic Home Dashboard
├─ AI "Best Picks" Carousels
└─ Vault Analytics (Trends/Distribution)

Phase 4: Production Readiness (Nov 2023) ⏳ PLANNED
├─ Android/iOS Signing
├─ Firebase Configuration
└─ Privacy Policy & App Store Assets
```

---

## 🎯 Phase 1: AI Intelligence (The Brain) - COMPLETE

### 1. Health Grading System
*   **Formula**: Balanced weighting of Protein Density vs. Sodium/Sugar/Sat-Fat.
*   **Dynamic Scaling**: Grades (A-F) adjust based on `UserProfile.healthFocus`.
*   **Implementation**: Logic resides in `Domain/Services` to ensure pure business logic.

### 2. AI Verdict Synthesis
*   **Goal**: Move from raw data to human-readable insights.
*   **Output**: 1-sentence summary + `["Keto", "High Protein"]` tags.

---

## 🎨 Phase 2: User Curation (The Vault) - COMPLETE

### 1. Meals Vault
*   **Feature**: Users save scanned meals to a personal "Vault."
*   **Sentiment**: Add 1-5 star ratings and textual comments.
*   **Impact**: These ratings influence the "Discovery Feed" for other local scans.

### 2. Restaurants Hub
*   **Feature**: Group saved meals by restaurant.
*   **Metric**: "Average Menu Health Grade."
*   **UI**: Map view + Health Scorecards for local eateries.

---

## 💎 Phase 3: Modern UI (The Discovery) - COMPLETE

### 1. Hi-Tech Home Dashboard
*   **Design**: Dark mode, Glassmorphism, Neon Emerald/Amber accents (Obsidian Green Palette).
*   **Magic Button**: Floating, pulsing scanner entry.
*   **Toggles**: Seamlessly switch between "Top Rated Meals" and "Healthy Restaurants."

### 2. Vault Analytics
*   **Visualization**: `fl_chart` powered 7-day health trends and distribution.
*   **Insights**: Weekly average grade calculation and trajectory scoring.

---

## 🚀 Phase 4: Production Readiness (Upcoming)

### 1. Store Compliance
*   **Signing**: Configure release keystores and certificates.
*   **Legal**: Finalize and host Privacy Policy.

### 2. Infrastructure
*   **Firebase**: Full integration for App Store/Play Store tracking.

---

## 📊 Success Metrics (Post-Pivot)
- **Engagement**: Increase in "Saves to Vault" vs. simple scans.
- **Retention**: Users returning to check their "Hall of Fame" meals.
- **Sentiment**: Number of user-generated comments/ratings per scan.

---

**Next Immediate Action**: Resolve signing and deployment configurations for production readiness.
