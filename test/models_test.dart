import 'package:flutter_test/flutter_test.dart';
import 'package:caltrack_mobile/models/ai_message.dart';
import 'package:caltrack_mobile/models/daily_log.dart';
import 'package:caltrack_mobile/models/exercise_entry.dart';
import 'package:caltrack_mobile/models/food_entry.dart';
import 'package:caltrack_mobile/models/food_item.dart';

void main() {
  group('Models', () {
    test('SuggestedFoodOption reads both portion and grams keys', () {
      final fromPortion = SuggestedFoodOption.fromJson({
        'name': 'Salad',
        'portion': 250,
        'calories': '380',
        'protein': 34,
        'carbs': 12,
        'fat': 22,
        'mealType': 'lunch',
      });
      expect(fromPortion.grams, 250.0);
      expect(fromPortion.calories, 380.0);
      expect(fromPortion.suggestedMeal, MealType.lunch);

      final fromGrams = SuggestedFoodOption.fromJson({
        'name': 'Oats',
        'grams': 60,
        'calories': 233,
        'protein': 10,
        'carbs': 40,
        'fat': 4,
      });
      expect(fromGrams.grams, 60.0);
    });

    test('FoodItem.scaleToGrams scales nutrition linearly from 100g base', () {
      const item = FoodItem(
        id: 'oats',
        name: 'Oats',
        cal: 400,
        protein: 16,
        carbs: 66,
        fat: 8,
        serving: '100g',
        category: 'grain',
        emoji: '🌾',
      );
      final scaled = item.scaleToGrams(50);
      expect(scaled['calories'], 200.0);
      expect(scaled['protein'], 8.0);
      expect(scaled['carbs'], 33.0);
      expect(scaled['fat'], 4.0);
    });

    test('DailyLog computes macro totals and net calories', () {
      final log = DailyLog(
        date: '2026-10-30',
        foods: [
          FoodEntry(
            id: '1',
            name: 'Eggs',
            mealType: MealType.breakfast,
            calories: 200,
            protein: 18,
            carbs: 1,
            fat: 14,
          ),
          FoodEntry(
            id: '2',
            name: 'Chicken',
            mealType: MealType.lunch,
            calories: 300,
            protein: 45,
            carbs: 0,
            fat: 7,
          ),
        ],
        exercises: [
          ExerciseEntry(
            id: 'e1',
            name: 'Run',
            durationMinutes: 25,
            caloriesBurned: 250,
          ),
        ],
      );
      expect(log.totalCalories, 500.0);
      expect(log.totalProtein, 63.0);
      expect(log.totalBurnedCalories, 250.0);
      expect(log.netCalories, 250.0);
    });
  });
}
