// lib/services/local_storage_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recipe_model.dart';
import '../models/nutrition_model.dart';

class LocalStorageService {
  static const String _favoritesKey = 'favorites';
  static const String _mealPlanKey = 'meal_plan';
  static const String _cachedRecipesKey = 'cached_recipes';
  static const String _cachedNutritionKey = 'cached_nutrition';

  // ─── Favorites ───────────────────────────────────────────────────────────────

  Future<List<Recipe>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_favoritesKey);
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list.map((r) => Recipe.fromJson(r)).toList();
  }

  Future<void> addFavorite(Recipe recipe) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await getFavorites();
    if (!favorites.any((r) => r.id == recipe.id)) {
      recipe.isFavorite = true;
      favorites.add(recipe);
      await prefs.setString(
          _favoritesKey, jsonEncode(favorites.map((r) => r.toJson()).toList()));
    }
  }

  Future<void> removeFavorite(int recipeId) async {
    final prefs = await SharedPreferences.getInstance();
    var favorites = await getFavorites();
    favorites.removeWhere((r) => r.id == recipeId);
    await prefs.setString(
        _favoritesKey, jsonEncode(favorites.map((r) => r.toJson()).toList()));
  }

  Future<bool> isFavorite(int recipeId) async {
    final favorites = await getFavorites();
    return favorites.any((r) => r.id == recipeId);
  }

  // ─── Meal Plans ──────────────────────────────────────────────────────────────

  Future<List<MealPlan>> getMealPlans() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_mealPlanKey);
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list.map((m) => MealPlan.fromJson(m)).toList();
  }

  Future<void> addMealPlan(MealPlan mealPlan) async {
    final prefs = await SharedPreferences.getInstance();
    final plans = await getMealPlans();
    plans.add(mealPlan);
    await prefs.setString(
        _mealPlanKey, jsonEncode(plans.map((p) => p.toJson()).toList()));
  }

  Future<void> removeMealPlan(String day, String mealType) async {
    final prefs = await SharedPreferences.getInstance();
    var plans = await getMealPlans();
    plans.removeWhere((p) => p.day == day && p.mealType == mealType);
    await prefs.setString(
        _mealPlanKey, jsonEncode(plans.map((p) => p.toJson()).toList()));
  }

  Future<void> clearMealPlans() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_mealPlanKey);
  }

  // ─── Offline Cache ───────────────────────────────────────────────────────────

  Future<void> cacheRecipes(List<Recipe> recipes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _cachedRecipesKey,
        jsonEncode(recipes.map((r) => r.toJson()).toList()));
  }

  Future<List<Recipe>> getCachedRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_cachedRecipesKey);
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list.map((r) => Recipe.fromJson(r)).toList();
  }

  Future<void> cacheNutrition(Map<String, dynamic> info, int recipeId) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_cachedNutritionKey);
    Map<String, dynamic> cache =
        data != null ? jsonDecode(data) as Map<String, dynamic> : {};
    cache[recipeId.toString()] = info;
    await prefs.setString(_cachedNutritionKey, jsonEncode(cache));
  }

  Future<Map<String, dynamic>?> getCachedNutritionRaw(int recipeId) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_cachedNutritionKey);
    if (data == null) return null;
    final cache = jsonDecode(data) as Map<String, dynamic>;
    return cache[recipeId.toString()] as Map<String, dynamic>?;
  }
}
