# 🚀 Quick Reference - Discovery Hub Pivot

**Last Updated:** October 26, 2023
**Focus:** 2.0.0 Architecture & Hi-Tech UI - COMPLETE

---

## 📚 Pivot Documentation Index

| File | Purpose | Key Content |
|------|---------|-------------|
| **[index.md](./index.md)** | Strategic Hub | Pivot goals, status, and Tier 1 features. |
| **[todo-checklist.md](./todo-checklist.md)** | Execution Plan | Refactor roadmap: Entities -> Logic -> UI. |
| **[concepts-and-architecture.md](./concepts-and-architecture.md)** | SOLID Design | Intelligence layer, Grading logic, Glassmorphism. |
| **[enhancements.md](./enhancements.md)** | Future Vision | AR-Lite, Price-to-Protein, Voice reviews. |
| **[implementations.md](./implementations.md)** | Build Status | Refactor progress (Domain, Data, UI). |

---

## ⚡ The Pivot Workflow (Mental Model) - COMPLETE

1.  **AI Scan**: Camera -> Raw Text -> **AI Verdict Service**.
2.  **Health Grade**: Raw Macros + `healthFocus` -> **A-F Grade**.
3.  **Discovery Hub**: User sees "Top Meals" and "Top Restaurants."
4.  **The Vault**: User saves/rates meals -> Influences local restaurant scores.
5.  **Analytics**: Vault items -> **Health Trends & Distribution**.

---

## 🔍 Code Shortcuts (New Structure)

### Entities & Logic
*   `lib/features/menu_display/domain/entities/nutrition_info.dart`: (Includes `healthGrade`, `aiVerdict`, `tags`).
*   `lib/features/discovery/domain/entities/saved_meal.dart`: (The curation unit).
*   `lib/features/discovery/domain/entities/saved_restaurant.dart`: (Aggregated scores).
*   `lib/features/discovery/presentation/bloc/discovery_cubit.dart`: (Vault Analytics logic).

### UI & Components
*   `lib/core/common_widgets/hitech/`: (Glassmorphic components: `KMGlassCard`, `KMGradeBadge`).
*   `lib/features/home/presentation/pages/enhanced_home_page.dart`: (Discovery Hub entry point).
*   `lib/features/discovery/presentation/pages/the_vault_page.dart`: (Analytics & Collections hub).

---

## 🎯 Next Immediate Milestones

1.  **Production Signing**: Configure release keystores and certificates.
2.  **Firebase Connect**: Finalize platform-specific Firebase configuration.
3.  **App Store Assets**: Prepare metadata and screenshots.

---

## 🎨 Design Colors (Obsidian Green Palette)
*   🟢 **Mint (#00E5A3)**: Healthy (Grade A)
*   🟡 **Amber (#F59E0B)**: Caution (Grade C)
*   🟣 **Indigo (#6366F1)**: Primary Accent
*   💎 **Glass**: Transparent blurred backgrounds (`KMGlassCard`).

---

**📍 You are here: Strategic Reference**  
**Next Step:** See [todo-checklist.md](./todo-checklist.md) for the production setup tasks.
