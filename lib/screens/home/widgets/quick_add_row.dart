import 'package:flutter/material.dart';
import '../../../core/theme.dart';
import '../../../models/food_entry.dart';
import '../../../models/micronutrients.dart';

class _QuickItem {
  final String name;
  final String emoji;
  final double cal;
  final double p;
  final double c;
  final double f;
  final double g;
  final Micronutrients micronutrients;

  const _QuickItem({
    required this.name,
    required this.emoji,
    required this.cal,
    required this.p,
    required this.c,
    required this.f,
    required this.g,
    this.micronutrients = const Micronutrients(),
  });
}

class QuickAddRow extends StatelessWidget {
  final Function(FoodEntry) onQuickAdd;

  const QuickAddRow({
    super.key,
    required this.onQuickAdd,
  });

  static const List<_QuickItem> _quickItems = [
    _QuickItem(
      name: 'Banana',
      emoji: '🍌',
      cal: 105.0,
      p: 1.3,
      c: 27.0,
      f: 0.3,
      g: 118.0,
      micronutrients: Micronutrients(
        vitaminA: 3.5,
        vitaminC: 10.3,
        vitaminE: 0.1,
        folate: 23.6,
        iron: 0.3,
        calcium: 5.9,
        potassium: 422.4,
        fiber: 3.1,
      ),
    ),
    _QuickItem(
      name: '2 Boiled Eggs',
      emoji: '🥚',
      cal: 143.0,
      p: 13.0,
      c: 0.7,
      f: 10.0,
      g: 100.0,
      micronutrients: Micronutrients(
        vitaminA: 160.0,
        vitaminD: 2.0,
        vitaminE: 1.0,
        vitaminB12: 0.9,
        folate: 47.0,
        iron: 1.8,
        calcium: 56.0,
        potassium: 138.0,
      ),
    ),
    _QuickItem(
      name: 'Whey Scoop',
      emoji: '💪',
      cal: 120.0,
      p: 24.0,
      c: 2.5,
      f: 1.5,
      g: 30.0,
      micronutrients: Micronutrients(
        vitaminB12: 0.3,
        calcium: 120.0,
        iron: 0.2,
        potassium: 150.0,
      ),
    ),
    _QuickItem(
      name: 'Black Coffee',
      emoji: '☕',
      cal: 2.0,
      p: 0.3,
      c: 0.0,
      f: 0.0,
      g: 240.0,
      micronutrients: Micronutrients(potassium: 117.6),
    ),
    _QuickItem(
      name: 'Greek Yogurt',
      emoji: '🥛',
      cal: 100.0,
      p: 17.0,
      c: 6.0,
      f: 0.7,
      g: 170.0,
      micronutrients: Micronutrients(
        vitaminA: 3.4,
        vitaminB12: 1.4,
        folate: 11.9,
        iron: 0.2,
        calcium: 187.0,
        potassium: 239.7,
      ),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Quick Add',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            Text(
              'Tap to log',
              style: TextStyle(
                fontSize: 11,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _quickItems.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final item = _quickItems[idx];
              return InkWell(
                onTap: () {
                  final entry = FoodEntry(
                    id: '${DateTime.now().microsecondsSinceEpoch}_$idx',
                    name: item.name,
                    mealType: MealType.snacks,
                    calories: item.cal,
                    protein: item.p,
                    carbs: item.c,
                    fat: item.f,
                    grams: item.g,
                    emoji: item.emoji,
                    micronutrients: item.micronutrients,
                  );
                  onQuickAdd(entry);
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: AppTheme.gradientCardDecoration(
                    context: context,
                    borderRadius: 20,
                  ),
                  child: Row(
                    children: [
                      Text(item.emoji, style: const TextStyle(fontSize: 15)),
                      const SizedBox(width: 6),
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${item.cal.round()} kcal',
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
