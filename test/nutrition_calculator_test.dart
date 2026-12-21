import 'package:flutter_test/flutter_test.dart';
import 'package:caltrack_mobile/core/utils.dart';
import 'package:caltrack_mobile/models/user_profile.dart';

void main() {
  group('NutritionCalculator', () {
    test('calculates Mifflin-St Jeor BMR for male and female', () {
      final maleBmr = NutritionCalculator.calculateBMR(
        gender: 'male',
        weightKg: 80,
        heightCm: 180,
        age: 30,
      );
      expect(maleBmr, closeTo(1780.0, 0.01));

      final femaleBmr = NutritionCalculator.calculateBMR(
        gender: 'female',
        weightKg: 60,
        heightCm: 165,
        age: 28,
      );
      expect(femaleBmr, closeTo(1330.25, 0.01));
    });

    test('applies safe minimum calorie floors for weight loss', () {
      final femaleTargets = NutritionCalculator.calculateTargets(
        gender: 'female',
        weightKg: 48,
        heightCm: 155,
        age: 40,
        activityLevel: ActivityLevel.sedentary,
        goal: GoalType.lose,
        weeklyRateKg: 1.0,
      );
      expect(femaleTargets['calories'], 1200.0);

      final maleTargets = NutritionCalculator.calculateTargets(
        gender: 'male',
        weightKg: 60,
        heightCm: 168,
        age: 45,
        activityLevel: ActivityLevel.sedentary,
        goal: GoalType.lose,
        weeklyRateKg: 1.0,
      );
      expect(maleTargets['calories'], 1500.0);
    });

    test('computes maintenance and capped lean surplus targets with goal-aware protein', () {
      final maintain = NutritionCalculator.calculateTargets(
        gender: 'male',
        weightKg: 70,
        heightCm: 175,
        age: 25,
        activityLevel: ActivityLevel.moderate,
        goal: GoalType.maintain,
      );
      final gain = NutritionCalculator.calculateTargets(
        gender: 'male',
        weightKg: 70,
        heightCm: 175,
        age: 25,
        activityLevel: ActivityLevel.moderate,
        goal: GoalType.gain,
        weeklyRateKg: 0.5,
      );
      // 70 kg lean-gain cap = 70 * 0.006 = 0.42 kg/wk -> +462 kcal/day
      expect(gain['calories']! - maintain['calories']!, closeTo(462.0, 2.0));
      // Goal-aware protein: 1.7 g/kg maintain (119g), 1.8 g/kg gain (126g)
      expect(maintain['protein'], 119.0);
      expect(gain['protein'], 126.0);
    });

    test('caps fat-loss deficit at 30 percent of TDEE for lighter users', () {
      final maintain = NutritionCalculator.calculateTargets(
        gender: 'female',
        weightKg: 58,
        heightCm: 165,
        age: 26,
        activityLevel: ActivityLevel.light,
        goal: GoalType.maintain,
      );
      final aggressive = NutritionCalculator.calculateTargets(
        gender: 'female',
        weightKg: 58,
        heightCm: 165,
        age: 26,
        activityLevel: ActivityLevel.light,
        goal: GoalType.lose,
        weeklyRateKg: 1.0,
      );
      final deficit = maintain['calories']! - aggressive['calories']!;
      expect(deficit, lessThanOrEqualTo(maintain['calories']! * 0.30 + 2.0));
      expect(aggressive['protein'], (58 * 2.1).roundToDouble());
    });
  });
}
