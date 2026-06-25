// lib/models/nutrition_model.dart

class NutritionInfo {
  final int recipeId;
  final double calories;
  final double protein;
  final double carbohydrates;
  final double fat;
  final double fiber;
  final double sugar;
  final double sodium;

  NutritionInfo({
    required this.recipeId,
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
    required this.fiber,
    required this.sugar,
    required this.sodium,
  });

  factory NutritionInfo.fromJson(Map<String, dynamic> json, int recipeId) {
    double _get(List nutrients, String name) {
      try {
        final n = (nutrients as List).firstWhere(
          (n) => n['name'] == name,
          orElse: () => {'amount': 0.0},
        );
        return (n['amount'] ?? 0).toDouble();
      } catch (_) {
        return 0.0;
      }
    }

    final nutrients = json['nutrients'] ?? [];
    return NutritionInfo(
      recipeId: recipeId,
      calories: _get(nutrients, 'Calories'),
      protein: _get(nutrients, 'Protein'),
      carbohydrates: _get(nutrients, 'Carbohydrates'),
      fat: _get(nutrients, 'Fat'),
      fiber: _get(nutrients, 'Fiber'),
      sugar: _get(nutrients, 'Sugar'),
      sodium: _get(nutrients, 'Sodium'),
    );
  }

  Map<String, dynamic> toJson() => {
        'recipeId': recipeId,
        'calories': calories,
        'protein': protein,
        'carbohydrates': carbohydrates,
        'fat': fat,
        'fiber': fiber,
        'sugar': sugar,
        'sodium': sodium,
      };
}

class MealPlan {
  final String day;
  final int recipeId;
  final String recipeTitle;
  final String mealType; // breakfast, lunch, dinner

  MealPlan({
    required this.day,
    required this.recipeId,
    required this.recipeTitle,
    required this.mealType,
  });

  Map<String, dynamic> toJson() => {
        'day': day,
        'recipeId': recipeId,
        'recipeTitle': recipeTitle,
        'mealType': mealType,
      };

  factory MealPlan.fromJson(Map<String, dynamic> json) => MealPlan(
        day: json['day'],
        recipeId: json['recipeId'],
        recipeTitle: json['recipeTitle'],
        mealType: json['mealType'],
      );
}
