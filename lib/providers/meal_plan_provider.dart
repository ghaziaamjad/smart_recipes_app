// lib/providers/meal_plan_provider.dart
import 'package:flutter/foundation.dart';
import '../models/nutrition_model.dart';
import '../services/local_storage_service.dart';

class MealPlanProvider extends ChangeNotifier {
  final LocalStorageService _storage = LocalStorageService();

  List<MealPlan> _mealPlans = [];

  List<MealPlan> get mealPlans => _mealPlans;

  final List<String> days = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];
  final List<String> mealTypes = ['Breakfast', 'Lunch', 'Dinner'];

  Map<String, Map<String, MealPlan?>> get weeklyPlan {
    final Map<String, Map<String, MealPlan?>> plan = {};
    for (final day in days) {
      plan[day] = {};
      for (final type in mealTypes) {
        plan[day]![type] = _mealPlans
            .where((m) => m.day == day && m.mealType == type)
            .cast<MealPlan?>()
            .firstOrNull;
      }
    }
    return plan;
  }

  Future<void> loadMealPlans() async {
    _mealPlans = await _storage.getMealPlans();
    notifyListeners();
  }

  Future<void> addToMealPlan({
    required String day,
    required String mealType,
    required int recipeId,
    required String recipeTitle,
  }) async {
    // Remove existing meal for that slot
    await _storage.removeMealPlan(day, mealType);
    _mealPlans.removeWhere((m) => m.day == day && m.mealType == mealType);

    final plan = MealPlan(
      day: day,
      recipeId: recipeId,
      recipeTitle: recipeTitle,
      mealType: mealType,
    );
    await _storage.addMealPlan(plan);
    _mealPlans.add(plan);
    notifyListeners();
  }

  Future<void> removeMeal(String day, String mealType) async {
    await _storage.removeMealPlan(day, mealType);
    _mealPlans.removeWhere((m) => m.day == day && m.mealType == mealType);
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _storage.clearMealPlans();
    _mealPlans = [];
    notifyListeners();
  }
}
