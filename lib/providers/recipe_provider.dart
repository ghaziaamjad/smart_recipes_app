// lib/providers/recipe_provider.dart
import 'package:flutter/foundation.dart';
import '../models/recipe_model.dart';
import '../services/recipe_service.dart';
import '../services/local_storage_service.dart';

enum RecipeLoadState { idle, loading, loaded, error, offline }

class RecipeProvider extends ChangeNotifier {
  final RecipeService _apiService = RecipeService();
  final LocalStorageService _storage = LocalStorageService();

  // ─── State ───────────────────────────────────────────────────────────────────

  List<Recipe> _recipes = [];
  List<Recipe> _searchResults = [];
  List<Recipe> _favorites = [];
  Recipe? _selectedRecipe;
  RecipeLoadState _state = RecipeLoadState.idle;
  String _errorMessage = '';
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _isOffline = false;

  // ─── Getters ─────────────────────────────────────────────────────────────────

  List<Recipe> get recipes => _recipes;
  List<Recipe> get searchResults => _searchResults;
  List<Recipe> get favorites => _favorites;
  Recipe? get selectedRecipe => _selectedRecipe;
  RecipeLoadState get state => _state;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get isOffline => _isOffline;
  bool get isLoading => _state == RecipeLoadState.loading;

  final List<String> categories = [
    'All', 'Breakfast', 'Lunch', 'Dinner', 'Snack', 'Dessert', 'Salad'
  ];

  // ─── Actions ─────────────────────────────────────────────────────────────────

  Future<void> loadHomeRecipes() async {
    _state = RecipeLoadState.loading;
    notifyListeners();
    try {
      _recipes = await _apiService.getRandomRecipes(number: 12);
      await _storage.cacheRecipes(_recipes);
      _isOffline = false;
      _state = RecipeLoadState.loaded;
    } catch (e) {
      // Fallback to cached recipes (offline support)
      final cached = await _storage.getCachedRecipes();
      if (cached.isNotEmpty) {
        _recipes = cached;
        _isOffline = true;
        _state = RecipeLoadState.offline;
      } else {
        _errorMessage = 'No internet connection and no cached data.';
        _state = RecipeLoadState.error;
      }
    }
    notifyListeners();
  }

  Future<void> searchRecipes(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      _searchQuery = '';
      notifyListeners();
      return;
    }
    _searchQuery = query;
    _state = RecipeLoadState.loading;
    notifyListeners();
    try {
      _searchResults = await _apiService.searchRecipes(query);
      _state = RecipeLoadState.loaded;
    } catch (e) {
      // Offline: filter cached recipes
      final cached = await _storage.getCachedRecipes();
      _searchResults = cached
          .where((r) => r.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
      _isOffline = true;
      _state = RecipeLoadState.offline;
    }
    notifyListeners();
  }

  Future<void> selectRecipeById(int id) async {
    _state = RecipeLoadState.loading;
    notifyListeners();
    try {
      _selectedRecipe = await _apiService.getRecipeDetails(id);
      _state = RecipeLoadState.loaded;
    } catch (e) {
      // Check favorites/cache for offline
      final favMatch = _favorites.where((r) => r.id == id);
      if (favMatch.isNotEmpty) {
        _selectedRecipe = favMatch.first;
        _isOffline = true;
        _state = RecipeLoadState.offline;
      } else {
        _errorMessage = 'Could not load recipe details.';
        _state = RecipeLoadState.error;
      }
    }
    notifyListeners();
  }

  void selectRecipe(Recipe recipe) {
    _selectedRecipe = recipe;
    notifyListeners();
  }

  Future<void> filterByCategory(String category) async {
    _selectedCategory = category;
    if (category == 'All') {
      await loadHomeRecipes();
      return;
    }
    _state = RecipeLoadState.loading;
    notifyListeners();
    try {
      _recipes = await _apiService.getRecipesByCategory(category);
      _state = RecipeLoadState.loaded;
    } catch (e) {
      final cached = await _storage.getCachedRecipes();
      _recipes = cached
          .where((r) => r.category.toLowerCase() == category.toLowerCase())
          .toList();
      _isOffline = true;
      _state = RecipeLoadState.offline;
    }
    notifyListeners();
  }

  // ─── Favorites ───────────────────────────────────────────────────────────────

  Future<void> loadFavorites() async {
    _favorites = await _storage.getFavorites();
    notifyListeners();
  }

  Future<void> toggleFavorite(Recipe recipe) async {
    final alreadyFav = _favorites.any((r) => r.id == recipe.id);
    if (alreadyFav) {
      await _storage.removeFavorite(recipe.id);
      _favorites.removeWhere((r) => r.id == recipe.id);
      recipe.isFavorite = false;
    } else {
      await _storage.addFavorite(recipe);
      recipe.isFavorite = true;
      _favorites.add(recipe);
    }
    notifyListeners();
  }

  bool isFavorite(int recipeId) => _favorites.any((r) => r.id == recipeId);
}
