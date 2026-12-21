import '../models/exercise_definition.dart';

/// Comprehensive built-in strength, bodyweight, Olympic, and cardio exercise library (130+ exercises).
class ExerciseDatabase {
  static const List<String> muscleGroups = [
    'All',
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Biceps',
    'Triceps',
    'Core',
    'Full Body',
    'Cardio',
  ];

  static const List<String> equipmentTypes = [
    'All',
    'Barbell',
    'Dumbbell',
    'Cable',
    'Machine',
    'Bodyweight',
    'Kettlebell',
    'Bands',
    'Cardio',
  ];

  static const List<ExerciseDefinition> exercises = [
    // ===================== CHEST (17) =====================
    ExerciseDefinition(id: 'bb_bench_press', name: 'Barbell Bench Press', muscleGroup: 'Chest', equipment: 'Barbell', category: ExerciseCategory.strength, met: 6.0, emoji: '🏋️', primaryMuscles: 'Mid Chest, Triceps, Front Delts', tip: 'Retract shoulder blades and drive feet into the floor.'),
    ExerciseDefinition(id: 'incline_bb_bench', name: 'Incline Barbell Bench Press', muscleGroup: 'Chest', equipment: 'Barbell', category: ExerciseCategory.strength, met: 6.0, emoji: '🏋️', primaryMuscles: 'Upper Chest, Front Delts', tip: 'Use a 30–45° bench angle for optimal upper pec stretch.'),
    ExerciseDefinition(id: 'decline_bb_bench', name: 'Decline Barbell Bench Press', muscleGroup: 'Chest', equipment: 'Barbell', category: ExerciseCategory.strength, met: 5.5, emoji: '🏋️', primaryMuscles: 'Lower Chest, Triceps'),
    ExerciseDefinition(id: 'db_bench_press', name: 'Dumbbell Bench Press', muscleGroup: 'Chest', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 5.5, emoji: '💪', primaryMuscles: 'Mid Chest, Triceps', tip: 'Lower dumbbells to chest level for full range of motion.'),
    ExerciseDefinition(id: 'incline_db_press', name: 'Incline Dumbbell Press', muscleGroup: 'Chest', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 5.5, emoji: '💪', primaryMuscles: 'Upper Chest, Front Delts'),
    ExerciseDefinition(id: 'decline_db_press', name: 'Decline Dumbbell Press', muscleGroup: 'Chest', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 5.5, emoji: '💪', primaryMuscles: 'Lower Chest, Triceps'),
    ExerciseDefinition(id: 'db_fly', name: 'Dumbbell Flyes', muscleGroup: 'Chest', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.5, emoji: '💪', primaryMuscles: 'Pectorals', tip: 'Keep a slight bend in elbows and squeeze at the top.'),
    ExerciseDefinition(id: 'incline_db_fly', name: 'Incline Dumbbell Flyes', muscleGroup: 'Chest', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.5, emoji: '💪', primaryMuscles: 'Upper Chest'),
    ExerciseDefinition(id: 'cable_crossover', name: 'Cable Crossover (High-to-Low)', muscleGroup: 'Chest', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.5, emoji: '🧵', primaryMuscles: 'Lower & Inner Chest'),
    ExerciseDefinition(id: 'low_to_high_cable_fly', name: 'Low-to-High Cable Fly', muscleGroup: 'Chest', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.5, emoji: '🧵', primaryMuscles: 'Upper Chest'),
    ExerciseDefinition(id: 'flat_cable_fly', name: 'Flat Cable Chest Fly', muscleGroup: 'Chest', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.5, emoji: '🧵', primaryMuscles: 'Inner Chest'),
    ExerciseDefinition(id: 'pec_deck', name: 'Pec Deck / Machine Fly', muscleGroup: 'Chest', equipment: 'Machine', category: ExerciseCategory.strength, met: 4.5, emoji: '⚙️', primaryMuscles: 'Pectorals'),
    ExerciseDefinition(id: 'machine_chest_press', name: 'Chest Press Machine', muscleGroup: 'Chest', equipment: 'Machine', category: ExerciseCategory.strength, met: 5.0, emoji: '⚙️', primaryMuscles: 'Mid Chest, Triceps'),
    ExerciseDefinition(id: 'incline_machine_press', name: 'Incline Chest Press Machine', muscleGroup: 'Chest', equipment: 'Machine', category: ExerciseCategory.strength, met: 5.0, emoji: '⚙️', primaryMuscles: 'Upper Chest'),
    ExerciseDefinition(id: 'push_up', name: 'Push-Up', muscleGroup: 'Chest', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 6.0, emoji: '🤸', primaryMuscles: 'Chest, Triceps, Core'),
    ExerciseDefinition(id: 'chest_dip', name: 'Chest Dip (Leaning Forward)', muscleGroup: 'Chest', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 6.0, emoji: '🤸', primaryMuscles: 'Lower Chest, Triceps'),
    ExerciseDefinition(id: 'landmine_chest_press', name: 'Landmine Chest Press', muscleGroup: 'Chest', equipment: 'Barbell', category: ExerciseCategory.strength, met: 5.0, emoji: '🏋️', primaryMuscles: 'Upper Chest, Shoulders'),

    // ===================== BACK (19) =====================
    ExerciseDefinition(id: 'deadlift', name: 'Conventional Deadlift', muscleGroup: 'Back', equipment: 'Barbell', category: ExerciseCategory.strength, met: 6.5, emoji: '🏋️', primaryMuscles: 'Posterior Chain, Lats, Glutes', tip: 'Brace core hard and keep the bar close to your shins.'),
    ExerciseDefinition(id: 'bb_bent_row', name: 'Barbell Bent-Over Row', muscleGroup: 'Back', equipment: 'Barbell', category: ExerciseCategory.strength, met: 6.0, emoji: '🏋️', primaryMuscles: 'Lats, Rhomboids, Traps'),
    ExerciseDefinition(id: 'pendlay_row', name: 'Pendlay Row', muscleGroup: 'Back', equipment: 'Barbell', category: ExerciseCategory.strength, met: 6.0, emoji: '🏋️', primaryMuscles: 'Upper Back, Lats'),
    ExerciseDefinition(id: 't_bar_row', name: 'T-Bar Row', muscleGroup: 'Back', equipment: 'Barbell', category: ExerciseCategory.strength, met: 5.8, emoji: '🏋️', primaryMuscles: 'Mid Back, Lats'),
    ExerciseDefinition(id: 'rack_pull', name: 'Rack Pull', muscleGroup: 'Back', equipment: 'Barbell', category: ExerciseCategory.strength, met: 5.5, emoji: '🏋️', primaryMuscles: 'Upper Back, Traps, Spinal Erectors'),
    ExerciseDefinition(id: 'one_arm_db_row', name: 'One-Arm Dumbbell Row', muscleGroup: 'Back', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 5.2, emoji: '💪', primaryMuscles: 'Lats, Rhomboids'),
    ExerciseDefinition(id: 'chest_supported_db_row', name: 'Chest-Supported Dumbbell Row', muscleGroup: 'Back', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 5.0, emoji: '💪', primaryMuscles: 'Mid Back, Rear Delts'),
    ExerciseDefinition(id: 'db_pullover', name: 'Dumbbell Pullover', muscleGroup: 'Back', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.5, emoji: '💪', primaryMuscles: 'Lats, Serratus'),
    ExerciseDefinition(id: 'lat_pulldown_wide', name: 'Lat Pulldown (Wide Grip)', muscleGroup: 'Back', equipment: 'Cable', category: ExerciseCategory.strength, met: 5.0, emoji: '🧵', primaryMuscles: 'Lats, Teres Major', tip: 'Pull elbows down toward your pockets, avoid swinging.'),
    ExerciseDefinition(id: 'lat_pulldown_close', name: 'Close-Grip Lat Pulldown', muscleGroup: 'Back', equipment: 'Cable', category: ExerciseCategory.strength, met: 5.0, emoji: '🧵', primaryMuscles: 'Lower Lats, Biceps'),
    ExerciseDefinition(id: 'lat_pulldown_neutral', name: 'Neutral-Grip Lat Pulldown', muscleGroup: 'Back', equipment: 'Cable', category: ExerciseCategory.strength, met: 5.0, emoji: '🧵', primaryMuscles: 'Lats, Mid Back'),
    ExerciseDefinition(id: 'seated_cable_row', name: 'Seated Cable Row', muscleGroup: 'Back', equipment: 'Cable', category: ExerciseCategory.strength, met: 5.0, emoji: '🧵', primaryMuscles: 'Mid Back, Rhomboids, Lats'),
    ExerciseDefinition(id: 'straight_arm_pulldown', name: 'Straight-Arm Cable Pulldown', muscleGroup: 'Back', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.5, emoji: '🧵', primaryMuscles: 'Lats'),
    ExerciseDefinition(id: 'machine_row', name: 'Iso-Lateral Row Machine', muscleGroup: 'Back', equipment: 'Machine', category: ExerciseCategory.strength, met: 5.0, emoji: '⚙️', primaryMuscles: 'Mid Back, Lats'),
    ExerciseDefinition(id: 'assisted_pullup', name: 'Assisted Pull-Up Machine', muscleGroup: 'Back', equipment: 'Machine', category: ExerciseCategory.strength, met: 4.8, emoji: '⚙️', primaryMuscles: 'Lats, Biceps'),
    ExerciseDefinition(id: 'pull_up', name: 'Pull-Up', muscleGroup: 'Back', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 7.0, emoji: '🤸', primaryMuscles: 'Lats, Biceps, Core'),
    ExerciseDefinition(id: 'chin_up', name: 'Chin-Up', muscleGroup: 'Back', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 7.0, emoji: '🤸', primaryMuscles: 'Lats, Biceps'),
    ExerciseDefinition(id: 'inverted_row', name: 'Inverted Row', muscleGroup: 'Back', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 5.5, emoji: '🤸', primaryMuscles: 'Rhomboids, Mid Traps, Lats'),
    ExerciseDefinition(id: 'back_extension', name: 'Hyperextension / Back Extension', muscleGroup: 'Back', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 4.0, emoji: '🤸', primaryMuscles: 'Lower Back, Glutes'),

    // ===================== LEGS (22) =====================
    ExerciseDefinition(id: 'bb_back_squat', name: 'Barbell Back Squat', muscleGroup: 'Legs', equipment: 'Barbell', category: ExerciseCategory.strength, met: 6.5, emoji: '🦵', primaryMuscles: 'Quads, Glutes, Adductors', tip: 'Keep knees tracking over toes and brace before descending.'),
    ExerciseDefinition(id: 'bb_front_squat', name: 'Barbell Front Squat', muscleGroup: 'Legs', equipment: 'Barbell', category: ExerciseCategory.strength, met: 6.5, emoji: '🦵', primaryMuscles: 'Quads, Upper Back, Core'),
    ExerciseDefinition(id: 'goblet_squat', name: 'Goblet Squat', muscleGroup: 'Legs', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 5.5, emoji: '🦵', primaryMuscles: 'Quads, Glutes, Core'),
    ExerciseDefinition(id: 'rdl_bb', name: 'Romanian Deadlift (Barbell)', muscleGroup: 'Legs', equipment: 'Barbell', category: ExerciseCategory.strength, met: 6.0, emoji: '🦵', primaryMuscles: 'Hamstrings, Glutes', tip: 'Push hips back and keep spine neutral.'),
    ExerciseDefinition(id: 'rdl_db', name: 'Dumbbell Romanian Deadlift', muscleGroup: 'Legs', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 5.5, emoji: '🦵', primaryMuscles: 'Hamstrings, Glutes'),
    ExerciseDefinition(id: 'sumo_deadlift', name: 'Sumo Deadlift', muscleGroup: 'Legs', equipment: 'Barbell', category: ExerciseCategory.strength, met: 6.5, emoji: '🦵', primaryMuscles: 'Glutes, Adductors, Quads'),
    ExerciseDefinition(id: 'stiff_leg_deadlift', name: 'Stiff-Leg Deadlift', muscleGroup: 'Legs', equipment: 'Barbell', category: ExerciseCategory.strength, met: 5.8, emoji: '🦵', primaryMuscles: 'Hamstrings, Glutes'),
    ExerciseDefinition(id: 'hip_thrust_bb', name: 'Barbell Hip Thrust', muscleGroup: 'Legs', equipment: 'Barbell', category: ExerciseCategory.strength, met: 5.5, emoji: '🦵', primaryMuscles: 'Glutes, Hamstrings'),
    ExerciseDefinition(id: 'glute_bridge', name: 'Glute Bridge', muscleGroup: 'Legs', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 4.0, emoji: '🦵', primaryMuscles: 'Glutes'),
    ExerciseDefinition(id: 'hack_squat', name: 'Hack Squat Machine', muscleGroup: 'Legs', equipment: 'Machine', category: ExerciseCategory.strength, met: 5.8, emoji: '⚙️', primaryMuscles: 'Quads, Glutes'),
    ExerciseDefinition(id: 'leg_press', name: 'Leg Press', muscleGroup: 'Legs', equipment: 'Machine', category: ExerciseCategory.strength, met: 5.5, emoji: '⚙️', primaryMuscles: 'Quads, Glutes'),
    ExerciseDefinition(id: 'bulgarian_split_squat', name: 'Bulgarian Split Squat', muscleGroup: 'Legs', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 6.0, emoji: '🦵', primaryMuscles: 'Quads, Glutes, Stabilizers'),
    ExerciseDefinition(id: 'walking_lunge', name: 'Walking Lunges', muscleGroup: 'Legs', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 6.0, emoji: '🦵', primaryMuscles: 'Quads, Glutes'),
    ExerciseDefinition(id: 'reverse_lunge', name: 'Reverse Lunges', muscleGroup: 'Legs', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 5.5, emoji: '🦵', primaryMuscles: 'Quads, Glutes'),
    ExerciseDefinition(id: 'step_up', name: 'Dumbbell Step-Up', muscleGroup: 'Legs', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 5.5, emoji: '🦵', primaryMuscles: 'Glutes, Quads'),
    ExerciseDefinition(id: 'leg_extension', name: 'Leg Extension', muscleGroup: 'Legs', equipment: 'Machine', category: ExerciseCategory.strength, met: 4.5, emoji: '⚙️', primaryMuscles: 'Quadriceps'),
    ExerciseDefinition(id: 'lying_leg_curl', name: 'Lying Leg Curl', muscleGroup: 'Legs', equipment: 'Machine', category: ExerciseCategory.strength, met: 4.5, emoji: '⚙️', primaryMuscles: 'Hamstrings'),
    ExerciseDefinition(id: 'seated_leg_curl', name: 'Seated Leg Curl', muscleGroup: 'Legs', equipment: 'Machine', category: ExerciseCategory.strength, met: 4.5, emoji: '⚙️', primaryMuscles: 'Hamstrings'),
    ExerciseDefinition(id: 'standing_calf_raise', name: 'Standing Calf Raise', muscleGroup: 'Legs', equipment: 'Machine', category: ExerciseCategory.strength, met: 4.0, emoji: '⚙️', primaryMuscles: 'Gastrocnemius (Calves)'),
    ExerciseDefinition(id: 'seated_calf_raise', name: 'Seated Calf Raise', muscleGroup: 'Legs', equipment: 'Machine', category: ExerciseCategory.strength, met: 3.8, emoji: '⚙️', primaryMuscles: 'Soleus (Calves)'),
    ExerciseDefinition(id: 'hip_abduction', name: 'Hip Abduction Machine', muscleGroup: 'Legs', equipment: 'Machine', category: ExerciseCategory.strength, met: 3.8, emoji: '⚙️', primaryMuscles: 'Glute Medius'),
    ExerciseDefinition(id: 'hip_adduction', name: 'Hip Adduction Machine', muscleGroup: 'Legs', equipment: 'Machine', category: ExerciseCategory.strength, met: 3.8, emoji: '⚙️', primaryMuscles: 'Inner Thighs / Adductors'),

    // ===================== SHOULDERS (15) =====================
    ExerciseDefinition(id: 'ohp_bb', name: 'Overhead Press (Barbell)', muscleGroup: 'Shoulders', equipment: 'Barbell', category: ExerciseCategory.strength, met: 5.8, emoji: '🏋️', primaryMuscles: 'Front & Side Delts, Triceps', tip: 'Squeeze glutes and keep ribs tucked down.'),
    ExerciseDefinition(id: 'seated_db_press', name: 'Seated Dumbbell Shoulder Press', muscleGroup: 'Shoulders', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 5.2, emoji: '💪', primaryMuscles: 'Front & Side Delts, Triceps'),
    ExerciseDefinition(id: 'arnold_press', name: 'Arnold Press', muscleGroup: 'Shoulders', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 5.2, emoji: '💪', primaryMuscles: 'All Three Deltoid Heads'),
    ExerciseDefinition(id: 'machine_shoulder_press', name: 'Shoulder Press Machine', muscleGroup: 'Shoulders', equipment: 'Machine', category: ExerciseCategory.strength, met: 5.0, emoji: '⚙️', primaryMuscles: 'Deltoids, Triceps'),
    ExerciseDefinition(id: 'db_lateral_raise', name: 'Dumbbell Lateral Raise', muscleGroup: 'Shoulders', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.2, emoji: '💪', primaryMuscles: 'Side Deltoids', tip: 'Lead with elbows slightly forward in the scapular plane.'),
    ExerciseDefinition(id: 'cable_lateral_raise', name: 'Cable Lateral Raise', muscleGroup: 'Shoulders', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.2, emoji: '🧵', primaryMuscles: 'Side Deltoids'),
    ExerciseDefinition(id: 'machine_lateral_raise', name: 'Machine Lateral Raise', muscleGroup: 'Shoulders', equipment: 'Machine', category: ExerciseCategory.strength, met: 4.2, emoji: '⚙️', primaryMuscles: 'Side Deltoids'),
    ExerciseDefinition(id: 'db_front_raise', name: 'Dumbbell Front Raise', muscleGroup: 'Shoulders', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.0, emoji: '💪', primaryMuscles: 'Front Deltoids'),
    ExerciseDefinition(id: 'face_pull', name: 'Face Pull', muscleGroup: 'Shoulders', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.0, emoji: '🧵', primaryMuscles: 'Rear Delts, Rotator Cuff, Traps'),
    ExerciseDefinition(id: 'reverse_pec_deck', name: 'Reverse Pec Deck / Rear Delt Fly', muscleGroup: 'Shoulders', equipment: 'Machine', category: ExerciseCategory.strength, met: 4.0, emoji: '⚙️', primaryMuscles: 'Rear Deltoids'),
    ExerciseDefinition(id: 'bent_over_rear_delt_fly', name: 'Bent-Over Rear Delt Fly', muscleGroup: 'Shoulders', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.2, emoji: '💪', primaryMuscles: 'Rear Deltoids'),
    ExerciseDefinition(id: 'upright_row', name: 'Upright Row (Cable/EZ)', muscleGroup: 'Shoulders', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.8, emoji: '🧵', primaryMuscles: 'Side Delts, Upper Traps'),
    ExerciseDefinition(id: 'bb_shrug', name: 'Barbell Shrug', muscleGroup: 'Shoulders', equipment: 'Barbell', category: ExerciseCategory.strength, met: 4.5, emoji: '🏋️', primaryMuscles: 'Upper Trapezius'),
    ExerciseDefinition(id: 'db_shrug', name: 'Dumbbell Shrug', muscleGroup: 'Shoulders', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.5, emoji: '💪', primaryMuscles: 'Upper Trapezius'),
    ExerciseDefinition(id: 'band_pull_apart', name: 'Band Pull-Apart', muscleGroup: 'Shoulders', equipment: 'Bands', category: ExerciseCategory.strength, met: 3.5, emoji: '🪢', primaryMuscles: 'Rear Delts, Mid Traps'),

    // ===================== BICEPS (11) =====================
    ExerciseDefinition(id: 'bb_curl', name: 'Barbell Curl', muscleGroup: 'Biceps', equipment: 'Barbell', category: ExerciseCategory.strength, met: 4.5, emoji: '💪', primaryMuscles: 'Biceps Brachii'),
    ExerciseDefinition(id: 'ez_bar_curl', name: 'EZ-Bar Curl', muscleGroup: 'Biceps', equipment: 'Barbell', category: ExerciseCategory.strength, met: 4.5, emoji: '💪', primaryMuscles: 'Biceps Brachii'),
    ExerciseDefinition(id: 'db_curl', name: 'Dumbbell Bicep Curl', muscleGroup: 'Biceps', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.2, emoji: '💪', primaryMuscles: 'Biceps Brachii'),
    ExerciseDefinition(id: 'incline_db_curl', name: 'Incline Dumbbell Curl', muscleGroup: 'Biceps', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.2, emoji: '💪', primaryMuscles: 'Biceps Long Head'),
    ExerciseDefinition(id: 'hammer_curl', name: 'Hammer Curl', muscleGroup: 'Biceps', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.2, emoji: '💪', primaryMuscles: 'Brachialis, Forearms'),
    ExerciseDefinition(id: 'cross_body_hammer', name: 'Cross-Body Hammer Curl', muscleGroup: 'Biceps', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.2, emoji: '💪', primaryMuscles: 'Brachialis, Biceps'),
    ExerciseDefinition(id: 'preacher_curl', name: 'Preacher Curl', muscleGroup: 'Biceps', equipment: 'Barbell', category: ExerciseCategory.strength, met: 4.0, emoji: '💪', primaryMuscles: 'Biceps Short Head'),
    ExerciseDefinition(id: 'cable_curl', name: 'Cable Bicep Curl', muscleGroup: 'Biceps', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.2, emoji: '🧵', primaryMuscles: 'Biceps Brachii'),
    ExerciseDefinition(id: 'bayesian_curl', name: 'Bayesian Cable Curl', muscleGroup: 'Biceps', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.2, emoji: '🧵', primaryMuscles: 'Biceps Long Head'),
    ExerciseDefinition(id: 'spider_curl', name: 'Spider Curl', muscleGroup: 'Biceps', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.0, emoji: '💪', primaryMuscles: 'Biceps Peak'),
    ExerciseDefinition(id: 'concentration_curl', name: 'Concentration Curl', muscleGroup: 'Biceps', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 3.8, emoji: '💪', primaryMuscles: 'Biceps Brachii'),

    // ===================== TRICEPS (11) =====================
    ExerciseDefinition(id: 'rope_pushdown', name: 'Tricep Rope Pushdown', muscleGroup: 'Triceps', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.2, emoji: '🧵', primaryMuscles: 'Triceps Lateral Head'),
    ExerciseDefinition(id: 'bar_pushdown', name: 'Straight-Bar Tricep Pushdown', muscleGroup: 'Triceps', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.2, emoji: '🧵', primaryMuscles: 'Triceps'),
    ExerciseDefinition(id: 'overhead_cable_ext', name: 'Overhead Cable Tricep Extension', muscleGroup: 'Triceps', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.2, emoji: '🧵', primaryMuscles: 'Triceps Long Head'),
    ExerciseDefinition(id: 'overhead_db_ext', name: 'Overhead Dumbbell Extension', muscleGroup: 'Triceps', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.2, emoji: '💪', primaryMuscles: 'Triceps Long Head'),
    ExerciseDefinition(id: 'skull_crusher', name: 'Skull Crusher (EZ-Bar)', muscleGroup: 'Triceps', equipment: 'Barbell', category: ExerciseCategory.strength, met: 4.5, emoji: '🏋️', primaryMuscles: 'Triceps Long & Medial Heads'),
    ExerciseDefinition(id: 'close_grip_bench', name: 'Close-Grip Bench Press', muscleGroup: 'Triceps', equipment: 'Barbell', category: ExerciseCategory.strength, met: 5.5, emoji: '🏋️', primaryMuscles: 'Triceps, Inner Chest'),
    ExerciseDefinition(id: 'tricep_dip', name: 'Tricep Dip (Upright)', muscleGroup: 'Triceps', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 6.0, emoji: '🤸', primaryMuscles: 'Triceps, Front Delts'),
    ExerciseDefinition(id: 'diamond_pushup', name: 'Diamond Push-Up', muscleGroup: 'Triceps', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 5.8, emoji: '🤸', primaryMuscles: 'Triceps, Inner Chest'),
    ExerciseDefinition(id: 'db_kickback', name: 'Dumbbell Tricep Kickback', muscleGroup: 'Triceps', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 3.8, emoji: '💪', primaryMuscles: 'Triceps'),
    ExerciseDefinition(id: 'single_arm_pushdown', name: 'Single-Arm Cable Pushdown', muscleGroup: 'Triceps', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.0, emoji: '🧵', primaryMuscles: 'Triceps'),
    ExerciseDefinition(id: 'machine_dip', name: 'Seated Tricep Dip Machine', muscleGroup: 'Triceps', equipment: 'Machine', category: ExerciseCategory.strength, met: 4.5, emoji: '⚙️', primaryMuscles: 'Triceps'),

    // ===================== CORE & ABS (12) =====================
    ExerciseDefinition(id: 'plank', name: 'Plank', muscleGroup: 'Core', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 3.8, emoji: '🧘', primaryMuscles: 'Transverse Abs, Core'),
    ExerciseDefinition(id: 'side_plank', name: 'Side Plank', muscleGroup: 'Core', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 3.5, emoji: '🧘', primaryMuscles: 'Obliques'),
    ExerciseDefinition(id: 'hanging_leg_raise', name: 'Hanging Leg Raise', muscleGroup: 'Core', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 4.8, emoji: '🤸', primaryMuscles: 'Lower Abs, Hip Flexors'),
    ExerciseDefinition(id: 'hanging_knee_raise', name: 'Hanging Knee Raise', muscleGroup: 'Core', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 4.2, emoji: '🤸', primaryMuscles: 'Lower Abs'),
    ExerciseDefinition(id: 'cable_crunch', name: 'Kneeling Cable Crunch', muscleGroup: 'Core', equipment: 'Cable', category: ExerciseCategory.strength, met: 4.2, emoji: '🧵', primaryMuscles: 'Rectus Abdominis'),
    ExerciseDefinition(id: 'ab_wheel_rollout', name: 'Ab Wheel Rollout', muscleGroup: 'Core', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 5.0, emoji: '🤸', primaryMuscles: 'Full Core, Lats'),
    ExerciseDefinition(id: 'decline_situp', name: 'Decline Sit-Up', muscleGroup: 'Core', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 4.5, emoji: '🤸', primaryMuscles: 'Upper & Mid Abs'),
    ExerciseDefinition(id: 'russian_twist', name: 'Russian Twist', muscleGroup: 'Core', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 4.2, emoji: '💪', primaryMuscles: 'Obliques'),
    ExerciseDefinition(id: 'bicycle_crunch', name: 'Bicycle Crunch', muscleGroup: 'Core', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 4.5, emoji: '🤸', primaryMuscles: 'Abs, Obliques'),
    ExerciseDefinition(id: 'dead_bug', name: 'Dead Bug', muscleGroup: 'Core', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 3.2, emoji: '🧘', primaryMuscles: 'Deep Core Stabilizers'),
    ExerciseDefinition(id: 'pallof_press', name: 'Pallof Press', muscleGroup: 'Core', equipment: 'Cable', category: ExerciseCategory.strength, met: 3.5, emoji: '🧵', primaryMuscles: 'Anti-Rotation Obliques'),
    ExerciseDefinition(id: 'crunch_machine', name: 'Ab Crunch Machine', muscleGroup: 'Core', equipment: 'Machine', category: ExerciseCategory.strength, met: 4.0, emoji: '⚙️', primaryMuscles: 'Rectus Abdominis'),

    // ===================== FULL BODY & POWER (10) =====================
    ExerciseDefinition(id: 'clean_and_press', name: 'Clean and Press', muscleGroup: 'Full Body', equipment: 'Barbell', category: ExerciseCategory.strength, met: 7.5, emoji: '🏋️', primaryMuscles: 'Legs, Back, Shoulders'),
    ExerciseDefinition(id: 'power_clean', name: 'Power Clean', muscleGroup: 'Full Body', equipment: 'Barbell', category: ExerciseCategory.strength, met: 7.5, emoji: '🏋️', primaryMuscles: 'Hips, Traps, Explosive Power'),
    ExerciseDefinition(id: 'thruster', name: 'Barbell / DB Thruster', muscleGroup: 'Full Body', equipment: 'Barbell', category: ExerciseCategory.strength, met: 8.0, emoji: '🔥', primaryMuscles: 'Quads, Glutes, Shoulders'),
    ExerciseDefinition(id: 'kb_swing', name: 'Kettlebell Swing', muscleGroup: 'Full Body', equipment: 'Kettlebell', category: ExerciseCategory.strength, met: 8.0, emoji: '🔔', primaryMuscles: 'Glutes, Hamstrings, Conditioning'),
    ExerciseDefinition(id: 'kb_goblet_clean', name: 'Kettlebell Clean & Squat', muscleGroup: 'Full Body', equipment: 'Kettlebell', category: ExerciseCategory.strength, met: 7.0, emoji: '🔔', primaryMuscles: 'Full Body'),
    ExerciseDefinition(id: 'turkish_getup', name: 'Turkish Get-Up', muscleGroup: 'Full Body', equipment: 'Kettlebell', category: ExerciseCategory.strength, met: 5.5, emoji: '🔔', primaryMuscles: 'Core, Shoulders, Hips'),
    ExerciseDefinition(id: 'farmers_carry', name: "Farmer's Carry", muscleGroup: 'Full Body', equipment: 'Dumbbell', category: ExerciseCategory.strength, met: 6.0, emoji: '💪', primaryMuscles: 'Grip, Traps, Core'),
    ExerciseDefinition(id: 'burpee', name: 'Burpees', muscleGroup: 'Full Body', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 9.5, emoji: '🔥', primaryMuscles: 'Full Body Conditioning'),
    ExerciseDefinition(id: 'battle_ropes', name: 'Battle Ropes', muscleGroup: 'Full Body', equipment: 'Bands', category: ExerciseCategory.strength, met: 8.5, emoji: '🪢', primaryMuscles: 'Shoulders, Core, Cardio'),
    ExerciseDefinition(id: 'box_jump', name: 'Box Jumps', muscleGroup: 'Full Body', equipment: 'Bodyweight', category: ExerciseCategory.bodyweight, met: 7.5, emoji: '🤸', primaryMuscles: 'Explosive Legs'),

    // ===================== CARDIO & CONDITIONING (16) =====================
    ExerciseDefinition(id: 'running_outdoor', name: 'Running (Outdoor)', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 9.8, emoji: '🏃', primaryMuscles: 'Cardiovascular, Legs'),
    ExerciseDefinition(id: 'treadmill_run', name: 'Treadmill Running', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 9.0, emoji: '🏃', primaryMuscles: 'Cardiovascular, Legs'),
    ExerciseDefinition(id: 'walking_brisk', name: 'Brisk Walking', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 4.3, emoji: '🚶', primaryMuscles: 'Low-Impact Cardio'),
    ExerciseDefinition(id: 'incline_walk', name: 'Incline Treadmill Walk', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 6.2, emoji: '🚶', primaryMuscles: 'Glutes, Calves, Cardio'),
    ExerciseDefinition(id: 'cycling_outdoor', name: 'Cycling (Outdoor)', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 8.0, emoji: '🚴', primaryMuscles: 'Quads, Cardio'),
    ExerciseDefinition(id: 'stationary_bike', name: 'Stationary Bike', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 7.0, emoji: '🚴', primaryMuscles: 'Quads, Cardio'),
    ExerciseDefinition(id: 'rowing_machine', name: 'Rowing Machine', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 8.5, emoji: '🚣', primaryMuscles: 'Back, Legs, Cardio'),
    ExerciseDefinition(id: 'elliptical', name: 'Elliptical Trainer', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 5.5, emoji: '🏃', primaryMuscles: 'Full Body Low-Impact'),
    ExerciseDefinition(id: 'stair_climber', name: 'Stair Climber / StairMaster', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 8.8, emoji: '🪜', primaryMuscles: 'Glutes, Quads, Cardio'),
    ExerciseDefinition(id: 'jump_rope', name: 'Jump Rope', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 11.0, emoji: '⚡', primaryMuscles: 'Calves, Conditioning'),
    ExerciseDefinition(id: 'swimming', name: 'Swimming (Freestyle)', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 8.3, emoji: '🏊', primaryMuscles: 'Full Body Cardio'),
    ExerciseDefinition(id: 'hiit', name: 'HIIT Workout', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 10.0, emoji: '🔥', primaryMuscles: 'High-Intensity Conditioning'),
    ExerciseDefinition(id: 'boxing', name: 'Boxing / Heavy Bag', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 9.0, emoji: '🥊', primaryMuscles: 'Shoulders, Core, Cardio'),
    ExerciseDefinition(id: 'hiking', name: 'Hiking', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 6.5, emoji: '🥾', primaryMuscles: 'Legs, Endurance'),
    ExerciseDefinition(id: 'sprinting', name: 'Sprint Intervals', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 11.5, emoji: '⚡', primaryMuscles: 'Explosive Speed, Cardio'),
    ExerciseDefinition(id: 'sports_game', name: 'Basketball / Soccer / Sports', muscleGroup: 'Cardio', equipment: 'Cardio', category: ExerciseCategory.cardio, met: 7.5, emoji: '⚽', primaryMuscles: 'Agility, Conditioning'),
  ];

  static ExerciseDefinition? findById(String? id) {
    if (id == null) return null;
    for (final ex in exercises) {
      if (ex.id == id) return ex;
    }
    return null;
  }

  static List<ExerciseDefinition> filter({
    String query = '',
    String muscleGroup = 'All',
    String equipment = 'All',
    List<ExerciseDefinition> customExercises = const [],
  }) {
    final q = query.trim().toLowerCase();
    final all = [...customExercises, ...exercises];
    return all.where((ex) {
      final matchesMuscle = muscleGroup == 'All' ||
          ex.muscleGroup.toLowerCase() == muscleGroup.toLowerCase();
      final matchesEquipment = equipment == 'All' ||
          ex.equipment.toLowerCase() == equipment.toLowerCase();
      final matchesQuery = q.isEmpty ||
          ex.name.toLowerCase().contains(q) ||
          ex.muscleGroup.toLowerCase().contains(q) ||
          ex.equipment.toLowerCase().contains(q) ||
          ex.primaryMuscles.toLowerCase().contains(q);
      return matchesMuscle && matchesEquipment && matchesQuery;
    }).toList();
  }
}
