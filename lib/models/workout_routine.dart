class RoutineExerciseItem {
  final String exerciseId;
  final String name;
  final int targetSets;
  final int targetReps;
  final double defaultWeightKg;

  const RoutineExerciseItem({
    required this.exerciseId,
    required this.name,
    this.targetSets = 3,
    this.targetReps = 10,
    this.defaultWeightKg = 20.0,
  });

  Map<String, dynamic> toJson() {
    return {
      'exerciseId': exerciseId,
      'name': name,
      'targetSets': targetSets,
      'targetReps': targetReps,
      'defaultWeightKg': defaultWeightKg,
    };
  }

  factory RoutineExerciseItem.fromJson(Map<String, dynamic> json) {
    return RoutineExerciseItem(
      exerciseId: json['exerciseId'] as String? ?? '',
      name: json['name'] as String? ?? 'Exercise',
      targetSets: (json['targetSets'] as num?)?.toInt() ?? 3,
      targetReps: (json['targetReps'] as num?)?.toInt() ?? 10,
      defaultWeightKg: (json['defaultWeightKg'] as num?)?.toDouble() ?? 20.0,
    );
  }
}

class WorkoutRoutine {
  final String id;
  final String name;
  final String emoji;
  final String subtitle;
  final List<RoutineExerciseItem> exercises;
  final bool isBuiltIn;

  const WorkoutRoutine({
    required this.id,
    required this.name,
    this.emoji = '🏋️',
    this.subtitle = '',
    required this.exercises,
    this.isBuiltIn = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'emoji': emoji,
      'subtitle': subtitle,
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'isBuiltIn': isBuiltIn,
    };
  }

  factory WorkoutRoutine.fromJson(Map<String, dynamic> json) {
    return WorkoutRoutine(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Custom Routine',
      emoji: json['emoji'] as String? ?? '🏋️',
      subtitle: json['subtitle'] as String? ?? '',
      exercises: (json['exercises'] as List<dynamic>?)
              ?.map((e) =>
                  RoutineExerciseItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      isBuiltIn: json['isBuiltIn'] as bool? ?? false,
    );
  }

  static const List<WorkoutRoutine> builtInRoutines = [
    WorkoutRoutine(
      id: 'builtin_push',
      name: 'Push Day (Chest, Shoulders, Triceps)',
      emoji: '🔥',
      subtitle: '5 exercises • Compound + accessory hypertrophy',
      isBuiltIn: true,
      exercises: [
        RoutineExerciseItem(
            exerciseId: 'bb_bench_press',
            name: 'Barbell Bench Press',
            targetSets: 4,
            targetReps: 8,
            defaultWeightKg: 60),
        RoutineExerciseItem(
            exerciseId: 'incline_db_press',
            name: 'Incline Dumbbell Press',
            targetSets: 3,
            targetReps: 10,
            defaultWeightKg: 22),
        RoutineExerciseItem(
            exerciseId: 'seated_db_press',
            name: 'Seated Dumbbell Shoulder Press',
            targetSets: 3,
            targetReps: 10,
            defaultWeightKg: 18),
        RoutineExerciseItem(
            exerciseId: 'db_lateral_raise',
            name: 'Dumbbell Lateral Raise',
            targetSets: 3,
            targetReps: 15,
            defaultWeightKg: 8),
        RoutineExerciseItem(
            exerciseId: 'rope_pushdown',
            name: 'Tricep Rope Pushdown',
            targetSets: 3,
            targetReps: 12,
            defaultWeightKg: 20),
      ],
    ),
    WorkoutRoutine(
      id: 'builtin_pull',
      name: 'Pull Day (Back, Rear Delts, Biceps)',
      emoji: '💪',
      subtitle: '5 exercises • Width, thickness & arm volume',
      isBuiltIn: true,
      exercises: [
        RoutineExerciseItem(
            exerciseId: 'lat_pulldown_wide',
            name: 'Lat Pulldown (Wide Grip)',
            targetSets: 4,
            targetReps: 10,
            defaultWeightKg: 50),
        RoutineExerciseItem(
            exerciseId: 'bb_bent_row',
            name: 'Barbell Bent-Over Row',
            targetSets: 4,
            targetReps: 8,
            defaultWeightKg: 60),
        RoutineExerciseItem(
            exerciseId: 'seated_cable_row',
            name: 'Seated Cable Row',
            targetSets: 3,
            targetReps: 12,
            defaultWeightKg: 45),
        RoutineExerciseItem(
            exerciseId: 'face_pull',
            name: 'Face Pull',
            targetSets: 3,
            targetReps: 15,
            defaultWeightKg: 18),
        RoutineExerciseItem(
            exerciseId: 'hammer_curl',
            name: 'Hammer Curl',
            targetSets: 3,
            targetReps: 12,
            defaultWeightKg: 14),
      ],
    ),
    WorkoutRoutine(
      id: 'builtin_legs',
      name: 'Leg Day (Quads, Hamstrings, Calves)',
      emoji: '🦵',
      subtitle: '5 exercises • Lower-body strength & balance',
      isBuiltIn: true,
      exercises: [
        RoutineExerciseItem(
            exerciseId: 'bb_back_squat',
            name: 'Barbell Back Squat',
            targetSets: 4,
            targetReps: 6,
            defaultWeightKg: 80),
        RoutineExerciseItem(
            exerciseId: 'rdl_bb',
            name: 'Romanian Deadlift (Barbell)',
            targetSets: 3,
            targetReps: 8,
            defaultWeightKg: 70),
        RoutineExerciseItem(
            exerciseId: 'leg_press',
            name: 'Leg Press',
            targetSets: 3,
            targetReps: 12,
            defaultWeightKg: 120),
        RoutineExerciseItem(
            exerciseId: 'lying_leg_curl',
            name: 'Lying Leg Curl',
            targetSets: 3,
            targetReps: 12,
            defaultWeightKg: 35),
        RoutineExerciseItem(
            exerciseId: 'standing_calf_raise',
            name: 'Standing Calf Raise',
            targetSets: 4,
            targetReps: 15,
            defaultWeightKg: 40),
      ],
    ),
    WorkoutRoutine(
      id: 'builtin_full_body',
      name: 'Full Body Strength (3-Day Split)',
      emoji: '⚡',
      subtitle: '5 big compound movements in ~45 mins',
      isBuiltIn: true,
      exercises: [
        RoutineExerciseItem(
            exerciseId: 'bb_back_squat',
            name: 'Barbell Back Squat',
            targetSets: 3,
            targetReps: 8,
            defaultWeightKg: 70),
        RoutineExerciseItem(
            exerciseId: 'bb_bench_press',
            name: 'Barbell Bench Press',
            targetSets: 3,
            targetReps: 8,
            defaultWeightKg: 60),
        RoutineExerciseItem(
            exerciseId: 'one_arm_db_row',
            name: 'One-Arm Dumbbell Row',
            targetSets: 3,
            targetReps: 10,
            defaultWeightKg: 24),
        RoutineExerciseItem(
            exerciseId: 'ohp_bb',
            name: 'Overhead Press (Barbell)',
            targetSets: 3,
            targetReps: 8,
            defaultWeightKg: 40),
        RoutineExerciseItem(
            exerciseId: 'plank',
            name: 'Plank',
            targetSets: 3,
            targetReps: 45,
            defaultWeightKg: 0),
      ],
    ),
  ];
}
