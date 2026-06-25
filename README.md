# Smart Recipe Finder & Meal Planner
### CS-473 | Mobile Application Development 2 | Final Lab Sessional (Spring 2026)

---

## Project Overview

A Flutter application that allows users to **discover recipes**, **organize meal plans**, **manage favorites**, and **analyze nutritional information** — all powered by two real REST APIs and using **Provider** for state management.

---

## Architecture

```
lib/
├── main.dart                    # App entry + MultiProvider setup
├── models/
│   ├── recipe_model.dart        # Recipe & Ingredient data classes
│   └── nutrition_model.dart     # NutritionInfo & MealPlan data classes
├── providers/                   # ★ Provider (State Management)
│   ├── recipe_provider.dart     # Recipe search, filter, favorites state
│   ├── nutrition_provider.dart  # Nutrition API state
│   └── meal_plan_provider.dart  # Weekly meal plan state + local storage
├── services/
│   ├── recipe_service.dart      # API 1 (Recipe) + API 2 (Nutrition) calls
│   └── local_storage_service.dart # shared_preferences for offline/favorites
├── screens/
│   ├── home_screen.dart         # Discover tab + BottomNavigationBar
│   ├── recipe_detail_screen.dart # Detail view with tabs + meal plan dialog
│   ├── search_screen.dart       # Search with real-time query
│   ├── favorites_screen.dart    # Saved favorites grid
│   └── meal_plan_screen.dart    # Weekly planner view
└── widgets/
    ├── recipe_card.dart         # Reusable card with favorite toggle
    ├── category_chip.dart       # Filter chips
    ├── shimmer_loading.dart     # Loading skeleton
    └── nutrition_chart.dart     # Macro cards + progress bars
```

---

## API Integration

### API 1 – Recipe API (Spoonacular)
Fetches: **Recipe Name**, **Ingredients**, **Cooking Time**, **Recipe Image**, **Recipe Category**

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/recipes/random` | Home feed |
| GET | `/recipes/complexSearch` | Search & category filter |
| GET | `/recipes/{id}/information` | Full recipe details |

### API 2 – Nutrition API (Spoonacular)
Fetches: **Calories**, **Protein**, **Carbohydrates**, **Fat**, **Fiber**, **Sugar**, **Sodium**

| Method | Endpoint | Purpose |
|--------|----------|---------|
| GET | `/recipes/{id}/nutritionWidget.json` | Per-recipe nutrition |

> **Setup:** Register for a free API key at [https://spoonacular.com/food-api](https://spoonacular.com/food-api) and replace `YOUR_SPOONACULAR_API_KEY` in `lib/services/recipe_service.dart`.

---

## Provider State Management

Three `ChangeNotifier` providers registered in `MultiProvider` in `main.dart`:

| Provider | Responsibility |
|----------|---------------|
| `RecipeProvider` | Home feed, search, category filter, favorites toggle, offline fallback |
| `NutritionProvider` | Fetches and caches nutrition per recipe |
| `MealPlanProvider` | Weekly meal plan CRUD, persisted via shared_preferences |

Widgets consume state via `Consumer<T>` or `context.read<T>()` / `context.watch<T>()`.

---

## Functional Requirements

| # | Feature | Status |
|---|---------|--------|
| 1 | Recipe discovery (home feed) | ✅ |
| 2 | Search recipes by keyword | ✅ |
| 3 | Filter by category | ✅ |
| 4 | Detailed recipe view (ingredients, summary) | ✅ |
| 5 | Add/remove favorites (local storage) | ✅ |
| 6 | Weekly meal planner (add/remove/clear) | ✅ |
| 7 | Nutritional information view | ✅ |
| 8 | Offline support (cached recipes) | ✅ |
| 9 | Shimmer loading effect | ✅ |
| 10 | Real-time UI updates via Provider | ✅ |

---

## How to Run

```bash
# 1. Install dependencies
flutter pub get

# 2. Add your Spoonacular API key in:
#    lib/services/recipe_service.dart → _apiKey

# 3. Run
flutter run
```

**Minimum SDK:** Flutter 3.x, Dart 3.x  
**Tested on:** Android & iOS

---

## Dependencies

| Package | Purpose |
|---------|---------|
| `provider ^6.1.1` | State management |
| `http ^1.1.0` | REST API calls |
| `shared_preferences ^2.2.2` | Local storage (favorites, meal plan, cache) |
| `cached_network_image ^3.3.0` | Efficient image loading |
| `shimmer ^3.0.0` | Loading skeleton UI |
| `connectivity_plus ^5.0.2` | Offline detection |

---

*Submitted for CS-473 Final Lab Sessional, Spring 2026*
