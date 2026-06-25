// lib/models/recipe_model.dart

class Recipe {
  final int id;
  final String title;
  final String image;
  final int readyInMinutes;
  final int servings;
  final String summary;
  final List<Ingredient> ingredients;
  final String category;
  bool isFavorite;

  Recipe({
    required this.id,
    required this.title,
    required this.image,
    required this.readyInMinutes,
    required this.servings,
    required this.summary,
    required this.ingredients,
    required this.category,
    this.isFavorite = false,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    List<Ingredient> ingredientList = [];
    if (json['extendedIngredients'] != null) {
      ingredientList = (json['extendedIngredients'] as List)
          .map((i) => Ingredient.fromJson(i))
          .toList();
    }

    // Derive category from dishTypes
    String category = 'General';
    if (json['dishTypes'] != null && (json['dishTypes'] as List).isNotEmpty) {
      category = (json['dishTypes'] as List).first.toString();
      category = category[0].toUpperCase() + category.substring(1);
    }

    return Recipe(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Unknown Recipe',
      image: json['image'] ?? '',
      readyInMinutes: json['readyInMinutes'] ?? 0,
      servings: json['servings'] ?? 1,
      summary: _stripHtml(json['summary'] ?? ''),
      ingredients: ingredientList,
      category: category,
    );
  }

  static String _stripHtml(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'image': image,
        'readyInMinutes': readyInMinutes,
        'servings': servings,
        'summary': summary,
        'extendedIngredients': ingredients.map((i) => i.toJson()).toList(),
        'dishTypes': [category.toLowerCase()],
        'isFavorite': isFavorite,
      };
}

class Ingredient {
  final String name;
  final double amount;
  final String unit;
  final String image;

  Ingredient({
    required this.name,
    required this.amount,
    required this.unit,
    required this.image,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
        name: json['name'] ?? '',
        amount: (json['amount'] ?? 0).toDouble(),
        unit: json['unit'] ?? '',
        image: json['image'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'amount': amount,
        'unit': unit,
        'image': image,
      };
}
