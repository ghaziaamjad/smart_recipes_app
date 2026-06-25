// lib/providers/nutrition_provider.dart
import 'package:flutter/foundation.dart';
import '../models/nutrition_model.dart';
import '../services/recipe_service.dart';

enum NutritionLoadState { idle, loading, loaded, error }

class NutritionProvider extends ChangeNotifier {
  final RecipeService _apiService = RecipeService();

  final Map<int, NutritionInfo> _nutritionCache = {};
  NutritionInfo? _current;
  NutritionLoadState _state = NutritionLoadState.idle;
  String _errorMessage = '';

  NutritionInfo? get current => _current;
  NutritionLoadState get state => _state;
  String get errorMessage => _errorMessage;
  bool get isLoading => _state == NutritionLoadState.loading;

  Future<void> fetchNutrition(int recipeId) async {
    // Return from memory cache if available
    if (_nutritionCache.containsKey(recipeId)) {
      _current = _nutritionCache[recipeId];
      _state = NutritionLoadState.loaded;
      notifyListeners();
      return;
    }

    _state = NutritionLoadState.loading;
    _current = null;
    notifyListeners();

    try {
      final info = await _apiService.getNutritionInfo(recipeId);
      _nutritionCache[recipeId] = info;
      _current = info;
      _state = NutritionLoadState.loaded;
    } catch (e) {
      _errorMessage = 'Could not load nutritional data.';
      _state = NutritionLoadState.error;
    }
    notifyListeners();
  }

  void clear() {
    _current = null;
    _state = NutritionLoadState.idle;
    notifyListeners();
  }
}
