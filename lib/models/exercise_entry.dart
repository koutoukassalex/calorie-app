class ExerciseSet {
  final int setNumber;
  final double weightKg;
  final int reps;
  final bool isWarmup;
  final bool completed;

  const ExerciseSet({
    required this.setNumber,
    required this.weightKg,
    required this.reps,
    this.isWarmup = false,
    this.completed = true,
  });

  double get volumeKg => isWarmup ? 0.0 : weightKg * reps;

  /// Epley estimated 1-rep max (kg).
  double get estimated1RM {
    if (weightKg <= 0 || reps <= 0) return 0.0;
    if (reps == 1) return weightKg;
    return weightKg * (1.0 + reps / 30.0);
  }

  ExerciseSet copyWith({
    int? setNumber,
    double? weightKg,
    int? reps,
    bool? isWarmup,
    bool? completed,
  }) {
    return ExerciseSet(
      setNumber: setNumber ?? this.setNumber,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      isWarmup: isWarmup ?? this.isWarmup,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'setNumber': setNumber,
      'weightKg': weightKg,
      'reps': reps,
      'isWarmup': isWarmup,
      'completed': completed,
    };
  }

  factory ExerciseSet.fromJson(Map<String, dynamic> json) {
    return ExerciseSet(
      setNumber: (json['setNumber'] as num?)?.toInt() ?? 1,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0.0,
      reps: (json['reps'] as num?)?.toInt() ?? 0,
      isWarmup: json['isWarmup'] as bool? ?? false,
      completed: json['completed'] as bool? ?? true,
    );
  }
}

class ExerciseEntry {
  final String id;
  final String name;
  final int durationMinutes;
  final double caloriesBurned;
  final DateTime timestamp;
  final String? exerciseId;
  final String? muscleGroup;
  final String? equipment;
  final String? notes;
  final List<ExerciseSet> sets;

  ExerciseEntry({
    required this.id,
    required this.name,
    required this.durationMinutes,
    required this.caloriesBurned,
    DateTime? timestamp,
    this.exerciseId,
    this.muscleGroup,
    this.equipment,
    this.notes,
    List<ExerciseSet>? sets,
  })  : timestamp = timestamp ?? DateTime.now(),
        sets = sets ?? const [];

  bool get isStrengthWorkout => sets.isNotEmpty;

  List<ExerciseSet> get workingSets =>
      sets.where((s) => !s.isWarmup).toList();

  int get totalWorkingSets => workingSets.length;

  int get totalReps => workingSets.fold(0, (sum, s) => sum + s.reps);

  double get totalVolumeKg =>
      workingSets.fold(0.0, (sum, s) => sum + s.volumeKg);

  double get bestEstimated1RM {
    double best = 0.0;
    for (final s in workingSets) {
      final est = s.estimated1RM;
      if (est > best) best = est;
    }
    return best;
  }

  ExerciseSet? get bestSet {
    ExerciseSet? top;
    for (final s in workingSets) {
      if (top == null || s.estimated1RM > top.estimated1RM) {
        top = s;
      }
    }
    return top;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'durationMinutes': durationMinutes,
      'caloriesBurned': caloriesBurned,
      'timestamp': timestamp.toIso8601String(),
      if (exerciseId != null) 'exerciseId': exerciseId,
      if (muscleGroup != null) 'muscleGroup': muscleGroup,
      if (equipment != null) 'equipment': equipment,
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
      if (sets.isNotEmpty) 'sets': sets.map((s) => s.toJson()).toList(),
    };
  }

  factory ExerciseEntry.fromJson(Map<String, dynamic> json) {
    return ExerciseEntry(
      id: json['id'] as String,
      name: json['name'] as String,
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      caloriesBurned: (json['caloriesBurned'] as num).toDouble(),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      exerciseId: json['exerciseId'] as String?,
      muscleGroup: json['muscleGroup'] as String?,
      equipment: json['equipment'] as String?,
      notes: json['notes'] as String?,
      sets: (json['sets'] as List<dynamic>?)
              ?.map((s) => ExerciseSet.fromJson(s as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
