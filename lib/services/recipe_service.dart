// lib/services/recipe_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe_model.dart';
import '../models/nutrition_model.dart';

class RecipeService {
  // Using Spoonacular API (free tier)
  // Students should register at https://spoonacular.com/food-api and get their own key
  static const String _apiKey = 'YOUR_SPOONACULAR_API_KEY';
  static const String _baseUrl = 'https://api.spoonacular.com';

  // ─── API 1: Recipe API ───────────────────────────────────────────────────────

  /// Search recipes by query string
  Future<List<Recipe>> searchRecipes(String query, {int number = 20}) async {
    final uri = Uri.parse('$_baseUrl/recipes/complexSearch').replace(
      queryParameters: {
        'query': query,
        'number': number.toString(),
        'addRecipeInformation': 'true',
        'fillIngredients': 'true',
        'apiKey': _apiKey,
      },
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final results = data['results'] as List? ?? [];
      return results.map((r) => Recipe.fromJson(r)).toList();
    }
    throw Exception('Failed to search recipes: ${response.statusCode}');
  }

  /// Get recipes by category (cuisine or meal type)
  Future<List<Recipe>> getRecipesByCategory(String category,
      {int number = 20}) async {
    final uri = Uri.parse('$_baseUrl/recipes/complexSearch').replace(
      queryParameters: {
        'type': category.toLowerCase(),
        'number': number.toString(),
        'addRecipeInformation': 'true',
        'fillIngredients': 'true',
        'apiKey': _apiKey,
      },
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final results = data['results'] as List? ?? [];
      return results.map((r) => Recipe.fromJson(r)).toList();
    }
    throw Exception('Failed to get recipes by category: ${response.statusCode}');
  }

  /// Get detailed recipe information by ID
  Future<Recipe> getRecipeDetails(int id) async {
    final uri = Uri.parse('$_baseUrl/recipes/$id/information').replace(
      queryParameters: {
        'includeNutrition': 'false',
        'apiKey': _apiKey,
      },
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      return Recipe.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to get recipe details: ${response.statusCode}');
  }

  /// Get random recipes for home feed
  Future<List<Recipe>> getRandomRecipes({int number = 10}) async {
    final uri = Uri.parse('$_baseUrl/recipes/random').replace(
      queryParameters: {
        'number': number.toString(),
        'apiKey': _apiKey,
      },
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final recipes = data['recipes'] as List? ?? [];
      return recipes.map((r) => Recipe.fromJson(r)).toList();
    }
    throw Exception('Failed to get random recipes: ${response.statusCode}');
  }

  // ─── API 2: Nutrition API ────────────────────────────────────────────────────

  /// Fetch nutritional info for a specific recipe
  Future<NutritionInfo> getNutritionInfo(int recipeId) async {
    final uri =
        Uri.parse('$_baseUrl/recipes/$recipeId/nutritionWidget.json').replace(
      queryParameters: {'apiKey': _apiKey},
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      return NutritionInfo.fromJson(jsonDecode(response.body), recipeId);
    }
    throw Exception('Failed to get nutrition info: ${response.statusCode}');
  }

  /// Analyze custom nutrition (by ingredient text)
  Future<NutritionInfo> analyzeNutrition(
      String ingredientList, int fakeId) async {
    final uri = Uri.parse('$_baseUrl/recipes/parseIngredients').replace(
      queryParameters: {'apiKey': _apiKey},
    );

    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {'ingredientList': ingredientList, 'servings': '1'},
    );

    if (response.statusCode == 200) {
      // Build a synthetic nutrition object from parsed ingredients
      final data = jsonDecode(response.body) as List;
      double cal = 0, prot = 0, carb = 0, fat = 0;
      for (final item in data) {
        final nutrients = item['nutrition']?['nutrients'] as List? ?? [];
        for (final n in nutrients) {
          switch (n['name']) {
            case 'Calories':
              cal += (n['amount'] ?? 0).toDouble();
              break;
            case 'Protein':
              prot += (n['amount'] ?? 0).toDouble();
              break;
            case 'Carbohydrates':
              carb += (n['amount'] ?? 0).toDouble();
              break;
            case 'Fat':
              fat += (n['amount'] ?? 0).toDouble();
              break;
          }
        }
      }
      return NutritionInfo(
        recipeId: fakeId,
        calories: cal,
        protein: prot,
        carbohydrates: carb,
        fat: fat,
        fiber: 0,
        sugar: 0,
        sodium: 0,
      );
    }
    throw Exception('Failed to analyze nutrition: ${response.statusCode}');
  }
}
