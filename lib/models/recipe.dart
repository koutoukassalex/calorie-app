import 'micronutrients.dart';

class RecipeIngredient {
  final String name;
  final double grams;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final String emoji;
  final Micronutrients micronutrients;

  const RecipeIngredient({
    required this.name,
    required this.grams,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.emoji = '🍽️',
    this.micronutrients = const Micronutrients(),
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'grams': grams,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'emoji': emoji,
      if (!micronutrients.isEmpty) 'micronutrients': micronutrients.toJson(),
    };
  }

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      name: json['name'] as String? ?? 'Ingredient',
      grams: (json['grams'] as num?)?.toDouble() ?? 100.0,
      calories: (json['calories'] as num?)?.toDouble() ?? 0.0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0.0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0.0,
      fat: (json['fat'] as num?)?.toDouble() ?? 0.0,
      emoji: json['emoji'] as String? ?? '🍽️',
      micronutrients: Micronutrients.fromJson(
        json['micronutrients'] as Map<String, dynamic>?,
      ),
    );
  }
}

class Recipe {
  final String id;
  final String name;
  final String emoji;
  final int servings;
  final List<RecipeIngredient> ingredients;

  const Recipe({
    required this.id,
    required this.name,
    this.emoji = '🍲',
    this.servings = 1,
    required this.ingredients,
  });

  int get safeServings => servings > 0 ? servings : 1;

  double get totalCalories =>
      ingredients.fold(0.0, (sum, i) => sum + i.calories);
  double get totalProtein =>
      ingredients.fold(0.0, (sum, i) => sum + i.protein);
  double get totalCarbs =>
      ingredients.fold(0.0, (sum, i) => sum + i.carbs);
  double get totalFat =>
      ingredients.fold(0.0, (sum, i) => sum + i.fat);
  double get totalGrams =>
      ingredients.fold(0.0, (sum, i) => sum + i.grams);

  Micronutrients get totalMicronutrients => ingredients.fold(
        const Micronutrients(),
        (sum, i) => sum + i.micronutrients,
      );

  double caloriesForServings(double count) =>
      (totalCalories / safeServings) * count;
  double proteinForServings(double count) =>
      (totalProtein / safeServings) * count;
  double carbsForServings(double count) =>
      (totalCarbs / safeServings) * count;
  double fatForServings(double count) =>
      (totalFat / safeServings) * count;
  double gramsForServings(double count) =>
      (totalGrams / safeServings) * count;
  Micronutrients micronutrientsForServings(double count) =>
      totalMicronutrients.scale(count / safeServings);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'emoji': emoji,
      'servings': safeServings,
      'ingredients': ingredients.map((i) => i.toJson()).toList(),
    };
  }

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Custom Recipe',
      emoji: json['emoji'] as String? ?? '🍲',
      servings: (json['servings'] as num?)?.toInt() ?? 1,
      ingredients: (json['ingredients'] as List<dynamic>?)
              ?.map((i) => RecipeIngredient.fromJson(i as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
