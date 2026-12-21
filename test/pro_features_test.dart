import 'package:flutter_test/flutter_test.dart';
import 'package:caltrack_mobile/core/utils.dart';
import 'package:caltrack_mobile/data/exercise_database.dart';
import 'package:caltrack_mobile/models/daily_log.dart';
import 'package:caltrack_mobile/models/micronutrients.dart';
import 'package:caltrack_mobile/models/recipe.dart';
import 'package:caltrack_mobile/models/user_profile.dart';
import 'package:caltrack_mobile/models/workout_routine.dart';
import 'package:caltrack_mobile/services/ai_service.dart';
import 'package:caltrack_mobile/services/open_food_facts_service.dart';

void main() {
  group('OpenFoodFactsService', () {
    test('parses macros, kJ fallback, and micronutrients from product JSON', () {
      final item = OpenFoodFactsService.parseProductJson('3017620422003', {
        'status': 1,
        'product': {
          'product_name': 'Greek Protein Yogurt',
          'brands': 'Fage, Other',
          'serving_size': '170g',
          'nutriments': {
            'energy-kj_100g': 418.4,
            'proteins_100g': 10.0,
            'carbohydrates_100g': 4.0,
            'fat_100g': 0.2,
            'fiber_100g': 1.5,
            'calcium_100g': 0.12, // 120 mg
            'vitamin-c_100g': 0.015, // 15 mg
            'vitamin-d_100g': 0.000002, // 2 mcg
          },
        },
      });

      expect(item, isNotNull);
      expect(item!.name, 'Fage Greek Protein Yogurt');
      expect(item.cal, closeTo(100.0, 0.2));
      expect(item.protein, 10.0);
      expect(item.micronutrients.fiber, 1.5);
      expect(item.micronutrients.calcium, closeTo(120.0, 0.1));
      expect(item.micronutrients.vitaminC, closeTo(15.0, 0.1));
      expect(item.micronutrients.vitaminD, closeTo(2.0, 0.01));
    });

    test('returns null when status != 1', () {
      final missing = OpenFoodFactsService.parseProductJson('0000', {
        'status': 0,
      });
      expect(missing, isNull);
    });
  });

  group('Recipes', () {
    test('aggregates totals, splits by servings, and round-trips JSON', () {
      final recipe = Recipe(
        id: 'r1',
        name: 'Chicken Rice Bowl',
        servings: 2,
        ingredients: const [
          RecipeIngredient(
            name: 'Chicken Breast',
            grams: 200,
            calories: 330,
            protein: 62,
            carbs: 0,
            fat: 7.2,
            micronutrients: Micronutrients(iron: 2.0, potassium: 512),
          ),
          RecipeIngredient(
            name: 'White Rice',
            grams: 200,
            calories: 260,
            protein: 5.4,
            carbs: 56,
            fat: 0.6,
            micronutrients: Micronutrients(folate: 116),
          ),
        ],
      );

      expect(recipe.totalCalories, 590.0);
      expect(recipe.caloriesForServings(1), 295.0);
      expect(recipe.proteinForServings(1), closeTo(33.7, 0.01));
      expect(recipe.micronutrientsForServings(1).folate, 58.0);

      final parsed = Recipe.fromJson(recipe.toJson());
      expect(parsed.name, 'Chicken Rice Bowl');
      expect(parsed.servings, 2);
      expect(parsed.ingredients.length, 2);
    });
  });

  group('Workout Routines', () {
    test('every built-in routine references valid ExerciseDatabase IDs and round-trips JSON', () {
      expect(WorkoutRoutine.builtInRoutines.length, greaterThanOrEqualTo(4));
      for (final routine in WorkoutRoutine.builtInRoutines) {
        expect(routine.exercises, isNotEmpty);
        for (final item in routine.exercises) {
          final found = ExerciseDatabase.findById(item.exerciseId);
          expect(found, isNotNull, reason: 'Missing ID ${item.exerciseId}');
        }
        final copy = WorkoutRoutine.fromJson(routine.toJson());
        expect(copy.name, routine.name);
        expect(copy.exercises.length, routine.exercises.length);
      }
    });
  });

  group('Macro Presets, Units & Profile Serialization', () {
    test('macro presets allocate protein, carbs, and fat as expected', () {
      final hp = NutritionCalculator.computeMacrosForCalories(
        targetCalories: 2200,
        weightKg: 80,
        goal: GoalType.lose,
        macroPreset: MacroPreset.highProtein,
      );
      final lc = NutritionCalculator.computeMacrosForCalories(
        targetCalories: 2200,
        weightKg: 80,
        goal: GoalType.lose,
        macroPreset: MacroPreset.lowCarb,
      );
      final ath = NutritionCalculator.computeMacrosForCalories(
        targetCalories: 2200,
        weightKg: 80,
        goal: GoalType.lose,
        macroPreset: MacroPreset.athleticCarb,
      );

      expect(hp['protein']!, greaterThan(ath['protein']!));
      expect(lc['fat']!, greaterThan(hp['fat']!));
      expect(ath['carbs']!, greaterThan(lc['carbs']!));
    });

    test('UnitConverter converts weights, water fl oz, and height accurately', () {
      final lbs = UnitConverter.displayWeight(80.0, true);
      expect(lbs, closeTo(176.37, 0.05));
      expect(UnitConverter.toKg(lbs, true), closeTo(80.0, 0.01));

      expect(UnitConverter.formatWater(296, true), '10 oz');
      expect(UnitConverter.flOzToMl(16), closeTo(473, 2));

      expect(UnitConverter.formatHeight(180, false), '180 cm');
      expect(UnitConverter.formatHeight(180.34, true), "5'11\"");
    });

    test('UserProfile persists unitSystem, macroPreset, and reminder settings', () {
      final profile = UserProfile(
        unitSystem: UnitSystem.imperial,
        macroPreset: MacroPreset.highProtein,
        waterReminderEnabled: true,
        waterReminderHour: 15,
        mealReminderEnabled: true,
        mealReminderHour: 20,
        weighInReminderEnabled: true,
        weighInReminderHour: 7,
      );

      final roundTrip = UserProfile.fromJson(profile.toJson());
      expect(roundTrip.unitSystem, UnitSystem.imperial);
      expect(roundTrip.macroPreset, MacroPreset.highProtein);
      expect(roundTrip.waterReminderEnabled, isTrue);
      expect(roundTrip.waterReminderHour, 15);
      expect(roundTrip.mealReminderEnabled, isTrue);
      expect(roundTrip.mealReminderHour, 20);
      expect(roundTrip.weighInReminderEnabled, isTrue);
      expect(roundTrip.weighInReminderHour, 7);
    });
  });

  group('AIService configuration & offline fallbacks', () {
    test('does not bundle hardcoded keys and prefers user key', () {
      expect(AIService.defaultGeminiKey, isEmpty);
      expect(AIService.defaultOpenRouterKey, isEmpty);
      expect(AIService.hasBuiltInKey, isFalse);
      expect(AIService.getActiveKey('  test-key-123  '), 'test-key-123');
      expect(AIService.getActiveKey('   '), isEmpty);
    });

    test('returns deterministic offline spark tip and MET burn without keys', () async {
      final profile = UserProfile();
      final log = DailyLog(date: '2026-12-21');

      final tip = await AIService.getDailySparkTip(
        profile: profile,
        todayLog: log,
      );
      expect(tip, isNotEmpty);

      final kcal = await AIService.estimateExerciseCalories(
        activityName: 'Running',
        durationMinutes: 30,
        userWeightKg: 70,
        profile: profile,
      );
      expect(kcal, closeTo(((7 * 3.5 * 70) / 200) * 30, 0.01));
    });
  });
}
