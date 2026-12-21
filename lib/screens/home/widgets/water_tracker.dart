import 'package:flutter/material.dart';
import '../../../core/constants.dart';
import '../../../core/theme.dart';
import '../../../core/utils.dart';

class WaterTrackerWidget extends StatelessWidget {
  final int currentMl;
  final int targetMl;
  final bool isImperial;
  final ValueChanged<int> onAddWater;
  final ValueChanged<int> onSetWater;
  final VoidCallback onResetWater;

  const WaterTrackerWidget({
    super.key,
    required this.currentMl,
    required this.targetMl,
    this.isImperial = false,
    required this.onAddWater,
    required this.onSetWater,
    required this.onResetWater,
  });

  void _showCustomAmountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => _CustomWaterDialog(
        isImperial: isImperial,
        onAddWater: onAddWater,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final safeTarget = targetMl > 0 ? targetMl : 2500;
    final double progress = (currentMl / safeTarget).clamp(0.0, 1.0);
    final int percent = ((currentMl / safeTarget) * 100).round();
    final int cupsCount = (currentMl / 250).floor();
    final int targetCups = (safeTarget / 250).ceil();
    final int visibleCups = targetCups.clamp(1, 16);
    final bool isGoalMet = currentMl >= safeTarget;
    final activeGradient = isGoalMet
        ? const [Color(0xFF10B981), Color(0xFF34D399)]
        : AppConstants.waterGradient;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.gradientCardDecoration(
        context: context,
        accentGlow: isGoalMet ? const Color(0xFF10B981) : null,
        isSelected: isGoalMet,
        borderRadius: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: activeGradient),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('💧', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hydration',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      isImperial
                          ? '${UnitConverter.formatWater(currentMl, true)} / ${UnitConverter.formatWater(safeTarget, true)} ($cupsCount/$targetCups cups)'
                          : '$currentMl / $safeTarget ml ($cupsCount/$targetCups cups)',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: activeGradient.first,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: AppTheme.gradientBadgeDecoration(
                  gradientColors: activeGradient,
                ),
                child: Text(
                  isGoalMet ? 'Goal Met ✓' : '$percent%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: activeGradient.first,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                onPressed: onResetWater,
                tooltip: 'Reset water',
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Gradient Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Stack(
              children: [
                Container(
                  height: 10,
                  width: double.infinity,
                  color: theme.dividerColor.withValues(alpha: 0.25),
                ),
                FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: activeGradient),
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: activeGradient.first.withValues(alpha: 0.35),
                          blurRadius: 6,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Interactive Cup Droplet Row (tap cup #k to set k * 250 ml)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...List.generate(visibleCups, (i) {
                final cupNum = i + 1;
                final isFilled = cupNum <= cupsCount;
                return GestureDetector(
                  onTap: () {
                    final target = cupNum == cupsCount
                        ? (cupNum - 1) * 250
                        : cupNum * 250;
                    onSetWater(target);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      gradient: isFilled
                          ? LinearGradient(
                              colors: activeGradient,
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isFilled
                          ? null
                          : theme.scaffoldBackgroundColor.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isFilled
                            ? Colors.transparent
                            : theme.dividerColor.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Icon(
                      isFilled
                          ? Icons.water_drop_rounded
                          : Icons.water_drop_outlined,
                      size: 14,
                      color: isFilled
                          ? Colors.white
                          : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                );
              }),
              if (targetCups > visibleCups)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    '+${targetCups - visibleCups}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          // Action Controls: -250 | +250 | +500 | Custom
          Row(
            children: [
              OutlinedButton(
                onPressed: currentMl > 0 ? () => onAddWater(-250) : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppConstants.waterColor,
                  side: BorderSide(
                    color: AppConstants.waterColor.withValues(alpha: 0.5),
                  ),
                  minimumSize: const Size(44, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Icon(Icons.remove_rounded, size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 40,
                  decoration: AppTheme.gradientButtonDecoration(
                    gradientColors: activeGradient,
                    borderRadius: 12,
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => onAddWater(isImperial ? 237 : 250),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: Text(isImperial ? '8 oz' : '250 ml'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.zero,
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton.icon(
                    onPressed: () => onAddWater(isImperial ? 473 : 500),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: Text(isImperial ? '16 oz' : '500 ml'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: activeGradient.first,
                      side: BorderSide(color: activeGradient.first),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => _showCustomAmountDialog(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: activeGradient.first,
                  side: BorderSide(
                    color: activeGradient.first.withValues(alpha: 0.5),
                  ),
                  minimumSize: const Size(44, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Icon(Icons.tune_rounded, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CustomWaterDialog extends StatefulWidget {
  final bool isImperial;
  final ValueChanged<int> onAddWater;

  const _CustomWaterDialog({
    required this.isImperial,
    required this.onAddWater,
  });

  @override
  State<_CustomWaterDialog> createState() => _CustomWaterDialogState();
}

class _CustomWaterDialogState extends State<_CustomWaterDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.isImperial ? '12' : '330',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final val = double.tryParse(_controller.text.trim());
    if (val != null && val > 0) {
      final ml = widget.isImperial
          ? UnitConverter.flOzToMl(val)
          : val.round();
      widget.onAddWater(ml);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Text('💧 '),
          Text('Add Custom Water'),
        ],
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: 'Amount',
          suffixText: widget.isImperial ? 'fl oz' : 'ml',
          hintText: widget.isImperial ? 'e.g. 12, 16, 32' : 'e.g. 330, 750, 1000',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppConstants.waterColor,
            foregroundColor: Colors.white,
          ),
          onPressed: _submit,
          child: const Text('Add Water'),
        ),
      ],
    );
  }
}
