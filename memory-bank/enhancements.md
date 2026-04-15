# 🚀 Enhancement Plan - Discovery Hub Pivot

**Last Updated:** October 26, 2023
**Focus:** AI Curation, Health Intelligence, and Modern UI - COMPLETE

---

## 🎨 Tier 1: Core Discovery Experience (MVP Pivot) - COMPLETE

### 1. AI "Verdict" & Intelligence
*   **AIVerdictEngine**: Implemented a prompt-engineering layer for MiniMax to return structured JSON with:
    *   `healthGrade`: A-F grade based on the user's focus.
    *   `verdict`: A one-sentence summary (e.g., "Protein-packed, but high sodium").
    *   `tags`: `["Keto", "High Protein", "Hidden Sugar"]`.
*   **Goal-Aware Grading**: The grade changes based on the user's `healthFocus` (e.g., a burger is 'D' for Weight Loss but 'B' for Bulking).

### 2. The "Discovery Hub" Home
*   **Magic Scan FAB**: A prominent, pulsing center button for the scanner.
*   **Dual-Feed Toggle**: A high-tech sliding switch between "Best Meals" and "Top Restaurants."
*   **Smart Carousels**:
    *   *AI Picks Near You*: Highest-graded meals from recent scans.
    *   *User Hall of Fame*: Top-rated meals by the user.

### 3. Sentiment & Scoring
*   **User Curation**: Ability to "Save to Vault," add a 1-5 star rating, and write a quick comment.
*   **Aggregated Restaurant Health**: A restaurant's score is the average grade of all its scanned/saved meals.

---

## 💎 Tier 2: Hi-Tech & Modern Elements - COMPLETE

### 1. Glassmorphic UI Library
*   Transparent, blurred containers (`KMGlassCard`) for all nutrition cards.
*   Neon glow borders (Emerald/Amber/Ruby) that reflect the `healthGrade`.

### 2. Macro Radial Charts (3D Style)
*   Replaced flat charts with gradient-filled 3D radial charts using `fl_chart`.
*   Interactive tooltips that show "Goal Impact" (e.g., "This meal fulfills 45% of your daily protein").

### 3. Vault Analytics Dashboard
*   `fl_chart` powered 7-day health trends and distribution.
*   Weekly average grade calculation and trajectory scoring.

---

## 🚀 Tier 3: Production Readiness (Upcoming)

### 1. Store Compliance
*   **Signing**: Configure release keystores and certificates.
*   **Legal**: Finalize and host Privacy Policy.

### 2. Infrastructure
*   **Firebase**: Full integration for App Store/Play Store tracking.

---

## 🛠️ Implementation Summary

1.  **AI Prompt**: Modified to include `healthGrade`, `verdict`, and `tags`.
2.  **HealthFocus**: Added `healthFocus` to the `UserProfile` entity.
3.  **Grade Badge**: Created `KMGradeBadge` widget with high-tech styling.
4.  **Glassmorphic Card**: Created `KMGlassCard` wrapper for the Discovery Feed.
5.  **Vault Analytics**: Implemented `DiscoveryCubit` for health trend calculations.
