import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../models/food_entry.dart';
import '../../models/exercise_entry.dart';
import '../../models/micronutrients.dart';
import 'widgets/ai_spark_card.dart';
import 'widgets/calorie_ring.dart';
import 'widgets/budget_math_row.dart';
import 'widgets/macro_bars.dart';
import 'widgets/water_tracker.dart';
import 'widgets/vitamin_tracker.dart';
import 'widgets/quick_add_row.dart';
import 'widgets/meal_section.dart';
import 'widgets/calendar_sheet.dart';
import '../log/add_food_modal.dart';
import '../log/add_exercise_modal.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback? onNavigateToStats;
  final VoidCallback? onNavigateToProfile;

  const HomeScreen({
    super.key,
    this.onNavigateToStats,
    this.onNavigateToProfile,
  });

  void _showAddFoodModal(BuildContext context, MealType mealType) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddFoodModal(
        initialMeal: mealType,
        customFoods: appProvider.customFoods,
        onSaveCustomFood: (item) => appProvider.addCustomFood(item),
        onDeleteCustomFood: (id) => appProvider.deleteCustomFood(id),
        recipes: appProvider.recipes,
        onSaveRecipe: (r) => appProvider.addRecipe(r),
        onDeleteRecipe: (id) => appProvider.deleteRecipe(id),
        isImperial: appProvider.profile.isImperial,
        onAddFood: (entry) {
          appProvider.addFood(entry);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Logged ${entry.name} (${entry.calories.round()} kcal)'),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  void _showEditFoodModal(BuildContext context, FoodEntry entry) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditFoodSheet(
        entry: entry,
        onSave: (updated) => appProvider.updateFood(updated),
      ),
    );
  }

  void _showAddExerciseModal(BuildContext context, {ExerciseEntry? initialEntry}) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddExerciseModal(
        profile: appProvider.profile,
        customExercises: appProvider.customExercises,
        routines: appProvider.allRoutines,
        initialEntry: initialEntry,
        onSaveCustomExercise: (ex) => appProvider.addCustomExercise(ex),
        onDeleteCustomExercise: (id) => appProvider.deleteCustomExercise(id),
        onSaveCustomRoutine: (r) => appProvider.addCustomRoutine(r),
        onDeleteCustomRoutine: (id) => appProvider.deleteCustomRoutine(id),
        findLastPerformance: (id, name) =>
            appProvider.findLastExercisePerformance(id, name),
        getBest1RM: (id, name) => appProvider.getBestEstimated1RM(id, name),
        onAddExercise: (entry) {
          if (initialEntry != null) {
            appProvider.updateExercise(entry);
          } else {
            appProvider.addExercise(entry);
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                entry.isStrengthWorkout
                    ? '${initialEntry != null ? "Updated" : "Logged"} ${entry.name}: ${entry.totalWorkingSets} sets • ${entry.totalVolumeKg.round()} kg vol (-${entry.caloriesBurned.round()} kcal)'
                    : '${initialEntry != null ? "Updated" : "Logged"} workout: ${entry.name} (-${entry.caloriesBurned.round()} kcal)',
              ),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  void _showCalendar(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CalendarSheet(
        selectedDate: appProvider.currentDate,
        allLogs: appProvider.allLogs,
        onSelectDate: (date) {
          appProvider.setDate(date);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Consumer<AppProvider>(
      builder: (context, appProvider, _) {
        final profile = appProvider.profile;
        final log = appProvider.currentLog;
        final accentColor = appProvider.currentAccentColor;
        final currentDate = appProvider.currentDate;
        final now = DateTime.now();
        final isToday = currentDate.year == now.year &&
            currentDate.month == now.month &&
            currentDate.day == now.day;

        return Scaffold(
          body: SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Top App Bar / Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Row 1: Greeting + Theme Toggle + Avatar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateUtilsHelper.getGreeting(),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  profile.name.isNotEmpty ? profile.name : 'Alex',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                // Dumbbell Quick Workout Button
                                IconButton(
                                  icon: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF8B5CF6)
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.fitness_center_rounded,
                                      size: 18,
                                      color: Color(0xFF8B5CF6),
                                    ),
                                  ),
                                  tooltip: 'Log Workout',
                                  onPressed: () => _showAddExerciseModal(context),
                                ),
                                // Theme Toggle Button
                                IconButton(
                                  icon: Icon(
                                    isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                                    size: 22,
                                    color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                                  ),
                                  tooltip: 'Toggle Theme',
                                  onPressed: () => appProvider.toggleTheme(),
                                ),
                                const SizedBox(width: 4),
                                // Avatar Circle
                                GestureDetector(
                                  onTap: onNavigateToProfile,
                                  child: Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: appProvider.currentAccentGradient,
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: appProvider.currentAccentGradient.first.withValues(alpha: 0.35),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        profile.name.isNotEmpty
                                            ? profile.name[0].toUpperCase()
                                            : 'A',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Row 2: Date Selector Pill
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: theme.dividerColor.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.chevron_left, size: 22),
                                onPressed: () => appProvider.previousDay(),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                              ),
                              GestureDetector(
                                onTap: () => _showCalendar(context),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_month,
                                        size: 16,
                                        color: accentColor,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        DateUtilsHelper.formatFriendly(currentDate),
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: accentColor,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        size: 18,
                                        color: accentColor,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.chevron_right,
                                  size: 22,
                                  color: isToday
                                      ? theme.disabledColor
                                      : theme.colorScheme.onSurface,
                                ),
                                onPressed: isToday ? null : () => appProvider.nextDay(),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Main Content Stream
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // AI Daily Spark Card
                      AISparkCard(
                        tip: appProvider.sparkTip,
                        onRefresh: () => appProvider.refreshSparkTip(),
                        accentColor: accentColor,
                        gradientColors: appProvider.currentAccentGradient,
                      ),

                      const SizedBox(height: 20),

                      // Calorie Ring (Tap opens detailed Stats)
                      GestureDetector(
                        onTap: onNavigateToStats,
                        child: CalorieRing(
                          consumed: log.totalCalories,
                          goal: profile.targetCalories,
                          burned: log.totalBurnedCalories,
                          accentColor: accentColor,
                          gradientColors: appProvider.currentAccentGradient,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Budget Math Row
                      BudgetMathRow(
                        goal: profile.targetCalories,
                        food: log.totalCalories,
                        burned: log.totalBurnedCalories,
                      ),

                      const SizedBox(height: 16),

                      // Macro Bars
                      MacroBars(
                        currentProtein: log.totalProtein,
                        targetProtein: profile.targetProtein,
                        currentCarbs: log.totalCarbs,
                        targetCarbs: profile.targetCarbs,
                        currentFat: log.totalFat,
                        targetFat: profile.targetFat,
                      ),

                      const SizedBox(height: 16),

                      // Water Tracker
                      WaterTrackerWidget(
                        currentMl: log.waterMl,
                        targetMl: profile.targetWaterMl,
                        isImperial: profile.isImperial,
                        onAddWater: (ml) => appProvider.updateWater(ml),
                        onSetWater: (ml) => appProvider.setWater(ml),
                        onResetWater: () {
                          final previous = log.waterMl;
                          appProvider.setWater(0);
                          if (previous > 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Water log reset to 0 ml'),
                                behavior: SnackBarBehavior.floating,
                                action: SnackBarAction(
                                  label: 'Undo',
                                  onPressed: () => appProvider.setWater(previous),
                                ),
                              ),
                            );
                          }
                        },
                      ),

                      const SizedBox(height: 16),

                      // Vitamins & Minerals Tracker
                      VitaminTrackerCard(
                        current: log.totalMicronutrients,
                        targets: Micronutrients.dailyTargetsFor(profile.gender),
                        hasSupplements: !log.supplementMicronutrients.isEmpty,
                        onAddSupplement: (delta) {
                          appProvider.addSupplementMicronutrients(delta);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Supplement logged!'),
                              behavior: SnackBarBehavior.floating,
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        onResetSupplements: () {
                          final previous = log.supplementMicronutrients;
                          appProvider.resetSupplements();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Today\'s supplements cleared'),
                              behavior: SnackBarBehavior.floating,
                              action: SnackBarAction(
                                label: 'Undo',
                                onPressed: () => appProvider
                                    .setSupplementMicronutrients(previous),
                              ),
                            ),
                          );
                        },
                        onViewStats: onNavigateToStats,
                      ),

                      const SizedBox(height: 16),

                      // Quick Add Row
                      QuickAddRow(
                        onQuickAdd: (food) {
                          appProvider.addFood(food);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Quick added ${food.name}!'),
                              behavior: SnackBarBehavior.floating,
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 20),

                      // Workouts & Exercises Card if any
                      if (log.exercises.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: AppTheme.gradientCardDecoration(
                            context: context,
                            borderRadius: 18,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Text('🏃', style: TextStyle(fontSize: 18)),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Workouts & Exercise',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '-${log.totalBurnedCalories.round()} kcal',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF8B5CF6),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ...log.exercises.map((ex) {
                                return InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => _showAddExerciseModal(
                                    context,
                                    initialEntry: ex,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                ex.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                ex.isStrengthWorkout
                                                    ? '${ex.totalWorkingSets} sets • ${ex.totalReps} reps • ${UnitConverter.displayWeight(ex.totalVolumeKg, profile.isImperial).round()} ${UnitConverter.weightUnit(profile.isImperial)} vol${ex.bestEstimated1RM > 0 ? " • 1RM ~${UnitConverter.displayWeight(ex.bestEstimated1RM, profile.isImperial).round()} ${UnitConverter.weightUnit(profile.isImperial)}" : ""}'
                                                    : '${ex.durationMinutes} mins${ex.muscleGroup != null ? " • ${ex.muscleGroup}" : ""}',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color: theme
                                                      .colorScheme.onSurface
                                                      .withValues(alpha: 0.6),
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '-${ex.caloriesBurned.round()} kcal',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12.5,
                                            color: Color(0xFF8B5CF6),
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline,
                                              size: 18, color: Colors.red),
                                          onPressed: () =>
                                              appProvider.deleteExercise(ex.id),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],

                      // Section Title for Meals
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Today's Meals",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: -0.3,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          if (appProvider.countMealsOnPreviousDay() > 0)
                            TextButton.icon(
                              icon: const Icon(Icons.copy_all_rounded, size: 15),
                              label: const Text('Copy Yest.',
                                  style: TextStyle(fontSize: 12)),
                              onPressed: () async {
                                final count =
                                    await appProvider.copyFromPreviousDay();
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Copied $count food item(s) from yesterday!',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                            ),
                          TextButton.icon(
                            icon: const Icon(Icons.fitness_center, size: 16),
                            label: const Text('Workout',
                                style: TextStyle(fontSize: 12)),
                            onPressed: () => _showAddExerciseModal(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Meals: Breakfast, Lunch, Dinner, Snacks
                      for (final meal in MealType.values)
                        MealSection(
                          mealType: meal,
                          foods: log.getFoodsForMeal(meal),
                          previousDayCount:
                              appProvider.countMealsOnPreviousDay(mealType: meal),
                          onCopyPreviousDay: () async {
                            final count = await appProvider.copyFromPreviousDay(
                              mealType: meal,
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Copied $count ${meal.displayName} item(s) from yesterday!',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          onDelete: (id) => appProvider.deleteFood(id),
                          onEdit: (entry) => _showEditFoodModal(context, entry),
                          onAddFood: () => _showAddFoodModal(context, meal),
                        ),

                      // Extra spacing for floating bottom bar
                      const SizedBox(height: 100),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EditFoodSheet extends StatefulWidget {
  final FoodEntry entry;
  final ValueChanged<FoodEntry> onSave;

  const _EditFoodSheet({
    required this.entry,
    required this.onSave,
  });

  @override
  State<_EditFoodSheet> createState() => _EditFoodSheetState();
}

class _EditFoodSheetState extends State<_EditFoodSheet> {
  late final double _baseGrams;
  late double _newGrams;
  late MealType _newMeal;
  late final TextEditingController _gramsController;

  @override
  void initState() {
    super.initState();
    _baseGrams = widget.entry.grams > 0 ? widget.entry.grams : 100.0;
    _newGrams = _baseGrams;
    _newMeal = widget.entry.mealType;
    _gramsController =
        TextEditingController(text: _baseGrams.round().toString());
  }

  @override
  void dispose() {
    _gramsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final factor = _newGrams / _baseGrams;
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(entry.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Edit ${entry.name}',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<MealType>(
            key: ValueKey('edit_meal_${_newMeal.name}'),
            initialValue: _newMeal,
            decoration: const InputDecoration(labelText: 'Meal'),
            items: MealType.values.map((m) {
              return DropdownMenuItem(
                value: m,
                child: Text('${m.emoji} ${m.displayName}'),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _newMeal = val);
            },
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _gramsController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Portion',
              suffixText: 'g',
            ),
            onChanged: (val) {
              final parsed = double.tryParse(val);
              if (parsed != null && parsed > 0) {
                setState(() => _newGrams = parsed);
              }
            },
          ),
          const SizedBox(height: 12),
          Text(
            '${(entry.calories * factor).round()} kcal  •  P: ${(entry.protein * factor).round()}g  C: ${(entry.carbs * factor).round()}g  F: ${(entry.fat * factor).round()}g',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Save Changes'),
              onPressed: () {
                final updated = FoodEntry(
                  id: entry.id,
                  name: entry.name,
                  mealType: _newMeal,
                  calories: entry.calories * factor,
                  protein: entry.protein * factor,
                  carbs: entry.carbs * factor,
                  fat: entry.fat * factor,
                  grams: _newGrams,
                  emoji: entry.emoji,
                  timestamp: entry.timestamp,
                  micronutrients: entry.micronutrients.scale(factor),
                );
                widget.onSave(updated);
                Navigator.pop(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}
