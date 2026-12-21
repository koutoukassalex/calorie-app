enum ExerciseCategory {
  strength,
  bodyweight,
  cardio,
}

class ExerciseDefinition {
  final String id;
  final String name;
  final String muscleGroup; // Chest, Back, Legs, Shoulders, Biceps, Triceps, Core, Full Body, Cardio
  final String equipment;   // Barbell, Dumbbell, Cable, Machine, Bodyweight, Kettlebell, Bands, Cardio
  final ExerciseCategory category;
  final double met;
  final String emoji;
  final String primaryMuscles;
  final String tip;

  const ExerciseDefinition({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    required this.category,
    required this.met,
    required this.emoji,
    required this.primaryMuscles,
    this.tip = '',
  });

  /// Estimate kcal burned for a session duration using standard MET formula.
  double estimateCalories({
    required double userWeightKg,
    required int durationMinutes,
  }) {
    final w = userWeightKg > 0 ? userWeightKg : 70.0;
    final mins = durationMinutes > 0 ? durationMinutes : 1;
    return ((met * 3.5 * w) / 200.0) * mins;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'muscleGroup': muscleGroup,
      'equipment': equipment,
      'category': category.name,
      'met': met,
      'emoji': emoji,
      'primaryMuscles': primaryMuscles,
      'tip': tip,
    };
  }

  factory ExerciseDefinition.fromJson(Map<String, dynamic> json) {
    final catName = json['category'] as String? ?? 'strength';
    final category = ExerciseCategory.values.firstWhere(
      (c) => c.name == catName,
      orElse: () => ExerciseCategory.strength,
    );
    return ExerciseDefinition(
      id: json['id'] as String,
      name: json['name'] as String,
      muscleGroup: json['muscleGroup'] as String? ?? 'Full Body',
      equipment: json['equipment'] as String? ?? 'Bodyweight',
      category: category,
      met: (json['met'] as num?)?.toDouble() ?? 5.0,
      emoji: json['emoji'] as String? ?? '🏋️',
      primaryMuscles: json['primaryMuscles'] as String? ?? '',
      tip: json['tip'] as String? ?? '',
    );
  }
}
