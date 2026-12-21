import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/adaptive_tdee.dart';
import '../../../core/constants.dart';
import '../../../core/stats_calculator.dart';
import '../../../core/theme.dart';
import '../../../core/utils.dart';
import '../../../models/daily_log.dart';
import '../../../models/micronutrients.dart';
import '../../../models/user_profile.dart';

class CalorieOverviewStatsCard extends StatelessWidget {
  final PeriodStats stats;
  final UserProfile profile;
  final Color accentColor;
  final List<Color> gradientColors;

  const CalorieOverviewStatsCard({
    super.key,
    required this.stats,
    required this.profile,
    required this.accentColor,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = stats.daysLogged;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.gradientCardDecoration(
        context: context,
        borderRadius: 22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Calorie & Energy Overview (${stats.periodLabel})',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      total > 0
                          ? '$total full day(s) logged (≥300 kcal)'
                          : 'Log meals to unlock period averages',
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: AppTheme.gradientBadgeDecoration(
                  gradientColors: const [Color(0xFFF59E0B), Color(0xFFFBBF24)],
                ),
                child: Text(
                  '🔥 ${stats.loggingStreak}d streak',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFF59E0B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _kpiTile(
                  context,
                  label: 'Avg Intake',
                  value: total > 0 ? '${stats.avgCalories.round()}' : '--',
                  unit: 'kcal/d',
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _kpiTile(
                  context,
                  label: 'Avg Burned',
                  value: total > 0 ? '${stats.avgBurned.round()}' : '--',
                  unit: 'kcal/d',
                  color: AppConstants.burnedColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _kpiTile(
                  context,
                  label: 'Avg Net',
                  value: total > 0 ? '${stats.avgNet.round()}' : '--',
                  unit: 'goal ${profile.targetCalories.round()}',
                  color: const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _kpiTile(
                  context,
                  label: 'On Target',
                  value: total > 0 ? '${stats.onTargetRate.round()}%' : '--',
                  unit: '${stats.daysOnTarget}/$total days',
                  color: const Color(0xFF3B82F6),
                ),
              ),
            ],
          ),
          if (total > 0) ...[
            const SizedBox(height: 16),
            Text(
              'Budget Adherence Breakdown',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 10,
                child: Row(
                  children: [
                    if (stats.daysUnder > 0)
                      Expanded(
                        flex: stats.daysUnder,
                        child: Container(color: const Color(0xFF3B82F6)),
                      ),
                    if (stats.daysOnTarget > 0)
                      Expanded(
                        flex: stats.daysOnTarget,
                        child: Container(color: const Color(0xFF10B981)),
                      ),
                    if (stats.daysOver > 0)
                      Expanded(
                        flex: stats.daysOver,
                        child: Container(color: const Color(0xFFEF4444)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _legendDot('Under (<85%): ${stats.daysUnder}', const Color(0xFF3B82F6)),
                _legendDot('On Target: ${stats.daysOnTarget}', const Color(0xFF10B981)),
                _legendDot('Over (>105%): ${stats.daysOver}', const Color(0xFFEF4444)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _kpiTile(
    BuildContext context, {
    required String label,
    required String value,
    required String unit,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: theme.colorScheme.onSurface,
            ),
          ),
          Text(
            unit,
            style: TextStyle(
              fontSize: 10,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class MacroAnalyticsCard extends StatelessWidget {
  final PeriodStats stats;
  final UserProfile profile;

  const MacroAnalyticsCard({
    super.key,
    required this.stats,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasData = stats.daysLogged > 0 &&
        (stats.avgProtein + stats.avgCarbs + stats.avgFat) > 0;
    final avgP = hasData ? stats.avgProtein : 0.0;
    final avgC = hasData ? stats.avgCarbs : 0.0;
    final avgF = hasData ? stats.avgFat : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.gradientCardDecoration(
        context: context,
        borderRadius: 22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Macro Distribution & Split (${stats.periodLabel})',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 14),
          if (hasData) ...[
            SizedBox(
              height: 165,
              child: Row(
                children: [
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          PieChartData(
                            centerSpaceRadius: 42,
                            sectionsSpace: 3,
                            sections: [
                              PieChartSectionData(
                                value: stats.proteinPct > 0 ? stats.proteinPct : 1,
                                color: AppConstants.proteinColor,
                                radius: 24,
                                title: '${stats.proteinPct.round()}%',
                                titleStyle: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              PieChartSectionData(
                                value: stats.carbsPct > 0 ? stats.carbsPct : 1,
                                color: AppConstants.carbsColor,
                                radius: 24,
                                title: '${stats.carbsPct.round()}%',
                                titleStyle: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              PieChartSectionData(
                                value: stats.fatPct > 0 ? stats.fatPct : 1,
                                color: AppConstants.fatColor,
                                radius: 24,
                                title: '${stats.fatPct.round()}%',
                                titleStyle: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${stats.avgCalories.round()}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              'avg kcal',
                              style: TextStyle(
                                fontSize: 9.5,
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _splitRow('Protein', '${stats.proteinPct.round()}%', AppConstants.proteinColor),
                      const SizedBox(height: 10),
                      _splitRow('Carbs', '${stats.carbsPct.round()}%', AppConstants.carbsColor),
                      const SizedBox(height: 10),
                      _splitRow('Fat', '${stats.fatPct.round()}%', AppConstants.fatColor),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          Row(
            children: [
              _macroProgressCard(
                context,
                label: 'Protein',
                actual: avgP,
                target: profile.targetProtein,
                gradient: AppConstants.proteinGradient,
              ),
              const SizedBox(width: 10),
              _macroProgressCard(
                context,
                label: 'Carbs',
                actual: avgC,
                target: profile.targetCarbs,
                gradient: AppConstants.carbsGradient,
              ),
              const SizedBox(width: 10),
              _macroProgressCard(
                context,
                label: 'Fat',
                actual: avgF,
                target: profile.targetFat,
                gradient: AppConstants.fatGradient,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _splitRow(String label, String pct, Color color) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 8),
        Text(
          '$label  ',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        Text(
          pct,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color),
        ),
      ],
    );
  }

  Widget _macroProgressCard(
    BuildContext context, {
    required String label,
    required double actual,
    required double target,
    required List<Color> gradient,
  }) {
    final theme = Theme.of(context);
    final pct = target > 0 ? (actual / target).clamp(0.0, 1.0) : 0.0;
    final pctInt = target > 0 ? (actual / target * 100).round() : 0;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: gradient.first.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: gradient.first.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: gradient.first,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${actual.round()}g',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Stack(
                children: [
                  Container(
                    height: 5,
                    width: double.infinity,
                    color: theme.dividerColor.withValues(alpha: 0.25),
                  ),
                  FractionallySizedBox(
                    widthFactor: pct,
                    child: Container(
                      height: 5,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: gradient),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '/${target.round()}g ($pctInt%)',
              style: TextStyle(
                fontSize: 9.5,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HydrationAnalyticsCard extends StatelessWidget {
  final PeriodStats stats;
  final Map<String, DailyLog> allLogs;
  final UserProfile profile;

  const HydrationAnalyticsCard({
    super.key,
    required this.stats,
    required this.allLogs,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final goal = profile.targetWaterMl > 0 ? profile.targetWaterMl : 2500;
    final now = DateTime.now();
    final last7Days = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
    double maxWater = goal.toDouble();

    final barGroups = <BarChartGroupData>[];
    for (int i = 0; i < last7Days.length; i++) {
      final key = DateUtilsHelper.formatDateKey(last7Days[i]);
      final ml = (allLogs[key]?.waterMl ?? 0).toDouble();
      if (ml > maxWater) maxWater = ml;
      final hitGoal = ml >= goal;
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: ml,
              color: hitGoal ? const Color(0xFF10B981) : AppConstants.waterColor,
              width: 16,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.gradientCardDecoration(
        context: context,
        borderRadius: 22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('💧 ', style: TextStyle(fontSize: 18)),
              Expanded(
                child: Text(
                  'Hydration Analytics (${stats.periodLabel})',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: AppTheme.gradientBadgeDecoration(
                  gradientColors: AppConstants.waterGradient,
                ),
                child: Text(
                  '${stats.hydrationStreak}d goal streak',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppConstants.waterColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _miniStat(
                  context,
                  'Avg Daily',
                  stats.waterDaysTracked > 0
                      ? (profile.isImperial
                          ? '${UnitConverter.displayWaterOz(stats.avgWaterMl.round()).round()} oz'
                          : '${(stats.avgWaterMl / 1000).toStringAsFixed(2)} L')
                      : '--',
                  profile.isImperial
                      ? 'Goal: ${UnitConverter.displayWaterOz(goal).round()} oz'
                      : 'Goal: ${(goal / 1000).toStringAsFixed(2)} L',
                  AppConstants.waterColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _miniStat(
                  context,
                  'Goal Hit Rate',
                  stats.waterDaysTracked > 0
                      ? '${stats.waterGoalHitRate.round()}%'
                      : '--',
                  '${stats.waterGoalHitDays}/${stats.waterDaysTracked} days',
                  const Color(0xFF10B981),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 140,
            child: BarChart(
              BarChartData(
                maxY: (maxWater * 1.15).ceilToDouble(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: theme.dividerColor.withValues(alpha: 0.2),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      getTitlesWidget: (val, _) => Text(
                        '${(val / 1000).toStringAsFixed(1)}L',
                        style: TextStyle(
                          fontSize: 10,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      getTitlesWidget: (val, _) {
                        final idx = val.toInt();
                        if (idx >= 0 && idx < last7Days.length) {
                          return Text(
                            DateFormat('E').format(last7Days[idx]),
                            style: TextStyle(
                              fontSize: 10,
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: barGroups,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(
    BuildContext context,
    String label,
    String value,
    String sub,
    Color color,
  ) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: theme.colorScheme.onSurface,
            ),
          ),
          Text(
            sub,
            style: TextStyle(
              fontSize: 10,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class VitaminAnalyticsCard extends StatelessWidget {
  final PeriodStats stats;

  const VitaminAnalyticsCard({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scorePct = (stats.vitaminScore * 100).round();
    final hasData = !stats.avgMicronutrients.isEmpty;
    final badgeColors = scorePct >= 75
        ? const [Color(0xFF10B981), Color(0xFF34D399)]
        : scorePct >= 40
            ? const [Color(0xFFF59E0B), Color(0xFFFBBF24)]
            : const [Color(0xFF8B5CF6), Color(0xFFC084FC)];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.gradientCardDecoration(
        context: context,
        borderRadius: 22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('💊 ', style: TextStyle(fontSize: 18)),
              Expanded(
                child: Text(
                  'Vitamins & Minerals (${stats.periodLabel})',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: AppTheme.gradientBadgeDecoration(
                  gradientColors: badgeColors,
                ),
                child: Text(
                  '$scorePct% RDA avg',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: badgeColors.first,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!hasData)
            Text(
              'Log meals from the database or tap quick supplements on Home to track daily vitamins and minerals.',
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                height: 1.4,
              ),
            )
          else ...[
            if (stats.strongestNutrient != null && stats.lowestNutrient != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.dividerColor.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Strongest: ${stats.strongestNutrient!.emoji} ${stats.strongestNutrient!.label}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Needs Boost: ${stats.lowestNutrient!.emoji} ${stats.lowestNutrient!.label} — ${stats.lowestNutrient!.foodTip}',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            ...Micronutrients.metadata.map((meta) {
              final avg = meta.valueOf(stats.avgMicronutrients);
              final target = meta.valueOf(stats.nutrientTargets);
              final ratio = target > 0 ? (avg / target).clamp(0.0, 1.0) : 0.0;
              final pct = target > 0 ? (avg / target * 100).round() : 0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${meta.emoji} ${meta.label}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          '${Micronutrients.formatValue(avg, meta.unit)} / ${Micronutrients.formatValue(target, meta.unit)} ${meta.unit}  ($pct%)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: pct >= 100
                                ? const Color(0xFF10B981)
                                : meta.gradient.first,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: Stack(
                        children: [
                          Container(
                            height: 6,
                            width: double.infinity,
                            color: theme.dividerColor.withValues(alpha: 0.25),
                          ),
                          FractionallySizedBox(
                            widthFactor: ratio,
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: meta.gradient),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class AdaptiveEnergyCard extends StatelessWidget {
  final TdeeEstimate estimate;
  final UserProfile profile;
  final Color accentColor;
  final List<Color> gradientColors;
  final ValueChanged<double> onApplyTarget;

  const AdaptiveEnergyCard({
    super.key,
    required this.estimate,
    required this.profile,
    required this.accentColor,
    required this.gradientColors,
    required this.onApplyTarget,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final confPct = (estimate.confidence * 100).round();
    final confColors = estimate.confidence >= 0.6
        ? const [Color(0xFF10B981), Color(0xFF34D399)]
        : estimate.confidence >= 0.3
            ? const [Color(0xFFF59E0B), Color(0xFFFBBF24)]
            : const [Color(0xFF64748B), Color(0xFF94A3B8)];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.gradientCardDecoration(
        context: context,
        accentGlow: estimate.shouldRecommendAdjustment ? accentColor : null,
        isSelected: estimate.shouldRecommendAdjustment,
        borderRadius: 22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🧠 ', style: TextStyle(fontSize: 18)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Adaptive Surplus / Deficit Engine',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      'Blends formula TDEE with real-world weight trend',
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: AppTheme.gradientBadgeDecoration(
                  gradientColors: confColors,
                ),
                child: Text(
                  estimate.confidenceLabel,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: confColors.first,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _tile(
                  theme,
                  'Formula TDEE',
                  '${estimate.formulaTdee.round()}',
                  'kcal/d',
                  const Color(0xFF64748B),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _tile(
                  theme,
                  'Adaptive Burn',
                  '${estimate.blendedTdee.round()}',
                  '$confPct% conf.',
                  accentColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _tile(
                  theme,
                  'Trend Weight',
                  estimate.latestTrendWeightKg != null
                      ? UnitConverter.formatWeight(
                          estimate.latestTrendWeightKg!,
                          profile.isImperial,
                        )
                      : '--',
                  estimate.weeklyTrendChangeKg != null
                      ? '${UnitConverter.formatWeightDelta(estimate.weeklyTrendChangeKg!, profile.isImperial)}/wk'
                      : 'Need 7d+',
                  const Color(0xFF3B82F6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            estimate.explanation,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
          if (estimate.cappedBySafetyFloor ||
              estimate.cappedByMaxRate ||
              estimate.closeToGoal) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (estimate.cappedBySafetyFloor)
                  _tag('🛡️ Metabolic Floor Protected', const Color(0xFF3B82F6)),
                if (estimate.cappedByMaxRate)
                  _tag('⚖️ Body-Weight Pace Cap', const Color(0xFFF59E0B)),
                if (estimate.closeToGoal)
                  _tag('🏁 Close to Goal — Consider Taper', const Color(0xFF10B981)),
              ],
            ),
          ],
          if (estimate.shouldRecommendAdjustment) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              height: 44,
              decoration: AppTheme.gradientButtonDecoration(
                gradientColors: gradientColors,
                borderRadius: 12,
              ),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                label: Text(
                  'Apply Smart Target: ${estimate.recommendedCalories.round()} kcal/d',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                onPressed: () => onApplyTarget(estimate.recommendedCalories),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tile(
    ThemeData theme,
    String label,
    String value,
    String sub,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: theme.colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            sub,
            style: TextStyle(
              fontSize: 9.5,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class StrengthAnalyticsCard extends StatelessWidget {
  final PeriodStats stats;
  final bool isImperial;

  const StrengthAnalyticsCard({
    super.key,
    required this.stats,
    this.isImperial = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasWorkouts = stats.totalWorkouts > 0;
    final sortedMuscles = stats.setsByMuscleGroup.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxMuscleSets = sortedMuscles.isNotEmpty ? sortedMuscles.first.value : 1;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.gradientCardDecoration(
        context: context,
        borderRadius: 22,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🏋️ ', style: TextStyle(fontSize: 18)),
              Expanded(
                child: Text(
                  'Strength & Workouts (${stats.periodLabel})',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              if (hasWorkouts)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: AppTheme.gradientBadgeDecoration(
                    gradientColors: AppConstants.burnedGradient,
                  ),
                  child: Text(
                    '${stats.totalWorkouts} session(s)',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppConstants.burnedColor,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (!hasWorkouts)
            Text(
              'Tap the purple dumbbell button anytime to log exercises, sets, weight, and reps from the 133+ exercise library.',
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                height: 1.4,
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _kpi(
                    theme,
                    'Total Volume',
                    '${UnitConverter.displayWeight(stats.totalVolumeKg, isImperial).round()} ${UnitConverter.weightUnit(isImperial)}',
                    AppConstants.burnedColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _kpi(
                    theme,
                    'Working Sets',
                    '${stats.totalWorkingSets}',
                    const Color(0xFF3B82F6),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _kpi(
                    theme,
                    'Total Reps',
                    '${stats.totalWorkingReps}',
                    const Color(0xFF10B981),
                  ),
                ),
              ],
            ),
            if (sortedMuscles.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Muscle Group Focus',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 8),
              ...sortedMuscles.take(5).map((entry) {
                final ratio = (entry.value / maxMuscleSets).clamp(0.0, 1.0);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 78,
                        child: Text(
                          entry.key,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: Stack(
                            children: [
                              Container(
                                height: 7,
                                color: theme.dividerColor.withValues(alpha: 0.25),
                              ),
                              FractionallySizedBox(
                                widthFactor: ratio,
                                child: Container(
                                  height: 7,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: AppConstants.burnedGradient,
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 44,
                        child: Text(
                          '${entry.value} sets',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
            if (stats.topPRs.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Top Estimated 1RM PRs',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 6),
              ...stats.topPRs.map((pr) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      const Text('🏆 ', style: TextStyle(fontSize: 13)),
                      Expanded(
                        child: Text(
                          pr.name,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${UnitConverter.displayWeight(pr.topWeightKg, isImperial).toStringAsFixed(isImperial ? 0 : (pr.topWeightKg == pr.topWeightKg.roundToDouble() ? 0 : 1))} ${UnitConverter.weightUnit(isImperial)} × ${pr.topReps}  (1RM ~${UnitConverter.displayWeight(pr.best1RMKg, isImperial).round()} ${UnitConverter.weightUnit(isImperial)})',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFF59E0B),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ],
      ),
    );
  }

  Widget _kpi(ThemeData theme, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              color: theme.colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
