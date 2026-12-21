import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../models/daily_log.dart';
import '../models/food_entry.dart';
import '../models/exercise_entry.dart';
import '../models/exercise_definition.dart';
import '../models/weight_entry.dart';
import '../models/food_item.dart';
import '../models/micronutrients.dart';
import '../models/recipe.dart';
import '../models/workout_routine.dart';
import '../core/adaptive_tdee.dart';
import '../core/constants.dart';
import '../core/utils.dart';
import '../services/storage_service.dart';
import '../services/ai_service.dart';
import '../services/notification_service.dart';

class AppProvider extends ChangeNotifier {
  UserProfile _profile = UserProfile();
  DateTime _currentDate = DateTime.now();
  DailyLog _currentLog = DailyLog(date: DateUtilsHelper.formatDateKey(DateTime.now()));
  Map<String, DailyLog> _allLogs = {};
  List<WeightEntry> _weightLogs = [];
  List<FoodItem> _customFoods = [];
  List<ExerciseDefinition> _customExercises = [];
  List<Recipe> _recipes = [];
  List<WorkoutRoutine> _customRoutines = [];
  String _sparkTip = 'Hit your protein target and drink plenty of water today! 💧';
  bool _isLoading = true;
  int _profileRevision = 0;

  // Getters
  UserProfile get profile => _profile;
  DateTime get currentDate => _currentDate;
  DailyLog get currentLog => _currentLog;
  Map<String, DailyLog> get allLogs => _allLogs;
  List<WeightEntry> get weightLogs => _weightLogs;
  List<FoodItem> get customFoods => _customFoods;
  List<ExerciseDefinition> get customExercises => _customExercises;
  List<Recipe> get recipes => _recipes;
  List<WorkoutRoutine> get allRoutines => [
        ..._customRoutines,
        ...WorkoutRoutine.builtInRoutines,
      ];
  List<WorkoutRoutine> get customRoutines => _customRoutines;
  String get sparkTip => _sparkTip;
  bool get isLoading => _isLoading;
  int get profileRevision => _profileRevision;

  Color get currentAccentColor => AppConstants.accentColors[_profile.accentColorIndex.clamp(0, AppConstants.accentColors.length - 1)];
  List<Color> get currentAccentGradient => AppConstants.accentGradients[_profile.accentColorIndex.clamp(0, AppConstants.accentGradients.length - 1)];

  AppProvider() {
    init();
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    await StorageService.init();

    // Load Profile
    final savedProfile = await StorageService.getProfile();
    if (savedProfile != null) {
      _profile = savedProfile;
    }

    // Load Logs
    _allLogs = await StorageService.getAllLogs();
    final todayKey = DateUtilsHelper.formatDateKey(_currentDate);
    _currentLog = _allLogs[todayKey] ?? DailyLog(date: todayKey);

    // Load Weight, Custom Foods, Custom Exercises, Recipes & Routines
    _weightLogs = await StorageService.getWeightEntries();
    _customFoods = await StorageService.getCustomFoods();
    _customExercises = await StorageService.getCustomExercises();
    _recipes = await StorageService.getRecipes();
    _customRoutines = await StorageService.getCustomRoutines();

    _isLoading = false;
    notifyListeners();

    // Fetch spark tip & sync notifications in background once onboarded
    if (_profile.isOnboarded) {
      refreshSparkTip();
      NotificationService.syncReminders(_profile);
    }
  }

  // Date Navigation
  void setDate(DateTime date) {
    _currentDate = date;
    final key = DateUtilsHelper.formatDateKey(date);
    _currentLog = _allLogs[key] ?? DailyLog(date: key);
    notifyListeners();
  }

  void previousDay() {
    setDate(_currentDate.subtract(const Duration(days: 1)));
  }

  void nextDay() {
    final tomorrow = _currentDate.add(const Duration(days: 1));
    final now = DateTime.now();
    // Allow viewing up to today or future if needed
    if (tomorrow.isBefore(DateTime(now.year, now.month, now.day + 1))) {
      setDate(tomorrow);
    }
  }

  // Food Logging
  Future<void> addFood(FoodEntry entry) async {
    _currentLog.foods.add(entry);
    _allLogs[_currentLog.date] = _currentLog;
    notifyListeners();
    await StorageService.saveDailyLog(_currentLog);
  }

  Future<void> deleteFood(String id) async {
    _currentLog.foods.removeWhere((f) => f.id == id);
    _allLogs[_currentLog.date] = _currentLog;
    notifyListeners();
    await StorageService.saveDailyLog(_currentLog);
  }

  Future<void> updateFood(FoodEntry updated) async {
    final idx = _currentLog.foods.indexWhere((f) => f.id == updated.id);
    if (idx != -1) {
      _currentLog.foods[idx] = updated;
      _allLogs[_currentLog.date] = _currentLog;
      notifyListeners();
      await StorageService.saveDailyLog(_currentLog);
    }
  }

  // Custom Foods
  Future<void> addCustomFood(FoodItem item) async {
    await StorageService.addCustomFood(item);
    _customFoods = await StorageService.getCustomFoods();
    notifyListeners();
  }

  Future<void> deleteCustomFood(String id) async {
    await StorageService.deleteCustomFood(id);
    _customFoods = await StorageService.getCustomFoods();
    notifyListeners();
  }

  // Recipes
  Future<void> addRecipe(Recipe recipe) async {
    await StorageService.addRecipe(recipe);
    _recipes = await StorageService.getRecipes();
    notifyListeners();
  }

  Future<void> deleteRecipe(String id) async {
    await StorageService.deleteRecipe(id);
    _recipes = await StorageService.getRecipes();
    notifyListeners();
  }

  // Copy Meals from Previous Day
  int countMealsOnPreviousDay({MealType? mealType}) {
    final prevDate = _currentDate.subtract(const Duration(days: 1));
    final prevKey = DateUtilsHelper.formatDateKey(prevDate);
    final prevLog = _allLogs[prevKey];
    if (prevLog == null) return 0;
    if (mealType == null) return prevLog.foods.length;
    return prevLog.getFoodsForMeal(mealType).length;
  }

  Future<int> copyFromPreviousDay({MealType? mealType}) async {
    final prevDate = _currentDate.subtract(const Duration(days: 1));
    final prevKey = DateUtilsHelper.formatDateKey(prevDate);
    final prevLog = _allLogs[prevKey];
    if (prevLog == null) return 0;

    final source = mealType == null
        ? prevLog.foods
        : prevLog.getFoodsForMeal(mealType);
    if (source.isEmpty) return 0;

    final baseTs = DateTime.now().microsecondsSinceEpoch;
    for (int i = 0; i < source.length; i++) {
      final f = source[i];
      _currentLog.foods.add(
        FoodEntry(
          id: '${baseTs}_cp_$i',
          name: f.name,
          mealType: f.mealType,
          calories: f.calories,
          protein: f.protein,
          carbs: f.carbs,
          fat: f.fat,
          grams: f.grams,
          emoji: f.emoji,
          micronutrients: f.micronutrients,
        ),
      );
    }
    _allLogs[_currentLog.date] = _currentLog;
    notifyListeners();
    await StorageService.saveDailyLog(_currentLog);
    return source.length;
  }

  // Custom Routines
  Future<void> addCustomRoutine(WorkoutRoutine routine) async {
    await StorageService.addCustomRoutine(routine);
    _customRoutines = await StorageService.getCustomRoutines();
    notifyListeners();
  }

  Future<void> deleteCustomRoutine(String id) async {
    await StorageService.deleteCustomRoutine(id);
    _customRoutines = await StorageService.getCustomRoutines();
    notifyListeners();
  }

  // Exercise Logging
  Future<void> addExercise(ExerciseEntry entry) async {
    _currentLog.exercises.add(entry);
    _allLogs[_currentLog.date] = _currentLog;
    notifyListeners();
    await StorageService.saveDailyLog(_currentLog);
  }

  Future<void> deleteExercise(String id) async {
    _currentLog.exercises.removeWhere((e) => e.id == id);
    _allLogs[_currentLog.date] = _currentLog;
    notifyListeners();
    await StorageService.saveDailyLog(_currentLog);
  }

  Future<void> updateExercise(ExerciseEntry updated) async {
    final idx = _currentLog.exercises.indexWhere((e) => e.id == updated.id);
    if (idx != -1) {
      _currentLog.exercises[idx] = updated;
      _allLogs[_currentLog.date] = _currentLog;
      notifyListeners();
      await StorageService.saveDailyLog(_currentLog);
    }
  }

  // Custom Exercises
  Future<void> addCustomExercise(ExerciseDefinition item) async {
    await StorageService.addCustomExercise(item);
    _customExercises = await StorageService.getCustomExercises();
    notifyListeners();
  }

  Future<void> deleteCustomExercise(String id) async {
    await StorageService.deleteCustomExercise(id);
    _customExercises = await StorageService.getCustomExercises();
    notifyListeners();
  }

  /// Most recent logged session matching an exercise ID or name (for progressive overload pre-fill).
  ExerciseEntry? findLastExercisePerformance(String? exerciseId, String name) {
    final sortedKeys = _allLogs.keys.toList()..sort((a, b) => b.compareTo(a));
    final lowerName = name.toLowerCase();
    for (final key in sortedKeys) {
      final log = _allLogs[key];
      if (log == null) continue;
      for (final ex in log.exercises.reversed) {
        final match = (exerciseId != null && ex.exerciseId == exerciseId) ||
            ex.name.toLowerCase() == lowerName;
        if (match && ex.sets.isNotEmpty) {
          return ex;
        }
      }
    }
    return null;
  }

  /// Highest estimated 1RM (kg) ever recorded for an exercise.
  double getBestEstimated1RM(String? exerciseId, String name) {
    double best = 0.0;
    final lowerName = name.toLowerCase();
    for (final log in _allLogs.values) {
      for (final ex in log.exercises) {
        final match = (exerciseId != null && ex.exerciseId == exerciseId) ||
            ex.name.toLowerCase() == lowerName;
        if (match) {
          final est = ex.bestEstimated1RM;
          if (est > best) best = est;
        }
      }
    }
    return best;
  }

  TdeeEstimate getAdaptiveTdeeEstimate() {
    return AdaptiveTdeeEngine.estimate(
      profile: _profile,
      allLogs: _allLogs,
      weightLogs: _weightLogs,
    );
  }

  Future<void> toggleUseAdaptiveTdee(bool enabled) async {
    _profile = _profile.copyWith(useAdaptiveTdee: enabled);
    _profileRevision++;
    await StorageService.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> applySmartCaloriesTarget(double targetCalories) async {
    final safeCalories = targetCalories.clamp(1200.0, 5500.0);
    final macros = NutritionCalculator.computeMacrosForCalories(
      targetCalories: safeCalories,
      weightKg: _profile.weightKg,
      goal: _profile.goal,
      macroPreset: _profile.macroPreset,
    );

    _profile = _profile.copyWith(
      targetCalories: macros['calories']!,
      targetProtein: macros['protein']!,
      targetCarbs: macros['carbs']!,
      targetFat: macros['fat']!,
    );
    _profileRevision++;
    await StorageService.saveProfile(_profile);
    notifyListeners();
  }

  // Water Tracking
  Future<void> updateWater(int deltaMl) async {
    int updated = _currentLog.waterMl + deltaMl;
    if (updated < 0) updated = 0;
    _currentLog.waterMl = updated;
    _allLogs[_currentLog.date] = _currentLog;
    notifyListeners();
    await StorageService.saveDailyLog(_currentLog);
  }

  Future<void> setWater(int ml) async {
    _currentLog.waterMl = ml < 0 ? 0 : ml;
    _allLogs[_currentLog.date] = _currentLog;
    notifyListeners();
    await StorageService.saveDailyLog(_currentLog);
  }

  // Vitamin & Mineral Supplement Logging
  Future<void> addSupplementMicronutrients(Micronutrients delta) async {
    _currentLog.supplementMicronutrients =
        _currentLog.supplementMicronutrients + delta;
    _allLogs[_currentLog.date] = _currentLog;
    notifyListeners();
    await StorageService.saveDailyLog(_currentLog);
  }

  Future<void> setSupplementMicronutrients(Micronutrients value) async {
    _currentLog.supplementMicronutrients = value;
    _allLogs[_currentLog.date] = _currentLog;
    notifyListeners();
    await StorageService.saveDailyLog(_currentLog);
  }

  Future<void> resetSupplements() async {
    await setSupplementMicronutrients(const Micronutrients());
  }

  // Profile & Goals
  Future<void> updateProfile(UserProfile newProfile) async {
    _profile = newProfile;
    notifyListeners();
    await StorageService.saveProfile(_profile);
    await NotificationService.syncReminders(_profile);
  }

  Future<void> setUnitSystem(UnitSystem unitSystem) async {
    _profile = _profile.copyWith(unitSystem: unitSystem);
    _profileRevision++;
    notifyListeners();
    await StorageService.saveProfile(_profile);
  }

  Future<void> toggleTheme() async {
    _profile = _profile.copyWith(isDarkMode: !_profile.isDarkMode);
    notifyListeners();
    await StorageService.saveProfile(_profile);
  }

  Future<void> setAccentColor(int index) async {
    _profile = _profile.copyWith(accentColorIndex: index);
    notifyListeners();
    await StorageService.saveProfile(_profile);
  }

  // Weight & Pace Logging
  Future<void> logWeight(
    double weightKg, {
    String? note,
    String? feeling,
    DateTime? date,
  }) async {
    final entryDate = date ?? _currentDate;
    final entry = WeightEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      weightKg: weightKg,
      date: entryDate,
      note: note,
      feeling: feeling,
    );
    await StorageService.addWeightEntry(entry);
    _weightLogs = await StorageService.getWeightEntries();

    // If starting weight not set, initialize it
    if (_profile.startWeightKg <= 0) {
      _profile = _profile.copyWith(startWeightKg: weightKg);
    }

    // Use the chronologically latest entry so backfilled historical logs
    // do not overwrite the user's current weight or recalibrate targets.
    final latestWeight =
        _weightLogs.isNotEmpty ? _weightLogs.last.weightKg : weightKg;
    _profile = _profile.copyWith(weightKg: latestWeight);

    // If autoSyncTargets is enabled, dynamically adjust targets using adaptive TDEE when available
    if (_profile.autoSyncTargets) {
      final tdeeEst = AdaptiveTdeeEngine.estimate(
        profile: _profile,
        allLogs: _allLogs,
        weightLogs: _weightLogs,
      );
      final newTargets = NutritionCalculator.calculateTargets(
        gender: _profile.gender,
        weightKg: latestWeight,
        heightCm: _profile.heightCm,
        age: _profile.age,
        activityLevel: _profile.activityLevel,
        goal: _profile.goal,
        weeklyRateKg: _profile.weeklyRateKg,
        overrideTdee: _profile.useAdaptiveTdee ? tdeeEst.blendedTdee : null,
        macroPreset: _profile.macroPreset,
      );

      _profile = _profile.copyWith(
        targetCalories: newTargets['calories'] ?? _profile.targetCalories,
        targetProtein: newTargets['protein'] ?? _profile.targetProtein,
        targetCarbs: newTargets['carbs'] ?? _profile.targetCarbs,
        targetFat: newTargets['fat'] ?? _profile.targetFat,
      );
    }

    _profileRevision++;
    await StorageService.saveProfile(_profile);
    notifyListeners();
  }

  Future<void> deleteWeight(String id) async {
    await StorageService.deleteWeightEntry(id);
    _weightLogs = await StorageService.getWeightEntries();
    if (_weightLogs.isNotEmpty) {
      final newW = _weightLogs.last.weightKg;
      _profile = _profile.copyWith(weightKg: newW);
      if (_profile.autoSyncTargets) {
        final newTargets = NutritionCalculator.calculateTargets(
          gender: _profile.gender,
          weightKg: newW,
          heightCm: _profile.heightCm,
          age: _profile.age,
          activityLevel: _profile.activityLevel,
          goal: _profile.goal,
          weeklyRateKg: _profile.weeklyRateKg,
          macroPreset: _profile.macroPreset,
        );
        _profile = _profile.copyWith(
          targetCalories: newTargets['calories'] ?? _profile.targetCalories,
          targetProtein: newTargets['protein'] ?? _profile.targetProtein,
          targetCarbs: newTargets['carbs'] ?? _profile.targetCarbs,
          targetFat: newTargets['fat'] ?? _profile.targetFat,
        );
      }
      _profileRevision++;
      await StorageService.saveProfile(_profile);
    }
    notifyListeners();
  }

  Future<Map<String, double>> recalculateAndSyncTargets({
    double? weightKg,
    double? heightCm,
    int? age,
    String? gender,
    ActivityLevel? activityLevel,
    GoalType? goal,
    double? weeklyRateKg,
    double? targetWeightKg,
    double? startWeightKg,
    MacroPreset? macroPreset,
    bool notify = true,
  }) async {
    final w = weightKg ?? _profile.weightKg;
    final h = heightCm ?? _profile.heightCm;
    final a = age ?? _profile.age;
    final g = gender ?? _profile.gender;
    final act = activityLevel ?? _profile.activityLevel;
    final gl = goal ?? _profile.goal;
    final rate = weeklyRateKg ?? _profile.weeklyRateKg;
    final preset = macroPreset ?? _profile.macroPreset;

    final tdeeEst = AdaptiveTdeeEngine.estimate(
      profile: _profile.copyWith(
        weightKg: w,
        heightCm: h,
        age: a,
        gender: g,
        activityLevel: act,
        goal: gl,
        weeklyRateKg: rate,
        macroPreset: preset,
      ),
      allLogs: _allLogs,
      weightLogs: _weightLogs,
    );

    final newTargets = NutritionCalculator.calculateTargets(
      gender: g,
      weightKg: w,
      heightCm: h,
      age: a,
      activityLevel: act,
      goal: gl,
      weeklyRateKg: rate,
      overrideTdee: _profile.useAdaptiveTdee && tdeeEst.observedTdee != null
          ? tdeeEst.blendedTdee
          : null,
      macroPreset: preset,
    );

    _profile = _profile.copyWith(
      weightKg: w,
      heightCm: h,
      age: a,
      gender: g,
      activityLevel: act,
      goal: gl,
      weeklyRateKg: rate,
      macroPreset: preset,
      targetWeightKg: targetWeightKg ?? _profile.targetWeightKg,
      startWeightKg: startWeightKg ?? _profile.startWeightKg,
      targetCalories: newTargets['calories'] ?? _profile.targetCalories,
      targetProtein: newTargets['protein'] ?? _profile.targetProtein,
      targetCarbs: newTargets['carbs'] ?? _profile.targetCarbs,
      targetFat: newTargets['fat'] ?? _profile.targetFat,
    );

    await StorageService.saveProfile(_profile);
    if (notify) {
      notifyListeners();
    }
    return newTargets;
  }

  Future<void> toggleAutoSyncTargets(bool enabled) async {
    _profile = _profile.copyWith(autoSyncTargets: enabled);
    if (enabled) {
      await recalculateAndSyncTargets();
    } else {
      await StorageService.saveProfile(_profile);
      notifyListeners();
    }
  }

  Future<void> updateWeeklyRate(double newRateKg) async {
    await recalculateAndSyncTargets(weeklyRateKg: newRateKg);
  }

  // AI Spark Tip
  Future<void> refreshSparkTip() async {
    try {
      final tip = await AIService.getDailySparkTip(
        profile: _profile,
        todayLog: _currentLog,
      );
      _sparkTip = tip;
      notifyListeners();
    } catch (_) {}
  }

  // Backup & Reset
  Future<String> exportBackup() async {
    return await StorageService.exportBackupJson();
  }

  Future<bool> importBackup(String jsonStr) async {
    final success = await StorageService.importBackupJson(jsonStr);
    if (success) {
      _profileRevision++;
      await init();
    }
    return success;
  }

  Future<void> resetAll() async {
    await StorageService.clearAll();
    _profile = UserProfile();
    _allLogs.clear();
    _weightLogs.clear();
    _customFoods.clear();
    _customExercises.clear();
    _recipes.clear();
    _customRoutines.clear();
    _profileRevision++;
    await NotificationService.syncReminders(_profile);
    final todayKey = DateUtilsHelper.formatDateKey(DateTime.now());
    _currentLog = DailyLog(date: todayKey);
    notifyListeners();
  }
}
