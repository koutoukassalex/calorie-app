import 'dart:math';
import '../models/daily_log.dart';
import '../models/user_profile.dart';
import '../models/weight_entry.dart';
import 'utils.dart';

class TrendPoint {
  final DateTime date;
  final double rawWeightKg;
  final double trendWeightKg;

  const TrendPoint({
    required this.date,
    required this.rawWeightKg,
    required this.trendWeightKg,
  });
}

class TdeeEstimate {
  final double formulaTdee;
  final double? observedTdee;
  final double blendedTdee;
  final double confidence; // 0.0 .. 1.0
  final String confidenceLabel;
  final int weightSpanDays;
  final int foodDaysLogged;
  final double? latestTrendWeightKg;
  final double? weeklyTrendChangeKg;
  final double recommendedCalories;
  final double recommendedDailyAdjustment; // negative = deficit, positive = surplus
  final double effectiveWeeklyRateKg;
  final bool cappedBySafetyFloor;
  final bool cappedByMaxRate;
  final bool closeToGoal;
  final bool shouldRecommendAdjustment;
  final double adjustmentDeltaCalories; // recommendedCalories - currentTarget
  final String explanation;
  final List<TrendPoint> trendSeries;

  const TdeeEstimate({
    required this.formulaTdee,
    required this.observedTdee,
    required this.blendedTdee,
    required this.confidence,
    required this.confidenceLabel,
    required this.weightSpanDays,
    required this.foodDaysLogged,
    required this.latestTrendWeightKg,
    required this.weeklyTrendChangeKg,
    required this.recommendedCalories,
    required this.recommendedDailyAdjustment,
    required this.effectiveWeeklyRateKg,
    required this.cappedBySafetyFloor,
    required this.cappedByMaxRate,
    required this.closeToGoal,
    required this.shouldRecommendAdjustment,
    required this.adjustmentDeltaCalories,
    required this.explanation,
    required this.trendSeries,
  });
}

/// MacroFactor-style adaptive energy expenditure & smart surplus/deficit engine.
///
/// Smooths noisy daily scale weights with an exponential moving average (EMA),
/// infers real-world TDEE from calorie intake + weight trend slope, applies
/// body-weight-percentage pacing caps and metabolic floors, and recommends
/// gentle recalibrations when observed velocity drifts from the chosen goal.
class AdaptiveTdeeEngine {
  static const double kcalPerKg = 7700.0;
  static const double _emaAlpha = 0.22; // smooths water fluctuations while remaining responsive

  /// Build an EMA-smoothed weight trend series sorted chronologically.
  static List<TrendPoint> buildTrendSeries(List<WeightEntry> weightLogs) {
    if (weightLogs.isEmpty) return const [];
    final sorted = List<WeightEntry>.from(weightLogs)
      ..sort((a, b) => a.date.compareTo(b.date));

    final points = <TrendPoint>[];
    double ema = sorted.first.weightKg;
    DateTime prevDay = DateTime(
      sorted.first.date.year,
      sorted.first.date.month,
      sorted.first.date.day,
    );

    for (int i = 0; i < sorted.length; i++) {
      final entry = sorted[i];
      final entryDay =
          DateTime(entry.date.year, entry.date.month, entry.date.day);
      if (i == 0) {
        ema = entry.weightKg;
      } else {
        final daysGap = entryDay.difference(prevDay).inDays.clamp(1, 30);
        // Scale smoothing factor when weigh-ins are spaced multiple days apart.
        final effectiveAlpha = 1.0 - pow(1.0 - _emaAlpha, daysGap).toDouble();
        ema = ema + effectiveAlpha * (entry.weightKg - ema);
      }
      prevDay = entryDay;
      points.add(
        TrendPoint(
          date: entry.date,
          rawWeightKg: entry.weightKg,
          trendWeightKg: ema,
        ),
      );
    }
    return points;
  }

  /// Safe body-weight-scaled weekly pace bounds (kg/week).
  static double safeMaxWeeklyRateKg({
    required double weightKg,
    required GoalType goal,
  }) {
    final safeWeight = weightKg > 0 ? weightKg : 70.0;
    if (goal == GoalType.lose) {
      // Clinical guideline: ~0.5–1.0% of body weight per week for fat loss.
      return (safeWeight * 0.01).clamp(0.4, 1.25);
    } else if (goal == GoalType.gain) {
      // Lean hypertrophy sweet spot: ~0.25–0.50% BW/week to minimize fat gain.
      return (safeWeight * 0.006).clamp(0.25, 0.65);
    }
    return 0.0;
  }

  static TdeeEstimate estimate({
    required UserProfile profile,
    required Map<String, DailyLog> allLogs,
    required List<WeightEntry> weightLogs,
    DateTime? now,
    int lookbackDays = 28,
  }) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final windowStart = today.subtract(Duration(days: lookbackDays - 1));

    final safeWeight = profile.weightKg > 0 ? profile.weightKg : 70.0;
    final bmr = NutritionCalculator.calculateBMR(
      gender: profile.gender,
      weightKg: safeWeight,
      heightCm: profile.heightCm > 0 ? profile.heightCm : 175.0,
      age: profile.age > 0 ? profile.age : 25,
    );
    final formulaTdee = bmr * profile.activityLevel.multiplier;

    // Gather full food logs in lookback window (>= 300 kcal avoids skewed partial days).
    int foodDays = 0;
    double sumCalories = 0;
    for (int i = 0; i < lookbackDays; i++) {
      final date = today.subtract(Duration(days: i));
      final key = DateUtilsHelper.formatDateKey(date);
      final log = allLogs[key];
      if (log != null && log.foods.isNotEmpty && log.totalCalories >= 300) {
        foodDays++;
        sumCalories += log.totalCalories;
      }
    }
    final double? avgIntake = foodDays > 0 ? sumCalories / foodDays : null;

    // Build smoothed trend series and restrict to recent window for slope.
    final fullSeries = buildTrendSeries(weightLogs);
    final recentSeries = fullSeries.where((p) {
      final d = DateTime(p.date.year, p.date.month, p.date.day);
      return !d.isBefore(windowStart) && !d.isAfter(today);
    }).toList();

    final double? latestTrend =
        fullSeries.isNotEmpty ? fullSeries.last.trendWeightKg : null;

    int weightSpanDays = 0;
    double? weeklyTrendChange;
    double? observedTdee;
    double confidence = 0.0;

    if (recentSeries.length >= 2) {
      final first = recentSeries.first;
      final last = recentSeries.last;
      weightSpanDays = DateTime(last.date.year, last.date.month, last.date.day)
          .difference(
              DateTime(first.date.year, first.date.month, first.date.day))
          .inDays;

      if (weightSpanDays >= 7) {
        final totalTrendDeltaKg = last.trendWeightKg - first.trendWeightKg;
        weeklyTrendChange = (totalTrendDeltaKg / weightSpanDays) * 7.0;

        if (avgIntake != null && foodDays >= 5) {
          // Energy balance: TDEE = Avg Intake - (dailyWeightChange * 7700)
          final dailyChangeKg = totalTrendDeltaKg / weightSpanDays;
          final rawObserved = avgIntake - (dailyChangeKg * kcalPerKg);

          // Guardrail against implausible estimates from untracked days / travel.
          observedTdee = rawObserved.clamp(
            formulaTdee - 650.0,
            formulaTdee + 650.0,
          );

          final spanScore = (weightSpanDays / 21.0).clamp(0.0, 1.0);
          final foodScore = (foodDays / 14.0).clamp(0.0, 1.0);
          confidence = (0.55 * spanScore + 0.45 * foodScore).clamp(0.0, 1.0);
        } else {
          confidence = ((weightSpanDays / 28.0) * 0.25).clamp(0.0, 0.25);
        }
      }
    }

    final bool useAdaptive = profile.useAdaptiveTdee && observedTdee != null;
    final double blendedTdee = useAdaptive
        ? (formulaTdee * (1.0 - confidence) + observedTdee * confidence)
        : formulaTdee;

    final String confidenceLabel;
    if (!useAdaptive || confidence < 0.25) {
      confidenceLabel = 'Formula Baseline';
    } else if (confidence < 0.55) {
      confidenceLabel = 'Learning';
    } else if (confidence < 0.80) {
      confidenceLabel = 'Moderate';
    } else {
      confidenceLabel = 'High';
    }

    // Smart surplus/deficit pacing with body-weight-percentage caps & floors.
    final currentW = latestTrend ?? safeWeight;
    final distanceToGoal = (currentW - profile.targetWeightKg).abs();
    final closeToGoal =
        profile.goal != GoalType.maintain && distanceToGoal > 0 && distanceToGoal <= 1.5;

    bool cappedByMaxRate = false;
    bool cappedBySafetyFloor = false;
    double effectiveWeeklyRate = profile.weeklyRateKg.clamp(0.1, 1.5);
    double recommendedAdjustment = 0.0;
    double recommendedCalories = blendedTdee;

    final double safeFloor =
        profile.gender.toLowerCase() == 'female' ? 1200.0 : 1500.0;

    if (profile.goal == GoalType.lose) {
      final maxSafeRate =
          safeMaxWeeklyRateKg(weightKg: currentW, goal: GoalType.lose);
      if (effectiveWeeklyRate > maxSafeRate) {
        effectiveWeeklyRate = maxSafeRate;
        cappedByMaxRate = true;
      }
      // Also cap deficit at 30% of TDEE so lighter athletes avoid harsh cuts.
      final maxDeficit = min(1100.0, blendedTdee * 0.30);
      double desiredDeficit = effectiveWeeklyRate * (kcalPerKg / 7.0);
      if (desiredDeficit > maxDeficit) {
        desiredDeficit = maxDeficit;
        effectiveWeeklyRate = desiredDeficit / (kcalPerKg / 7.0);
        cappedByMaxRate = true;
      }

      recommendedCalories = blendedTdee - desiredDeficit;
      if (recommendedCalories < safeFloor) {
        recommendedCalories = safeFloor;
        cappedBySafetyFloor = true;
        desiredDeficit = max(0.0, blendedTdee - safeFloor);
        effectiveWeeklyRate = desiredDeficit / (kcalPerKg / 7.0);
      }
      recommendedAdjustment = -desiredDeficit;
    } else if (profile.goal == GoalType.gain) {
      final maxLeanRate =
          safeMaxWeeklyRateKg(weightKg: currentW, goal: GoalType.gain);
      if (effectiveWeeklyRate > maxLeanRate) {
        effectiveWeeklyRate = maxLeanRate;
        cappedByMaxRate = true;
      }
      final desiredSurplus = effectiveWeeklyRate * (kcalPerKg / 7.0);
      recommendedCalories = blendedTdee + desiredSurplus;
      recommendedAdjustment = desiredSurplus;
    } else {
      effectiveWeeklyRate = 0.0;
      recommendedAdjustment = 0.0;
      recommendedCalories = blendedTdee;
    }

    recommendedCalories = (recommendedCalories / 10.0).round() * 10.0;
    final delta = recommendedCalories - profile.targetCalories;
    final shouldRecommend =
        confidence >= 0.45 && useAdaptive && delta.abs() >= 75.0;

    final String explanation;
    if (!useAdaptive) {
      explanation =
          'Using Mifflin-St Jeor baseline (${formulaTdee.round()} kcal/d). Log ≥5 full food days and weigh-ins spanning 7+ days to unlock adaptive TDEE calibration.';
    } else if (shouldRecommend) {
      final dir = delta < 0 ? 'lower' : 'raise';
      explanation =
          'Based on $foodDays food days and a $weightSpanDays-day trend weight shift (${weeklyTrendChange != null ? "${weeklyTrendChange >= 0 ? "+" : ""}${weeklyTrendChange.toStringAsFixed(2)} kg/wk" : "n/a"}), your estimated burn is ${blendedTdee.round()} kcal/d. Consider adjusting intake to ${recommendedCalories.round()} kcal/d ($dir by ${delta.abs().round()} kcal).';
    } else {
      explanation =
          'Adaptive estimate aligns closely with your formula baseline (${blendedTdee.round()} kcal/d from $foodDays food days across $weightSpanDays days). Keep staying consistent!';
    }

    return TdeeEstimate(
      formulaTdee: formulaTdee,
      observedTdee: observedTdee,
      blendedTdee: blendedTdee,
      confidence: confidence,
      confidenceLabel: confidenceLabel,
      weightSpanDays: weightSpanDays,
      foodDaysLogged: foodDays,
      latestTrendWeightKg: latestTrend,
      weeklyTrendChangeKg: weeklyTrendChange,
      recommendedCalories: recommendedCalories,
      recommendedDailyAdjustment: recommendedAdjustment,
      effectiveWeeklyRateKg: effectiveWeeklyRate,
      cappedBySafetyFloor: cappedBySafetyFloor,
      cappedByMaxRate: cappedByMaxRate,
      closeToGoal: closeToGoal,
      shouldRecommendAdjustment: shouldRecommend,
      adjustmentDeltaCalories: delta,
      explanation: explanation,
      trendSeries: fullSeries,
    );
  }
}
