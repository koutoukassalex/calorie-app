import 'package:flutter_test/flutter_test.dart';
import 'package:caltrack_mobile/core/stats_calculator.dart';
import 'package:caltrack_mobile/core/utils.dart';
import 'package:caltrack_mobile/data/food_database.dart';
import 'package:caltrack_mobile/data/micronutrient_data.dart';
import 'package:caltrack_mobile/models/daily_log.dart';
import 'package:caltrack_mobile/models/exercise_entry.dart';
import 'package:caltrack_mobile/models/food_entry.dart';
import 'package:caltrack_mobile/models/micronutrients.dart';
import 'package:caltrack_mobile/models/user_profile.dart';

void main() {
  group('Water & Micronutrients', () {
    test('calculateWaterGoalMl rounds to 50ml and clamps safely', () {
      expect(NutritionCalculator.calculateWaterGoalMl(70), 2450);
      expect(NutritionCalculator.calculateWaterGoalMl(30), 1500);
      expect(NutritionCalculator.calculateWaterGoalMl(180), 4500);
    });

    test('every built-in FoodDatabase item has micronutrient data', () {
      for (final item in FoodDatabase.foods) {
        final m = MicronutrientData.forFood(item);
        expect(m.isEmpty, isFalse, reason: 'Missing micronutrients for ${item.id}');
      }
    });

    test('Micronutrients supports scaling, addition, JSON round-trip, and score', () {
      const a = Micronutrients(vitaminC: 45, vitaminD: 7.5, fiber: 19);
      final doubled = a.scale(2.0);
      expect(doubled.vitaminC, 90);
      expect(doubled.vitaminD, 15);
      expect(doubled.fiber, 38);

      final parsed = Micronutrients.fromJson(doubled.toJson());
      expect(parsed.vitaminC, 90);
      expect(parsed.vitaminD, 15);
      expect(parsed.fiber, 38);

      final targets = Micronutrients.dailyTargetsFor('male');
      expect(targets.overallScore(targets), closeTo(1.0, 0.001));
    });

    test('DailyLog sums food and supplement micronutrients', () {
      final log = DailyLog(
        date: '2026-10-30',
        foods: [
          FoodEntry(
            id: 'f1',
            name: 'Orange',
            mealType: MealType.snacks,
            calories: 60,
            protein: 1,
            carbs: 15,
            fat: 0.2,
            micronutrients: const Micronutrients(vitaminC: 50, fiber: 3),
          ),
        ],
        supplementMicronutrients: const Micronutrients(vitaminC: 40, vitaminD: 15),
      );
      final total = log.totalMicronutrients;
      expect(total.vitaminC, 90);
      expect(total.vitaminD, 15);
      expect(total.fiber, 3);
    });
  });

  group('StatsCalculator', () {
    test('computes period averages, macro split, streaks, hydration, and vitamins', () {
      final now = DateTime(2026, 10, 30);
      final yesterday = now.subtract(const Duration(days: 1));
      final todayKey = DateUtilsHelper.formatDateKey(now);
      final yesterdayKey = DateUtilsHelper.formatDateKey(yesterday);

      final profile = UserProfile(
        gender: 'male',
        targetCalories: 2000,
        targetProtein: 150,
        targetCarbs: 200,
        targetFat: 65,
        targetWaterMl: 2500,
      );

      final logs = <String, DailyLog>{
        todayKey: DailyLog(
          date: todayKey,
          foods: [
            FoodEntry(
              id: 't1',
              name: 'Day 1',
              mealType: MealType.lunch,
              calories: 2000,
              protein: 150,
              carbs: 200,
              fat: 66.67,
              micronutrients: const Micronutrients(vitaminC: 90, vitaminD: 15),
            ),
          ],
          exercises: [
            ExerciseEntry(
              id: 'e1',
              name: 'Walk',
              durationMinutes: 30,
              caloriesBurned: 100,
            ),
          ],
          waterMl: 2600,
        ),
        yesterdayKey: DailyLog(
          date: yesterdayKey,
          foods: [
            FoodEntry(
              id: 'y1',
              name: 'Day 2',
              mealType: MealType.lunch,
              calories: 2400,
              protein: 150,
              carbs: 200,
              fat: 66.67,
              micronutrients: const Micronutrients(vitaminC: 90, vitaminD: 0),
            ),
          ],
          waterMl: 2000,
        ),
      };

      final stats = StatsCalculator.compute(
        profile: profile,
        allLogs: logs,
        daysWindow: 7,
        now: now,
      );

      expect(stats.daysLogged, 2);
      expect(stats.avgCalories, 2200);
      expect(stats.avgBurned, 50);
      expect(stats.avgNet, 2150);
      expect(stats.loggingStreak, 2);
      expect(stats.daysOnTarget, 1); // 1900 / 2000 = 0.95
      expect(stats.daysOver, 1);     // 2400 / 2000 = 1.20
      expect(stats.proteinPct + stats.carbsPct + stats.fatPct, closeTo(100.0, 0.5));
      expect(stats.waterDaysTracked, 2);
      expect(stats.waterGoalHitDays, 1);
      expect(stats.hydrationStreak, 1);
      expect(stats.avgWaterMl, 2300);
      expect(stats.strongestNutrient?.key, 'vitaminC');
      expect(stats.vitaminScore, greaterThan(0.0));
    });
  });
}
