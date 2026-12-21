import 'package:flutter/material.dart';
import '../../../core/theme.dart';
import '../../../models/micronutrients.dart';

class VitaminTrackerCard extends StatefulWidget {
  final Micronutrients current;
  final Micronutrients targets;
  final bool hasSupplements;
  final ValueChanged<Micronutrients> onAddSupplement;
  final VoidCallback onResetSupplements;
  final VoidCallback? onViewStats;

  const VitaminTrackerCard({
    super.key,
    required this.current,
    required this.targets,
    required this.hasSupplements,
    required this.onAddSupplement,
    required this.onResetSupplements,
    this.onViewStats,
  });

  @override
  State<VitaminTrackerCard> createState() => _VitaminTrackerCardState();
}

class _VitaminTrackerCardState extends State<VitaminTrackerCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final score = (widget.current.overallScore(widget.targets) * 100).round();
    final items = _expanded
        ? Micronutrients.metadata
        : Micronutrients.metadata.take(4).toList();
    final badgeColors = score >= 75
        ? const [Color(0xFF10B981), Color(0xFF34D399)]
        : score >= 40
            ? const [Color(0xFFF59E0B), Color(0xFFFBBF24)]
            : const [Color(0xFF8B5CF6), Color(0xFFC084FC)];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.gradientCardDecoration(
        context: context,
        borderRadius: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: badgeColors),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('💊', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vitamins & Minerals',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      'From food & logged supplements',
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: AppTheme.gradientBadgeDecoration(
                  gradientColors: badgeColors,
                ),
                child: Text(
                  '$score% daily',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: badgeColors.first,
                  ),
                ),
              ),
              if (widget.hasSupplements) ...[
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Clear today\'s supplements',
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                  onPressed: widget.onResetSupplements,
                ),
              ],
            ],
          ),

          const SizedBox(height: 16),

          // Nutrient Progress Bars (2-column compact grid for clean readability)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 10,
              mainAxisExtent: 50,
            ),
            itemBuilder: (context, index) {
              final meta = items[index];
              final actual = meta.valueOf(widget.current);
              final target = meta.valueOf(widget.targets);
              final pct = target > 0 ? (actual / target).clamp(0.0, 1.0) : 0.0;
              final pctInt = target > 0 ? (actual / target * 100).round() : 0;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '${meta.emoji} ${meta.shortLabel}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurface,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '$pctInt%',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: pctInt >= 100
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
                          widthFactor: pct,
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
                  const SizedBox(height: 3),
                  Text(
                    '${Micronutrients.formatValue(actual, meta.unit)} / ${Micronutrients.formatValue(target, meta.unit)} ${meta.unit}',
                    style: TextStyle(
                      fontSize: 9.5,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 12),

          // Quick Supplement Chips
          Text(
            'Quick Log Supplements',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: Micronutrients.supplementPresets.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final preset = Micronutrients.supplementPresets[idx];
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => widget.onAddSupplement(preset.nutrients),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: theme.dividerColor.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(preset.emoji, style: const TextStyle(fontSize: 13)),
                        const SizedBox(width: 4),
                        Text(
                          '+ ${preset.label}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 6),

          // Expand / View Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  visualDensity: VisualDensity.compact,
                ),
                icon: Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                ),
                label: Text(
                  _expanded ? 'Show fewer' : 'Show all 10 nutrients',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                onPressed: () => setState(() => _expanded = !_expanded),
              ),
              if (widget.onViewStats != null)
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: widget.onViewStats,
                  child: const Text(
                    'Full Stats →',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
