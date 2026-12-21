import 'package:intl/intl.dart';
import '../models/user_profile.dart';

class NutritionCalculator {
  /// Calculate Basal Metabolic Rate using the Mifflin-St Jeor equation
  static double calculateBMR({
    required String gender,
    required double weightKg,
    required double heightCm,
    required int age,
  }) {
    if (gender.toLowerCase() == 'female') {
      return (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;
    } else {
      return (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5;
    }
  }

  /// Calculate Total Daily Energy Expenditure (TDEE) and recommended macros based on target weekly pace
  static Map<String, double> calculateTargets({
    required String gender,
    required double weightKg,
    required double heightCm,
    required int age,
    required ActivityLevel activityLevel,
    required GoalType goal,
    double weeklyRateKg = 0.5,
    double? overrideTdee,
    MacroPreset macroPreset = MacroPreset.balanced,
  }) {
    final bmr = calculateBMR(
      gender: gender,
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
    );

    final tdee = overrideTdee ?? (bmr * activityLevel.multiplier);

    // 1 kg body fat ≈ 7,700 kcal -> daily calorie adjustment = (weeklyRateKg * 7700) / 7 = weeklyRateKg * 1100
    final double rawRate = weeklyRateKg.clamp(0.1, 1.5);
    double targetCalories = tdee;
    switch (goal) {
      case GoalType.lose:
        // Body-weight-aware max deficit (<= 30% TDEE and <= 1100 kcal/day)
        final double maxSafeDeficit = (tdee * 0.30).clamp(300.0, 1100.0);
        final double desiredDeficit =
            (rawRate * 1100.0).clamp(110.0, maxSafeDeficit);
        targetCalories = tdee - desiredDeficit;
        final double minSafe = gender.toLowerCase() == 'female' ? 1200.0 : 1500.0;
        if (targetCalories < minSafe) targetCalories = minSafe;
        break;
      case GoalType.maintain:
        targetCalories = tdee;
        break;
      case GoalType.gain:
        // Lean-gain guardrail: prevent excessive surplus for lighter frames
        final double maxLeanRate = (weightKg * 0.006).clamp(0.25, 0.65);
        final double effectiveRate = rawRate > maxLeanRate ? maxLeanRate : rawRate;
        targetCalories = tdee + (effectiveRate * 1100.0);
        break;
    }

    return computeMacrosForCalories(
      targetCalories: targetCalories,
      weightKg: weightKg,
      goal: goal,
      macroPreset: macroPreset,
    );
  }

  /// Compute macro gram targets from a given calorie budget and [MacroPreset].
  static Map<String, double> computeMacrosForCalories({
    required double targetCalories,
    required double weightKg,
    required GoalType goal,
    MacroPreset macroPreset = MacroPreset.balanced,
  }) {
    final safeWeight = weightKg > 0 ? weightKg : 70.0;
    double proteinMultiplier;
    double fatShare;

    switch (macroPreset) {
      case MacroPreset.balanced:
        proteinMultiplier = goal == GoalType.lose
            ? 2.1
            : goal == GoalType.gain
                ? 1.8
                : 1.7;
        fatShare = 0.25;
        break;
      case MacroPreset.highProtein:
        proteinMultiplier = 2.3;
        fatShare = 0.25;
        break;
      case MacroPreset.lowCarb:
        proteinMultiplier = goal == GoalType.lose ? 2.1 : 1.9;
        fatShare = 0.42;
        break;
      case MacroPreset.athleticCarb:
        proteinMultiplier = 1.8;
        fatShare = 0.20;
        break;
    }

    final double proteinGrams =
        (safeWeight * proteinMultiplier).clamp(60.0, 280.0);
    final double proteinCalories = proteinGrams * 4.0;

    final double fatFloor = (safeWeight * 0.55).clamp(28.0, 80.0);
    final double fatCalories = targetCalories * fatShare;
    final double fatGrams = (fatCalories / 9.0).clamp(fatFloor, 180.0);

    final double remainingCalories =
        targetCalories - proteinCalories - (fatGrams * 9.0);
    final double carbsGrams =
        (remainingCalories > 0 ? remainingCalories / 4.0 : 30.0)
            .clamp(25.0, 700.0);

    return {
      'calories': targetCalories.roundToDouble(),
      'protein': proteinGrams.roundToDouble(),
      'carbs': carbsGrams.roundToDouble(),
      'fat': fatGrams.roundToDouble(),
    };
  }

  /// Recommend daily hydration target (~35 ml per kg, rounded to nearest 50 ml).
  static int calculateWaterGoalMl(double weightKg) {
    final safeWeight = weightKg > 0 ? weightKg : 70.0;
    final raw = (safeWeight * 35.0).clamp(1500.0, 4500.0);
    return (raw / 50.0).round() * 50;
  }
}

class UnitConverter {
  static const double lbsPerKg = 2.20462;
  static const double mlPerFlOz = 29.5735;
  static const double cmPerInch = 2.54;

  static double displayWeight(double kg, bool isImperial) =>
      isImperial ? kg * lbsPerKg : kg;

  static double toKg(double displayVal, bool isImperial) =>
      isImperial ? displayVal / lbsPerKg : displayVal;

  static String weightUnit(bool isImperial) => isImperial ? 'lb' : 'kg';

  static String formatWeight(
    double kg,
    bool isImperial, {
    int decimals = 1,
    bool includeUnit = true,
  }) {
    final val = displayWeight(kg, isImperial);
    final numStr = val.toStringAsFixed(decimals);
    return includeUnit ? '$numStr ${weightUnit(isImperial)}' : numStr;
  }

  static String formatWeightDelta(double deltaKg, bool isImperial) {
    final val = displayWeight(deltaKg, isImperial);
    final sign = val > 0 ? '+' : '';
    return '$sign${val.toStringAsFixed(1)} ${weightUnit(isImperial)}';
  }

  static double displayWaterOz(int ml) => ml / mlPerFlOz;

  static int flOzToMl(double flOz) => (flOz * mlPerFlOz).round();

  static String formatWater(int ml, bool isImperial) {
    if (isImperial) {
      return '${displayWaterOz(ml).round()} oz';
    }
    return '$ml ml';
  }

  static String formatHeight(double cm, bool isImperial) {
    if (!isImperial) return '${cm.round()} cm';
    final totalInches = (cm / cmPerInch).round();
    final feet = totalInches ~/ 12;
    final inches = totalInches % 12;
    return '$feet\'$inches"';
  }

  static double feetInchesToCm(int feet, int inches) =>
      ((feet * 12) + inches) * cmPerInch;
}

class DateUtilsHelper {
  static String formatDateKey(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String formatFriendly(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final comp = DateTime(date.year, date.month, date.day);

    if (comp == today) return 'Today';
    if (comp == today.subtract(const Duration(days: 1))) return 'Yesterday';
    if (comp == today.add(const Duration(days: 1))) return 'Tomorrow';

    return DateFormat('EEE, MMM d').format(date);
  }

  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}
