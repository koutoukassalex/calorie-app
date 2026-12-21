import 'package:flutter_test/flutter_test.dart';
import 'package:caltrack_mobile/core/progress_evaluator.dart';
import 'package:caltrack_mobile/core/utils.dart';
import 'package:caltrack_mobile/models/daily_log.dart';
import 'package:caltrack_mobile/models/food_entry.dart';
import 'package:caltrack_mobile/models/user_profile.dart';
import 'package:caltrack_mobile/models/weight_entry.dart';

DailyLog _logWithCalories(DateTime date, double calories) {
  final key = DateUtilsHelper.formatDateKey(date);
  return DailyLog(
    date: key,
    foods: [
      FoodEntry(
        id: 'food_$key',
        name: 'Meal',
        mealType: MealType.lunch,
        calories: calories,
        protein: 120,
        carbs: 150,
        fat: 50,
        grams: 400,
      ),
    ],
  );
}

void main() {
  group('ProgressEvaluator', () {
    final now = DateTime.now();

    test('ignores partial logs under 300 kcal when counting full days', () {
      final profile = UserProfile(
        gender: 'male',
        weightKg: 75,
        startWeightKg: 78,
        targetWeightKg: 70,
        goal: GoalType.lose,
        weeklyRateKg: 0.5,
      );
      final logs = <String, DailyLog>{
        DateUtilsHelper.formatDateKey(now): _logWithCalories(now, 100),
        DateUtilsHelper.formatDateKey(now.subtract(const Duration(days: 1))):
            _logWithCalories(now.subtract(const Duration(days: 1)), 150),
      };
      final result = ProgressEvaluator.evaluate(
        profile: profile,
        allLogs: logs,
        weightLogs: const [],
      );
      expect(result.status, ProgressStatus.needMoreData);
      expect(result.daysLoggedPastWeek, 0);
    });

    test('evaluates maintain goal as optimal near TDEE', () {
      final bmr = NutritionCalculator.calculateBMR(
        gender: 'male',
        weightKg: 70,
        heightCm: 175,
        age: 25,
      );
      final tdee = bmr * ActivityLevel.moderate.multiplier;
      final profile = UserProfile(
        gender: 'male',
        weightKg: 70,
        startWeightKg: 70,
        targetWeightKg: 70,
        heightCm: 175,
        age: 25,
        activityLevel: ActivityLevel.moderate,
        goal: GoalType.maintain,
        targetCalories: tdee,
      );
      final logs = <String, DailyLog>{
        DateUtilsHelper.formatDateKey(now): _logWithCalories(now, tdee),
        DateUtilsHelper.formatDateKey(now.subtract(const Duration(days: 1))):
            _logWithCalories(now.subtract(const Duration(days: 1)), tdee - 50),
      };
      final result = ProgressEvaluator.evaluate(
        profile: profile,
        allLogs: logs,
        weightLogs: const [],
      );
      expect(result.status, ProgressStatus.crushingIt);
      expect(result.projectedGoalDate, isNull);
      expect(result.estimatedWeeksRemaining, isNull);
    });

    test('flags gain goal when intake is below target surplus', () {
      final bmr = NutritionCalculator.calculateBMR(
        gender: 'male',
        weightKg: 70,
        heightCm: 175,
        age: 25,
      );
      final tdee = bmr * ActivityLevel.moderate.multiplier;
      final profile = UserProfile(
        gender: 'male',
        weightKg: 70,
        startWeightKg: 70,
        targetWeightKg: 75,
        heightCm: 175,
        age: 25,
        activityLevel: ActivityLevel.moderate,
        goal: GoalType.gain,
        weeklyRateKg: 0.5,
        targetCalories: tdee + 550,
      );
      final logs = <String, DailyLog>{
        DateUtilsHelper.formatDateKey(now): _logWithCalories(now, tdee - 100),
        DateUtilsHelper.formatDateKey(now.subtract(const Duration(days: 1))):
            _logWithCalories(now.subtract(const Duration(days: 1)), tdee),
      };
      final result = ProgressEvaluator.evaluate(
        profile: profile,
        allLogs: logs,
        weightLogs: const [],
      );
      expect(result.status, ProgressStatus.needsAdjustment);
    });

    test('detects weight loss plateau when scale is flat during deficit', () {
      final bmr = NutritionCalculator.calculateBMR(
        gender: 'male',
        weightKg: 80,
        heightCm: 180,
        age: 30,
      );
      final tdee = bmr * ActivityLevel.moderate.multiplier;
      final profile = UserProfile(
        gender: 'male',
        weightKg: 80,
        startWeightKg: 81,
        targetWeightKg: 72,
        heightCm: 180,
        age: 30,
        activityLevel: ActivityLevel.moderate,
        goal: GoalType.lose,
        weeklyRateKg: 0.5,
        targetCalories: tdee - 550,
      );
      final logs = <String, DailyLog>{
        DateUtilsHelper.formatDateKey(now): _logWithCalories(now, tdee - 550),
        DateUtilsHelper.formatDateKey(now.subtract(const Duration(days: 1))):
            _logWithCalories(now.subtract(const Duration(days: 1)), tdee - 550),
      };
      final weightLogs = [
        WeightEntry(
          id: 'w1',
          weightKg: 80.0,
          date: now.subtract(const Duration(days: 10)),
        ),
        WeightEntry(
          id: 'w2',
          weightKg: 80.0,
          date: now,
        ),
      ];
      final result = ProgressEvaluator.evaluate(
        profile: profile,
        allLogs: logs,
        weightLogs: weightLogs,
      );
      expect(result.status, ProgressStatus.plateau);
    });
  });
}
