import '../models/daily_log.dart';
import '../models/micronutrients.dart';
import '../models/user_profile.dart';
import 'utils.dart';

class ExercisePR {
  final String name;
  final double best1RMKg;
  final double topWeightKg;
  final int topReps;

  const ExercisePR({
    required this.name,
    required this.best1RMKg,
    required this.topWeightKg,
    required this.topReps,
  });
}

class PeriodStats {
  final String periodLabel;
  final int daysLogged;
  final double avgCalories;
  final double avgBurned;
  final double avgNet;
  final int daysUnder;
  final int daysOnTarget;
  final int daysOver;
  final int loggingStreak;

  final double avgProtein;
  final double avgCarbs;
  final double avgFat;
  final double proteinPct;
  final double carbsPct;
  final double fatPct;

  final int waterDaysTracked;
  final int waterGoalHitDays;
  final int hydrationStreak;
  final double avgWaterMl;

  final Micronutrients avgMicronutrients;
  final Micronutrients nutrientTargets;
  final double vitaminScore;
  final NutrientMeta? strongestNutrient;
  final NutrientMeta? lowestNutrient;

  final int totalWorkouts;
  final int totalWorkingSets;
  final int totalWorkingReps;
  final double totalVolumeKg;
  final Map<String, int> setsByMuscleGroup;
  final List<ExercisePR> topPRs;

  const PeriodStats({
    required this.periodLabel,
    required this.daysLogged,
    required this.avgCalories,
    required this.avgBurned,
    required this.avgNet,
    required this.daysUnder,
    required this.daysOnTarget,
    required this.daysOver,
    required this.loggingStreak,
    required this.avgProtein,
    required this.avgCarbs,
    required this.avgFat,
    required this.proteinPct,
    required this.carbsPct,
    required this.fatPct,
    required this.waterDaysTracked,
    required this.waterGoalHitDays,
    required this.hydrationStreak,
    required this.avgWaterMl,
    required this.avgMicronutrients,
    required this.nutrientTargets,
    required this.vitaminScore,
    this.strongestNutrient,
    this.lowestNutrient,
    this.totalWorkouts = 0,
    this.totalWorkingSets = 0,
    this.totalWorkingReps = 0,
    this.totalVolumeKg = 0.0,
    this.setsByMuscleGroup = const {},
    this.topPRs = const [],
  });

  double get onTargetRate =>
      daysLogged > 0 ? (daysOnTarget / daysLogged) * 100.0 : 0.0;

  double get waterGoalHitRate =>
      waterDaysTracked > 0 ? (waterGoalHitDays / waterDaysTracked) * 100.0 : 0.0;
}

class StatsCalculator {
  static PeriodStats compute({
    required UserProfile profile,
    required Map<String, DailyLog> allLogs,
    int? daysWindow,
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final DateTime? cutoff = daysWindow != null
        ? today.subtract(Duration(days: daysWindow - 1))
        : null;
    final String label = daysWindow != null ? '${daysWindow}D' : 'ALL';

    int daysLogged = 0;
    double sumCalories = 0;
    double sumBurned = 0;
    double sumProtein = 0;
    double sumCarbs = 0;
    double sumFat = 0;
    int daysUnder = 0;
    int daysOnTarget = 0;
    int daysOver = 0;

    int waterDays = 0;
    int waterHitDays = 0;
    double sumWater = 0;

    Micronutrients sumMicros = const Micronutrients();
    int microDays = 0;

    int totalWorkouts = 0;
    int totalWorkingSets = 0;
    int totalWorkingReps = 0;
    double totalVolumeKg = 0;
    final Map<String, int> setsByMuscle = {};
    final Map<String, ExercisePR> prMap = {};

    final int waterGoal = profile.targetWaterMl > 0 ? profile.targetWaterMl : 2500;
    final double calGoal = profile.targetCalories > 0 ? profile.targetCalories : 2000;

    for (final entry in allLogs.entries) {
      final parsed = DateTime.tryParse(entry.key);
      if (parsed == null) continue;
      final day = DateTime(parsed.year, parsed.month, parsed.day);
      if (day.isAfter(today)) continue;
      if (cutoff != null && day.isBefore(cutoff)) continue;

      final log = entry.value;

      if (log.foods.isNotEmpty && log.totalCalories >= 300) {
        daysLogged++;
        sumCalories += log.totalCalories;
        sumBurned += log.totalBurnedCalories;
        sumProtein += log.totalProtein;
        sumCarbs += log.totalCarbs;
        sumFat += log.totalFat;

        final ratio = log.netCalories / calGoal;
        if (ratio < 0.85) {
          daysUnder++;
        } else if (ratio <= 1.05) {
          daysOnTarget++;
        } else {
          daysOver++;
        }
      }

      if (log.waterMl > 0) {
        waterDays++;
        sumWater += log.waterMl;
        if (log.waterMl >= waterGoal) {
          waterHitDays++;
        }
      }

      final dayMicros = log.totalMicronutrients;
      if (!dayMicros.isEmpty) {
        microDays++;
        sumMicros = sumMicros + dayMicros;
      }

      if (log.exercises.isNotEmpty) {
        totalWorkouts++;
        for (final ex in log.exercises) {
          final wSets = ex.totalWorkingSets;
          totalWorkingSets += wSets;
          totalWorkingReps += ex.totalReps;
          totalVolumeKg += ex.totalVolumeKg;
          final muscle = ex.muscleGroup ?? 'Other';
          if (wSets > 0) {
            setsByMuscle[muscle] = (setsByMuscle[muscle] ?? 0) + wSets;
          } else {
            setsByMuscle[muscle] = (setsByMuscle[muscle] ?? 0) + 1;
          }
          final bestSet = ex.bestSet;
          if (bestSet != null && bestSet.estimated1RM > 0) {
            final existing = prMap[ex.name];
            if (existing == null || bestSet.estimated1RM > existing.best1RMKg) {
              prMap[ex.name] = ExercisePR(
                name: ex.name,
                best1RMKg: bestSet.estimated1RM,
                topWeightKg: bestSet.weightKg,
                topReps: bestSet.reps,
              );
            }
          }
        }
      }
    }

    final avgCalories = daysLogged > 0 ? sumCalories / daysLogged : 0.0;
    final avgBurned = daysLogged > 0 ? sumBurned / daysLogged : 0.0;
    final avgNet = avgCalories - avgBurned;
    final avgProtein = daysLogged > 0 ? sumProtein / daysLogged : 0.0;
    final avgCarbs = daysLogged > 0 ? sumCarbs / daysLogged : 0.0;
    final avgFat = daysLogged > 0 ? sumFat / daysLogged : 0.0;

    final pCals = avgProtein * 4.0;
    final cCals = avgCarbs * 4.0;
    final fCals = avgFat * 9.0;
    final totalMacroCals = pCals + cCals + fCals;
    final proteinPct = totalMacroCals > 0 ? (pCals / totalMacroCals) * 100.0 : 0.0;
    final carbsPct = totalMacroCals > 0 ? (cCals / totalMacroCals) * 100.0 : 0.0;
    final fatPct = totalMacroCals > 0 ? (fCals / totalMacroCals) * 100.0 : 0.0;

    final avgWaterMl = waterDays > 0 ? sumWater / waterDays : 0.0;
    final avgMicros = microDays > 0
        ? sumMicros.scale(1.0 / microDays)
        : const Micronutrients();
    final nutrientTargets = Micronutrients.dailyTargetsFor(profile.gender);
    final vitaminScore = avgMicros.overallScore(nutrientTargets);

    NutrientMeta? strongest;
    NutrientMeta? lowest;
    double highestRatio = -1.0;
    double lowestRatio = double.infinity;

    if (microDays > 0) {
      for (final meta in Micronutrients.metadata) {
        final target = meta.valueOf(nutrientTargets);
        if (target <= 0) continue;
        final ratio = meta.valueOf(avgMicros) / target;
        if (ratio > highestRatio) {
          highestRatio = ratio;
          strongest = meta;
        }
        if (ratio < lowestRatio) {
          lowestRatio = ratio;
          lowest = meta;
        }
      }
    }

    return PeriodStats(
      periodLabel: label,
      daysLogged: daysLogged,
      avgCalories: avgCalories,
      avgBurned: avgBurned,
      avgNet: avgNet,
      daysUnder: daysUnder,
      daysOnTarget: daysOnTarget,
      daysOver: daysOver,
      loggingStreak: _computeStreak(
        allLogs,
        today,
        (log) => log.foods.isNotEmpty && log.totalCalories >= 300,
      ),
      avgProtein: avgProtein,
      avgCarbs: avgCarbs,
      avgFat: avgFat,
      proteinPct: proteinPct,
      carbsPct: carbsPct,
      fatPct: fatPct,
      waterDaysTracked: waterDays,
      waterGoalHitDays: waterHitDays,
      hydrationStreak: _computeStreak(
        allLogs,
        today,
        (log) => log.waterMl >= waterGoal,
      ),
      avgWaterMl: avgWaterMl,
      avgMicronutrients: avgMicros,
      nutrientTargets: nutrientTargets,
      vitaminScore: vitaminScore,
      strongestNutrient: strongest,
      lowestNutrient: lowest,
      totalWorkouts: totalWorkouts,
      totalWorkingSets: totalWorkingSets,
      totalWorkingReps: totalWorkingReps,
      totalVolumeKg: totalVolumeKg,
      setsByMuscleGroup: setsByMuscle,
      topPRs: (prMap.values.toList()
            ..sort((a, b) => b.best1RMKg.compareTo(a.best1RMKg)))
          .take(5)
          .toList(),
    );
  }

  /// Counts consecutive qualifying days ending today, or yesterday if today is not yet complete.
  static int _computeStreak(
    Map<String, DailyLog> allLogs,
    DateTime today,
    bool Function(DailyLog log) qualifies,
  ) {
    final todayKey = DateUtilsHelper.formatDateKey(today);
    final todayLog = allLogs[todayKey];
    DateTime cursor = (todayLog != null && qualifies(todayLog))
        ? today
        : today.subtract(const Duration(days: 1));

    int streak = 0;
    for (int i = 0; i < 365; i++) {
      final key = DateUtilsHelper.formatDateKey(cursor);
      final log = allLogs[key];
      if (log == null || !qualifies(log)) break;
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
