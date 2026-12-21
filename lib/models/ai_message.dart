import 'food_entry.dart';
import 'micronutrients.dart';

class SuggestedFoodOption {
  final String name;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double grams;
  final String emoji;
  final MealType suggestedMeal;
  final Micronutrients micronutrients;

  SuggestedFoodOption({
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.grams = 100,
    this.emoji = '🍽️',
    this.suggestedMeal = MealType.snacks,
    this.micronutrients = const Micronutrients(),
  });

  static double _parseDouble(dynamic value, [double fallback = 0.0]) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim()) ?? fallback;
    return fallback;
  }

  factory SuggestedFoodOption.fromJson(Map<String, dynamic> json) {
    return SuggestedFoodOption(
      name: json['name'] as String? ?? 'Identified Food',
      calories: _parseDouble(json['calories']),
      protein: _parseDouble(json['protein']),
      carbs: _parseDouble(json['carbs']),
      fat: _parseDouble(json['fat']),
      grams: _parseDouble(json['grams'] ?? json['portion'], 100.0),
      emoji: json['emoji'] as String? ?? '🍽️',
      suggestedMeal: MealTypeExtension.fromString(json['mealType'] as String? ?? 'lunch'),
      micronutrients: Micronutrients.fromJson(
        json['micronutrients'] is Map<String, dynamic>
            ? json['micronutrients'] as Map<String, dynamic>
            : null,
      ),
    );
  }
}

class AIMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? imagePath;
  final List<SuggestedFoodOption>? foodOptions;

  AIMessage({
    required this.id,
    required this.text,
    required this.isUser,
    DateTime? timestamp,
    this.imagePath,
    this.foodOptions,
  }) : timestamp = timestamp ?? DateTime.now();
}
