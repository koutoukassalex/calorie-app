import 'package:flutter_test/flutter_test.dart';
import 'package:caltrack_mobile/core/adaptive_tdee.dart';
import 'package:caltrack_mobile/core/stats_calculator.dart';
import 'package:caltrack_mobile/core/utils.dart';
import 'package:caltrack_mobile/data/exercise_database.dart';
import 'package:caltrack_mobile/models/daily_log.dart';
import 'package:caltrack_mobile/models/exercise_definition.dart';
import 'package:caltrack_mobile/models/exercise_entry.dart';
import 'package:caltrack_mobile/models/food_entry.dart';
import 'package:caltrack_mobile/models/user_profile.dart';
import 'package:caltrack_mobile/models/weight_entry.dart';

void main() {
  group('AdaptiveTdeeEngine', () {
    test('smooths daily weigh-in noise with EMA trend series', () {
      final start = DateTime(2026, 10, 1);
      final weights = [
        WeightEntry(id: '1', weightKg: 80.0, date: start),
        WeightEntry(id: '2', weightKg: 81.4, date: start.add(const Duration(days: 1))),
        WeightEntry(id: '3', weightKg: 79.8, date: start.add(const Duration(days: 2))),
        WeightEntry(id: '4', weightKg: 79.6, date: start.add(const Duration(days: 3))),
      ];
      final series = AdaptiveTdeeEngine.buildTrendSeries(weights);
      expect(series.length, 4);
      expect(series.first.trendWeightKg, 80.0);
      // Spike to 81.4 is damped smoothly below 80.5
      expect(series[1].trendWeightKg, lessThan(80.5));
      expect(series.last.trendWeightKg, greaterThan(79.6));
    });

    test('learns real-world higher TDEE when eating 2700 kcal while losing weight', () {
      final now = DateTime(2026, 10, 28);
      final profile = UserProfile(
        gender: 'male',
        weightKg: 78.0,
        startWeightKg: 80.0,
        targetWeightKg: 74.0,
        heightCm: 178,
        age: 26,
        activityLevel: ActivityLevel.moderate,
        goal: GoalType.lose,
        weeklyRateKg: 0.5,
        targetCalories: 2150,
        useAdaptiveTdee: true,
      );

      final logs = <String, DailyLog>{};
      final weights = <WeightEntry>[];
      for (int i = 20; i >= 0; i--) {
        final d = now.subtract(Duration(days: i));
        final key = DateUtilsHelper.formatDateKey(d);
        logs[key] = DailyLog(
          date: key,
          foods: [
            FoodEntry(
              id: 'f_$i',
              name: 'Daily Meals',
              mealType: MealType.lunch,
              calories: 2700,
              protein: 170,
              carbs: 280,
              fat: 80,
            ),
          ],
        );
        // Steady 0.5 kg/week drop (~0.071 kg/day) -> real TDEE ~ 2700 + 550 = 3250
        final progressIdx = 20 - i;
        weights.add(
          WeightEntry(
            id: 'w_$i',
            weightKg: 80.0 - (progressIdx * 0.0714),
            date: d,
          ),
        );
      }

      final est = AdaptiveTdeeEngine.estimate(
        profile: profile,
        allLogs: logs,
        weightLogs: weights,
        now: now,
      );

      expect(est.observedTdee, isNotNull);
      expect(est.observedTdee!, greaterThan(est.formulaTdee + 200));
      expect(est.confidence, greaterThan(0.8));
      expect(est.shouldRecommendAdjustment, isTrue);
      expect(est.recommendedCalories, greaterThan(profile.targetCalories));
    });

    test('caps lean gain surplus and protects female safety floor', () {
      final lowFemale = UserProfile(
        gender: 'female',
        weightKg: 48,
        targetWeightKg: 45,
        heightCm: 155,
        age: 35,
        activityLevel: ActivityLevel.sedentary,
        goal: GoalType.lose,
        weeklyRateKg: 1.0,
      );
      final loseEst = AdaptiveTdeeEngine.estimate(
        profile: lowFemale,
        allLogs: const {},
        weightLogs: const [],
      );
      expect(loseEst.recommendedCalories, greaterThanOrEqualTo(1200));
      expect(loseEst.cappedByMaxRate || loseEst.cappedBySafetyFloor, isTrue);

      final maleGain = UserProfile(
        gender: 'male',
        weightKg: 70,
        targetWeightKg: 75,
        heightCm: 175,
        age: 25,
        activityLevel: ActivityLevel.moderate,
        goal: GoalType.gain,
        weeklyRateKg: 1.2, // overly aggressive bulk request
      );
      final gainEst = AdaptiveTdeeEngine.estimate(
        profile: maleGain,
        allLogs: const {},
        weightLogs: const [],
      );
      expect(gainEst.cappedByMaxRate, isTrue);
      expect(gainEst.effectiveWeeklyRateKg, closeTo(0.42, 0.01));
    });
  });

  group('ExerciseDatabase & Strength Workout Logging', () {
    test('contains 130+ exercises with unique IDs and working filters', () {
      expect(ExerciseDatabase.exercises.length, greaterThanOrEqualTo(130));
      final ids = ExerciseDatabase.exercises.map((e) => e.id).toSet();
      expect(ids.length, ExerciseDatabase.exercises.length);

      final chestBarbell = ExerciseDatabase.filter(
        muscleGroup: 'Chest',
        equipment: 'Barbell',
      );
      expect(chestBarbell, isNotEmpty);
      expect(chestBarbell.any((e) => e.id == 'bb_bench_press'), isTrue);

      final custom = const ExerciseDefinition(
        id: 'custom_1',
        name: 'Custom Cable Fly',
        muscleGroup: 'Chest',
        equipment: 'Cable',
        category: ExerciseCategory.strength,
        met: 4.5,
        emoji: '🧵',
        primaryMuscles: 'Chest',
      );
      final withCustom = ExerciseDatabase.filter(
        query: 'Custom Cable',
        customExercises: [custom],
      );
      expect(withCustom.length, 1);
      expect(withCustom.first.id, 'custom_1');
    });

    test('ExerciseEntry computes working sets, reps, volume, Epley 1RM, and JSON round-trip', () {
      final entry = ExerciseEntry(
        id: 'ex_1',
        name: 'Barbell Bench Press',
        durationMinutes: 25,
        caloriesBurned: 180,
        exerciseId: 'bb_bench_press',
        muscleGroup: 'Chest',
        equipment: 'Barbell',
        notes: 'Paused reps',
        sets: const [
          ExerciseSet(setNumber: 1, weightKg: 40, reps: 10, isWarmup: true),
          ExerciseSet(setNumber: 2, weightKg: 80, reps: 8),
          ExerciseSet(setNumber: 3, weightKg: 90, reps: 5),
        ],
      );

      expect(entry.isStrengthWorkout, isTrue);
      expect(entry.totalWorkingSets, 2);
      expect(entry.totalReps, 13);
      // Warmup excluded: (80 * 8) + (90 * 5) = 640 + 450 = 1090
      expect(entry.totalVolumeKg, 1090.0);
      // 90 * (1 + 5/30) = 105.0 vs 80 * (1 + 8/30) = 101.33 -> 105.0
      expect(entry.bestEstimated1RM, closeTo(105.0, 0.01));

      final roundTrip = ExerciseEntry.fromJson(entry.toJson());
      expect(roundTrip.sets.length, 3);
      expect(roundTrip.sets.first.isWarmup, isTrue);
      expect(roundTrip.totalVolumeKg, 1090.0);
      expect(roundTrip.exerciseId, 'bb_bench_press');
      expect(roundTrip.muscleGroup, 'Chest');
    });

    test('StatsCalculator aggregates workout volume, muscle groups, and PRs', () {
      final now = DateTime(2026, 10, 30);
      final key = DateUtilsHelper.formatDateKey(now);
      final logs = {
        key: DailyLog(
          date: key,
          exercises: [
            ExerciseEntry(
              id: 'w1',
              name: 'Barbell Back Squat',
              durationMinutes: 30,
              caloriesBurned: 240,
              exerciseId: 'bb_back_squat',
              muscleGroup: 'Legs',
              sets: const [
                ExerciseSet(setNumber: 1, weightKg: 100, reps: 5),
                ExerciseSet(setNumber: 2, weightKg: 100, reps: 5),
              ],
            ),
          ],
        ),
      };

      final stats = StatsCalculator.compute(
        profile: UserProfile(),
        allLogs: logs,
        daysWindow: 7,
        now: now,
      );

      expect(stats.totalWorkouts, 1);
      expect(stats.totalWorkingSets, 2);
      expect(stats.totalWorkingReps, 10);
      expect(stats.totalVolumeKg, 1000.0);
      expect(stats.setsByMuscleGroup['Legs'], 2);
      expect(stats.topPRs.length, 1);
      expect(stats.topPRs.first.name, 'Barbell Back Squat');
      expect(stats.topPRs.first.best1RMKg, closeTo(116.67, 0.1));
    });
  });
}
