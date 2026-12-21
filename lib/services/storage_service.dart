import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';
import '../models/daily_log.dart';
import '../models/weight_entry.dart';
import '../models/food_item.dart';
import '../models/exercise_definition.dart';
import '../models/recipe.dart';
import '../models/workout_routine.dart';
import '../core/constants.dart';

class StorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // User Profile
  static Future<bool> saveProfile(UserProfile profile) async {
    await init();
    final jsonStr = jsonEncode(profile.toJson());
    return await _prefs!.setString(AppConstants.keyProfile, jsonStr);
  }

  static Future<UserProfile?> getProfile() async {
    await init();
    final jsonStr = _prefs!.getString(AppConstants.keyProfile);
    if (jsonStr == null || jsonStr.isEmpty) return null;
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return UserProfile.fromJson(map);
    } catch (e) {
      return null;
    }
  }

  // Daily Logs (stored as Map of dateKey -> DailyLog JSON)
  static Future<DailyLog> getDailyLog(String dateKey) async {
    await init();
    final allLogs = await getAllLogs();
    if (allLogs.containsKey(dateKey)) {
      return allLogs[dateKey]!;
    }
    return DailyLog(date: dateKey);
  }

  static Future<Map<String, DailyLog>> getAllLogs() async {
    await init();
    final jsonStr = _prefs!.getString(AppConstants.keyLogs);
    if (jsonStr == null || jsonStr.isEmpty) return {};
    try {
      final Map<String, dynamic> rawMap = jsonDecode(jsonStr);
      final Map<String, DailyLog> logs = {};
      rawMap.forEach((key, val) {
        logs[key] = DailyLog.fromJson(val as Map<String, dynamic>);
      });
      return logs;
    } catch (e) {
      return {};
    }
  }

  static Future<bool> saveDailyLog(DailyLog log) async {
    await init();
    final allLogs = await getAllLogs();
    allLogs[log.date] = log;
    final Map<String, dynamic> rawMap = {};
    allLogs.forEach((key, value) {
      rawMap[key] = value.toJson();
    });
    return await _prefs!.setString(AppConstants.keyLogs, jsonEncode(rawMap));
  }

  // Weight Logs
  static Future<List<WeightEntry>> getWeightEntries() async {
    await init();
    final jsonStr = _prefs!.getString(AppConstants.keyWeight);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list.map((e) => WeightEntry.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  static Future<bool> saveWeightEntries(List<WeightEntry> entries) async {
    await init();
    entries.sort((a, b) => a.date.compareTo(b.date));
    return await _prefs!.setString(
      AppConstants.keyWeight,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  static Future<bool> addWeightEntry(WeightEntry entry) async {
    await init();
    final entries = await getWeightEntries();
    // Replace if same date exists, else append
    entries.removeWhere((e) =>
        e.date.year == entry.date.year &&
        e.date.month == entry.date.month &&
        e.date.day == entry.date.day);
    entries.add(entry);
    return await saveWeightEntries(entries);
  }

  static Future<bool> deleteWeightEntry(String id) async {
    await init();
    final entries = await getWeightEntries();
    entries.removeWhere((e) => e.id == id);
    return await saveWeightEntries(entries);
  }

  // Custom Foods
  static Future<List<FoodItem>> getCustomFoods() async {
    await init();
    final jsonStr = _prefs!.getString(AppConstants.keyCustomFoods);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list
          .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  static Future<bool> saveCustomFoods(List<FoodItem> items) async {
    await init();
    return await _prefs!.setString(
      AppConstants.keyCustomFoods,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  static Future<bool> addCustomFood(FoodItem item) async {
    await init();
    final items = await getCustomFoods();
    items.removeWhere((e) => e.id == item.id);
    items.add(item);
    return await saveCustomFoods(items);
  }

  static Future<bool> deleteCustomFood(String id) async {
    await init();
    final items = await getCustomFoods();
    items.removeWhere((e) => e.id == id);
    return await saveCustomFoods(items);
  }

  // Custom Exercises
  static Future<List<ExerciseDefinition>> getCustomExercises() async {
    await init();
    final jsonStr = _prefs!.getString(AppConstants.keyCustomExercises);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list
          .map((e) => ExerciseDefinition.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  static Future<bool> saveCustomExercises(List<ExerciseDefinition> items) async {
    await init();
    return await _prefs!.setString(
      AppConstants.keyCustomExercises,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  static Future<bool> addCustomExercise(ExerciseDefinition item) async {
    await init();
    final items = await getCustomExercises();
    items.removeWhere((e) => e.id == item.id);
    items.add(item);
    return await saveCustomExercises(items);
  }

  static Future<bool> deleteCustomExercise(String id) async {
    await init();
    final items = await getCustomExercises();
    items.removeWhere((e) => e.id == id);
    return await saveCustomExercises(items);
  }

  // Recipes
  static Future<List<Recipe>> getRecipes() async {
    await init();
    final jsonStr = _prefs!.getString(AppConstants.keyRecipes);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  static Future<bool> saveRecipes(List<Recipe> items) async {
    await init();
    return await _prefs!.setString(
      AppConstants.keyRecipes,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  static Future<bool> addRecipe(Recipe recipe) async {
    await init();
    final items = await getRecipes();
    items.removeWhere((r) => r.id == recipe.id);
    items.add(recipe);
    return await saveRecipes(items);
  }

  static Future<bool> deleteRecipe(String id) async {
    await init();
    final items = await getRecipes();
    items.removeWhere((r) => r.id == id);
    return await saveRecipes(items);
  }

  // Workout Routines
  static Future<List<WorkoutRoutine>> getCustomRoutines() async {
    await init();
    final jsonStr = _prefs!.getString(AppConstants.keyRoutines);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final List<dynamic> list = jsonDecode(jsonStr);
      return list
          .map((e) => WorkoutRoutine.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  static Future<bool> saveCustomRoutines(List<WorkoutRoutine> items) async {
    await init();
    return await _prefs!.setString(
      AppConstants.keyRoutines,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  static Future<bool> addCustomRoutine(WorkoutRoutine routine) async {
    await init();
    final items = await getCustomRoutines();
    items.removeWhere((r) => r.id == routine.id);
    items.add(routine);
    return await saveCustomRoutines(items);
  }

  static Future<bool> deleteCustomRoutine(String id) async {
    await init();
    final items = await getCustomRoutines();
    items.removeWhere((r) => r.id == id);
    return await saveCustomRoutines(items);
  }

  // Backup & Restore
  static Future<String> exportBackupJson() async {
    await init();
    final profile = await getProfile();
    final logs = await getAllLogs();
    final weight = await getWeightEntries();
    final customFoods = await getCustomFoods();
    final customExercises = await getCustomExercises();
    final recipes = await getRecipes();
    final routines = await getCustomRoutines();

    final exportMap = {
      'exported_at': DateTime.now().toIso8601String(),
      'profile': profile?.toJson(),
      'logs': logs.map((k, v) => MapEntry(k, v.toJson())),
      'weight': weight.map((w) => w.toJson()).toList(),
      'customFoods': customFoods.map((f) => f.toJson()).toList(),
      'customExercises': customExercises.map((e) => e.toJson()).toList(),
      'recipes': recipes.map((r) => r.toJson()).toList(),
      'routines': routines.map((r) => r.toJson()).toList(),
    };
    return jsonEncode(exportMap);
  }

  static Future<bool> importBackupJson(String jsonString) async {
    try {
      await init();
      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      if (map.containsKey('profile') && map['profile'] != null) {
        await saveProfile(UserProfile.fromJson(map['profile']));
      }
      if (map.containsKey('logs') && map['logs'] != null) {
        await _prefs!.setString(AppConstants.keyLogs, jsonEncode(map['logs']));
      }
      if (map.containsKey('weight') && map['weight'] != null) {
        await _prefs!.setString(AppConstants.keyWeight, jsonEncode(map['weight']));
      }
      if (map.containsKey('customFoods') && map['customFoods'] != null) {
        await _prefs!.setString(
          AppConstants.keyCustomFoods,
          jsonEncode(map['customFoods']),
        );
      }
      if (map.containsKey('customExercises') && map['customExercises'] != null) {
        await _prefs!.setString(
          AppConstants.keyCustomExercises,
          jsonEncode(map['customExercises']),
        );
      }
      if (map.containsKey('recipes') && map['recipes'] != null) {
        await _prefs!.setString(
          AppConstants.keyRecipes,
          jsonEncode(map['recipes']),
        );
      }
      if (map.containsKey('routines') && map['routines'] != null) {
        await _prefs!.setString(
          AppConstants.keyRoutines,
          jsonEncode(map['routines']),
        );
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  static Future<void> clearAll() async {
    await init();
    await _prefs!.clear();
  }
}
