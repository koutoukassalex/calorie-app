import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../data/exercise_database.dart';
import '../../models/exercise_definition.dart';
import '../../models/exercise_entry.dart';
import '../../models/user_profile.dart';
import '../../models/workout_routine.dart';
import '../../services/ai_service.dart';

class _EditableSetRow {
  bool isWarmup;
  final TextEditingController weightCtrl;
  final TextEditingController repsCtrl;

  _EditableSetRow({
    this.isWarmup = false,
    required String weightText,
    required String repsText,
  })  : weightCtrl = TextEditingController(text: weightText),
        repsCtrl = TextEditingController(text: repsText);

  void dispose() {
    weightCtrl.dispose();
    repsCtrl.dispose();
  }
}

class AddExerciseModal extends StatefulWidget {
  final UserProfile profile;
  final Function(ExerciseEntry) onAddExercise;
  final List<ExerciseDefinition> customExercises;
  final Function(ExerciseDefinition)? onSaveCustomExercise;
  final Function(String id)? onDeleteCustomExercise;
  final ExerciseEntry? Function(String? exerciseId, String name)?
      findLastPerformance;
  final double Function(String? exerciseId, String name)? getBest1RM;
  final ExerciseEntry? initialEntry;
  final List<WorkoutRoutine> routines;
  final Function(WorkoutRoutine)? onSaveCustomRoutine;
  final Function(String id)? onDeleteCustomRoutine;

  const AddExerciseModal({
    super.key,
    required this.profile,
    required this.onAddExercise,
    this.customExercises = const [],
    this.onSaveCustomExercise,
    this.onDeleteCustomExercise,
    this.findLastPerformance,
    this.getBest1RM,
    this.initialEntry,
    this.routines = const [],
    this.onSaveCustomRoutine,
    this.onDeleteCustomRoutine,
  });

  @override
  State<AddExerciseModal> createState() => _AddExerciseModalState();
}

class _AddExerciseModalState extends State<AddExerciseModal>
    with SingleTickerProviderStateMixin {
  static const double _lbsPerKg = 2.20462;

  late TabController _tabController;

  // Library state
  final _searchController = TextEditingController();
  String _selectedMuscle = 'All';
  String _selectedEquipment = 'All';
  late List<ExerciseDefinition> _customExercises;
  late List<ExerciseDefinition> _filteredExercises;

  // Selected exercise set-logger state
  ExerciseDefinition? _activeExercise;
  late bool _useLbs;
  final List<_EditableSetRow> _setRows = [];
  final _durationController = TextEditingController(text: '30');
  final _caloriesController = TextEditingController();
  final _notesController = TextEditingController();
  bool _manualCaloriesOverride = false;
  bool _isEstimating = false;

  // Inline Rest Timer state
  Timer? _restTimer;
  int _restPresetSeconds = 90;
  int _restRemainingSeconds = 0;
  bool _restRunning = false;
  bool _restCompleted = false;

  // Routines state
  late List<WorkoutRoutine> _routines;
  bool _creatingRoutine = false;
  final _routineNameController = TextEditingController();
  final List<RoutineExerciseItem> _draftRoutineExercises = [];
  final _routineSearchController = TextEditingController();

  // Quick / Cardio tab controllers
  final _quickNameController = TextEditingController();
  final _quickDurationController = TextEditingController(text: '30');
  final _quickCaloriesController = TextEditingController();
  bool _quickEstimating = false;

  // Custom Exercise tab controllers
  final _customNameController = TextEditingController();
  String _customMuscle = 'Chest';
  String _customEquipment = 'Dumbbell';
  ExerciseCategory _customCategory = ExerciseCategory.strength;
  final _customMetController = TextEditingController(text: '5.5');

  @override
  void initState() {
    super.initState();
    _useLbs = widget.profile.isImperial;
    _tabController = TabController(length: 4, vsync: this);
    _customExercises = List<ExerciseDefinition>.from(widget.customExercises);
    _routines = widget.routines.isNotEmpty
        ? List<WorkoutRoutine>.from(widget.routines)
        : List<WorkoutRoutine>.from(WorkoutRoutine.builtInRoutines);
    _filteredExercises = ExerciseDatabase.filter(
      customExercises: _customExercises,
    );

    final editing = widget.initialEntry;
    if (editing != null) {
      if (editing.isStrengthWorkout) {
        final def = ExerciseDatabase.findById(editing.exerciseId) ??
            ExerciseDefinition(
              id: editing.exerciseId ?? 'custom_${editing.id}',
              name: editing.name,
              muscleGroup: editing.muscleGroup ?? 'Full Body',
              equipment: editing.equipment ?? 'Barbell',
              category: ExerciseCategory.strength,
              met: 5.5,
              emoji: '🏋️',
              primaryMuscles: editing.muscleGroup ?? 'Full Body',
            );
        _openExerciseLogger(def, preloadSets: editing.sets, existingEntry: editing);
      } else {
        _tabController.index = 2;
        _quickNameController.text = editing.name;
        _quickDurationController.text = editing.durationMinutes.toString();
        _quickCaloriesController.text = editing.caloriesBurned.round().toString();
      }
    }
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    _tabController.dispose();
    _searchController.dispose();
    _routineNameController.dispose();
    _routineSearchController.dispose();
    _durationController.dispose();
    _caloriesController.dispose();
    _notesController.dispose();
    _quickNameController.dispose();
    _quickDurationController.dispose();
    _quickCaloriesController.dispose();
    _customNameController.dispose();
    _customMetController.dispose();
    for (final row in _setRows) {
      row.dispose();
    }
    super.dispose();
  }

  double _displayWeight(double kg) {
    final val = _useLbs ? kg * _lbsPerKg : kg;
    return val;
  }

  double _toKg(double displayVal) {
    return _useLbs ? displayVal / _lbsPerKg : displayVal;
  }

  String _formatNum(double v) {
    if (v == 0) return '0';
    return v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);
  }

  void _refreshFilter() {
    setState(() {
      _filteredExercises = ExerciseDatabase.filter(
        query: _searchController.text,
        muscleGroup: _selectedMuscle,
        equipment: _selectedEquipment,
        customExercises: _customExercises,
      );
    });
  }

  bool _isCustomExercise(ExerciseDefinition ex) {
    return _customExercises.any((e) => e.id == ex.id);
  }

  void _clearSetRows() {
    for (final row in _setRows) {
      row.dispose();
    }
    _setRows.clear();
  }

  void _startRestTimer([int? overrideSeconds]) {
    _restTimer?.cancel();
    final target = (overrideSeconds ?? _restPresetSeconds).clamp(15, 600);
    setState(() {
      _restPresetSeconds = overrideSeconds ?? _restPresetSeconds;
      _restRemainingSeconds = target;
      _restRunning = true;
      _restCompleted = false;
    });
    _restTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_restRemainingSeconds <= 1) {
        t.cancel();
        setState(() {
          _restRemainingSeconds = 0;
          _restRunning = false;
          _restCompleted = true;
        });
      } else {
        setState(() => _restRemainingSeconds--);
      }
    });
  }

  void _pauseOrResumeRestTimer() {
    if (_restRunning) {
      _restTimer?.cancel();
      setState(() => _restRunning = false);
    } else if (_restRemainingSeconds > 0) {
      _startRestTimer(_restRemainingSeconds);
    } else {
      _startRestTimer(_restPresetSeconds);
    }
  }

  void _adjustRestTimer(int deltaSeconds) {
    setState(() {
      _restRemainingSeconds =
          (_restRemainingSeconds + deltaSeconds).clamp(0, 600);
      if (_restRemainingSeconds == 0) {
        _restTimer?.cancel();
        _restRunning = false;
      }
    });
  }

  void _resetRestTimer() {
    _restTimer?.cancel();
    setState(() {
      _restRemainingSeconds = 0;
      _restRunning = false;
      _restCompleted = false;
    });
  }

  void _logFullRoutine(WorkoutRoutine routine) {
    final baseTs = DateTime.now().microsecondsSinceEpoch;
    for (int i = 0; i < routine.exercises.length; i++) {
      final item = routine.exercises[i];
      final def = ExerciseDatabase.findById(item.exerciseId) ??
          ExerciseDefinition(
            id: item.exerciseId,
            name: item.name,
            muscleGroup: 'Full Body',
            equipment: 'Barbell',
            category: ExerciseCategory.strength,
            met: 5.5,
            emoji: '🏋️',
            primaryMuscles: 'Full Body',
          );
      final last = widget.findLastPerformance?.call(def.id, def.name);
      final List<ExerciseSet> sets;
      if (last != null && last.sets.isNotEmpty) {
        sets = last.sets
            .map((s) => ExerciseSet(
                  setNumber: s.setNumber,
                  weightKg: s.weightKg,
                  reps: s.reps,
                  isWarmup: s.isWarmup,
                ))
            .toList();
      } else {
        sets = List.generate(
          item.targetSets,
          (sIdx) => ExerciseSet(
            setNumber: sIdx + 1,
            weightKg: item.defaultWeightKg,
            reps: item.targetReps,
          ),
        );
      }
      final mins = (sets.length * 3).clamp(6, 45);
      final kcal = def.estimateCalories(
        userWeightKg: widget.profile.weightKg,
        durationMinutes: mins,
      );
      widget.onAddExercise(
        ExerciseEntry(
          id: '${baseTs}_r_$i',
          name: def.name,
          durationMinutes: mins,
          caloriesBurned: kcal,
          exerciseId: def.id,
          muscleGroup: def.muscleGroup,
          equipment: def.equipment,
          sets: sets,
        ),
      );
    }
    Navigator.pop(context);
  }

  void _saveNewRoutine() {
    final name = _routineNameController.text.trim();
    if (name.isEmpty || _draftRoutineExercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a routine name and at least one exercise.'),
        ),
      );
      return;
    }
    final routine = WorkoutRoutine(
      id: 'routine_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      emoji: '💪',
      subtitle: '${_draftRoutineExercises.length} custom exercises',
      exercises: List<RoutineExerciseItem>.from(_draftRoutineExercises),
      isBuiltIn: false,
    );
    widget.onSaveCustomRoutine?.call(routine);
    setState(() {
      _routines.insert(0, routine);
      _creatingRoutine = false;
      _routineNameController.clear();
      _routineSearchController.clear();
      _draftRoutineExercises.clear();
    });
  }

  void _openExerciseLogger(
    ExerciseDefinition def, {
    List<ExerciseSet>? preloadSets,
    ExerciseEntry? existingEntry,
  }) {
    _clearSetRows();
    _manualCaloriesOverride = existingEntry != null;
    _notesController.text = existingEntry?.notes ?? '';

    if (def.category == ExerciseCategory.cardio &&
        (preloadSets == null || preloadSets.isEmpty)) {
      final mins = existingEntry?.durationMinutes ?? 30;
      _durationController.text = mins.toString();
      _caloriesController.text = existingEntry != null
          ? existingEntry.caloriesBurned.round().toString()
          : def
              .estimateCalories(
                userWeightKg: widget.profile.weightKg,
                durationMinutes: mins,
              )
              .round()
              .toString();
    } else {
      List<ExerciseSet> seedSets;
      if (preloadSets != null && preloadSets.isNotEmpty) {
        seedSets = preloadSets;
      } else {
        final last = widget.findLastPerformance?.call(def.id, def.name);
        if (last != null && last.sets.isNotEmpty) {
          seedSets = last.sets;
        } else {
          final defaultW = def.category == ExerciseCategory.bodyweight ? 0.0 : 20.0;
          seedSets = [
            ExerciseSet(setNumber: 1, weightKg: defaultW, reps: 10),
            ExerciseSet(setNumber: 2, weightKg: defaultW, reps: 10),
            ExerciseSet(setNumber: 3, weightKg: defaultW, reps: 10),
          ];
        }
      }
      for (final s in seedSets) {
        _setRows.add(
          _EditableSetRow(
            isWarmup: s.isWarmup,
            weightText: _formatNum(_displayWeight(s.weightKg)),
            repsText: s.reps.toString(),
          ),
        );
      }
      final estMins = existingEntry?.durationMinutes ??
          (_setRows.length * 3).clamp(5, 120);
      _durationController.text = estMins.toString();
      _caloriesController.text = existingEntry != null
          ? existingEntry.caloriesBurned.round().toString()
          : def
              .estimateCalories(
                userWeightKg: widget.profile.weightKg,
                durationMinutes: estMins,
              )
              .round()
              .toString();
    }

    setState(() {
      _activeExercise = def;
    });
  }

  void _recomputeAutoCalories() {
    final def = _activeExercise;
    if (def == null || _manualCaloriesOverride) return;
    final mins = int.tryParse(_durationController.text) ??
        (_setRows.length * 3).clamp(5, 120);
    final est = def.estimateCalories(
      userWeightKg: widget.profile.weightKg,
      durationMinutes: mins,
    );
    _caloriesController.text = est.round().toString();
  }

  void _addSetRow({bool copyLast = true}) {
    String weightText = '20';
    String repsText = '10';
    if (copyLast && _setRows.isNotEmpty) {
      weightText = _setRows.last.weightCtrl.text;
      repsText = _setRows.last.repsCtrl.text;
    } else if (_activeExercise?.category == ExerciseCategory.bodyweight) {
      weightText = '0';
    }
    setState(() {
      _setRows.add(_EditableSetRow(weightText: weightText, repsText: repsText));
      if (!_manualCaloriesOverride) {
        _durationController.text = (_setRows.length * 3).clamp(5, 120).toString();
        _recomputeAutoCalories();
      }
    });
  }

  void _toggleUnit(bool toLbs) {
    if (_useLbs == toLbs) return;
    setState(() {
      for (final row in _setRows) {
        final cur = double.tryParse(row.weightCtrl.text) ?? 0.0;
        final converted = toLbs ? cur * _lbsPerKg : cur / _lbsPerKg;
        row.weightCtrl.text = _formatNum(converted);
      }
      _useLbs = toLbs;
    });
  }

  List<ExerciseSet> _buildCurrentSets() {
    final out = <ExerciseSet>[];
    for (int i = 0; i < _setRows.length; i++) {
      final row = _setRows[i];
      final dispW = double.tryParse(row.weightCtrl.text.trim()) ?? 0.0;
      final reps = int.tryParse(row.repsCtrl.text.trim()) ?? 0;
      if (reps > 0 || dispW > 0) {
        out.add(
          ExerciseSet(
            setNumber: i + 1,
            weightKg: _toKg(dispW).clamp(0.0, 500.0),
            reps: reps.clamp(0, 500),
            isWarmup: row.isWarmup,
          ),
        );
      }
    }
    return out;
  }

  double _currentTotalVolumeDisplay(List<ExerciseSet> sets) {
    final volKg = sets
        .where((s) => !s.isWarmup)
        .fold(0.0, (sum, s) => sum + s.volumeKg);
    return _useLbs ? volKg * _lbsPerKg : volKg;
  }

  double _currentBest1RMKg(List<ExerciseSet> sets) {
    double best = 0.0;
    for (final s in sets.where((s) => !s.isWarmup)) {
      final est = s.estimated1RM;
      if (est > best) best = est;
    }
    return best;
  }

  Future<void> _estimateActiveWithAI() async {
    final def = _activeExercise;
    if (def == null) return;
    final mins = int.tryParse(_durationController.text) ?? 30;
    setState(() => _isEstimating = true);
    try {
      final burned = await AIService.estimateExerciseCalories(
        activityName: def.name,
        durationMinutes: mins,
        userWeightKg: widget.profile.weightKg,
        profile: widget.profile,
      );
      if (!mounted) return;
      setState(() {
        _manualCaloriesOverride = true;
        _caloriesController.text = burned.round().toString();
      });
    } catch (_) {
      // Fallback already shown
    } finally {
      if (mounted) setState(() => _isEstimating = false);
    }
  }

  void _saveActiveExercise() {
    final def = _activeExercise;
    if (def == null) return;
    final sets = def.category == ExerciseCategory.cardio
        ? const <ExerciseSet>[]
        : _buildCurrentSets();

    if (def.category != ExerciseCategory.cardio && sets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one set with reps to log.')),
      );
      return;
    }

    final duration = int.tryParse(_durationController.text) ??
        (sets.isNotEmpty ? (sets.length * 3).clamp(5, 120) : 30);
    final calories = double.tryParse(_caloriesController.text) ??
        def.estimateCalories(
          userWeightKg: widget.profile.weightKg,
          durationMinutes: duration,
        );

    final entry = ExerciseEntry(
      id: widget.initialEntry?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: def.name,
      durationMinutes: duration > 0 ? duration : 1,
      caloriesBurned: calories > 0 ? calories : 50.0,
      timestamp: widget.initialEntry?.timestamp ?? DateTime.now(),
      exerciseId: def.id,
      muscleGroup: def.muscleGroup,
      equipment: def.equipment,
      notes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
      sets: sets,
    );

    widget.onAddExercise(entry);
    Navigator.pop(context);
  }

  Future<void> _estimateQuickCalories() async {
    final activity = _quickNameController.text.trim();
    final duration = int.tryParse(_quickDurationController.text) ?? 30;
    if (activity.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an activity name first')),
      );
      return;
    }
    setState(() => _quickEstimating = true);
    try {
      final burned = await AIService.estimateExerciseCalories(
        activityName: activity,
        durationMinutes: duration,
        userWeightKg: widget.profile.weightKg,
        profile: widget.profile,
      );
      if (!mounted) return;
      _quickCaloriesController.text = burned.round().toString();
    } catch (_) {
      if (!mounted) return;
      _quickCaloriesController.text = (duration * 6).toString();
    } finally {
      if (mounted) setState(() => _quickEstimating = false);
    }
  }

  void _submitQuickCardio() {
    final name = _quickNameController.text.trim();
    final duration = int.tryParse(_quickDurationController.text) ?? 0;
    final calories = double.tryParse(_quickCaloriesController.text) ?? 0.0;
    if (name.isEmpty || calories <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid exercise details')),
      );
      return;
    }
    final entry = ExerciseEntry(
      id: widget.initialEntry?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      durationMinutes: duration > 0 ? duration : 30,
      caloriesBurned: calories,
      timestamp: widget.initialEntry?.timestamp ?? DateTime.now(),
      muscleGroup: 'Cardio',
    );
    widget.onAddExercise(entry);
    Navigator.pop(context);
  }

  void _createCustomExercise() {
    final name = _customNameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter an exercise name')),
      );
      return;
    }
    final met = (double.tryParse(_customMetController.text) ?? 5.5)
        .clamp(2.0, 15.0);
    final def = ExerciseDefinition(
      id: 'custom_ex_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      muscleGroup: _customMuscle,
      equipment: _customEquipment,
      category: _customCategory,
      met: met,
      emoji: _customCategory == ExerciseCategory.cardio ? '🏃' : '🏋️',
      primaryMuscles: _customMuscle,
    );
    widget.onSaveCustomExercise?.call(def);
    setState(() {
      _customExercises.insert(0, def);
      _customNameController.clear();
    });
    _refreshFilter();
    _tabController.index = 0;
    _openExerciseLogger(def);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 8),
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: theme.dividerColor.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          if (_activeExercise != null) ...[
            Expanded(child: _buildActiveSetLogger(theme, accent)),
          ] else ...[
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [accent, accent.withValues(alpha: 0.72)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.fitness_center_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Log Workout',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          '${ExerciseDatabase.exercises.length + _customExercises.length} exercises • Log sets, weight & reps',
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            TabBar(
              controller: _tabController,
              indicatorColor: accent,
              labelColor: accent,
              unselectedLabelColor:
                  theme.colorScheme.onSurface.withValues(alpha: 0.6),
              tabs: const [
                Tab(text: 'Exercises'),
                Tab(text: 'Routines'),
                Tab(text: 'Cardio'),
                Tab(text: '+ Custom'),
              ],
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildLibraryTab(theme, accent),
                  _buildRoutinesTab(theme, accent),
                  _buildQuickCardioTab(theme, accent),
                  _buildCustomTab(theme, accent),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ===== TAB 1: Exercise Library =====
  Widget _buildLibraryTab(ThemeData theme, Color accent) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => _refreshFilter(),
            decoration: InputDecoration(
              hintText: 'Search bench, squat, curl, cardio...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _refreshFilter();
                      },
                    )
                  : null,
            ),
          ),
        ),

        // Muscle Group Chips
        SizedBox(
          height: 34,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            itemCount: ExerciseDatabase.muscleGroups.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, idx) {
              final muscle = ExerciseDatabase.muscleGroups[idx];
              final isSel = _selectedMuscle == muscle;
              return ChoiceChip(
                label: Text(
                  muscle,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSel ? FontWeight.bold : FontWeight.w500,
                    color: isSel ? Colors.white : null,
                  ),
                ),
                selected: isSel,
                selectedColor: accent,
                visualDensity: VisualDensity.compact,
                onSelected: (_) {
                  _selectedMuscle = muscle;
                  _refreshFilter();
                },
              );
            },
          ),
        ),
        const SizedBox(height: 6),

        // Equipment Chips
        SizedBox(
          height: 32,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            itemCount: ExerciseDatabase.equipmentTypes.length,
            separatorBuilder: (_, __) => const SizedBox(width: 6),
            itemBuilder: (_, idx) {
              final eq = ExerciseDatabase.equipmentTypes[idx];
              final isSel = _selectedEquipment == eq;
              return FilterChip(
                label: Text(
                  eq,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: isSel ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
                selected: isSel,
                selectedColor: accent.withValues(alpha: 0.2),
                visualDensity: VisualDensity.compact,
                onSelected: (_) {
                  _selectedEquipment = eq;
                  _refreshFilter();
                },
              );
            },
          ),
        ),
        const SizedBox(height: 6),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: Row(
            children: [
              Text(
                '${_filteredExercises.length} matching exercises',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: _filteredExercises.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('🏋️', style: TextStyle(fontSize: 32)),
                      const SizedBox(height: 8),
                      const Text('No exercises match your filters'),
                      TextButton(
                        onPressed: () {
                          _searchController.clear();
                          _selectedMuscle = 'All';
                          _selectedEquipment = 'All';
                          _refreshFilter();
                        },
                        child: const Text('Clear Filters'),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                  itemCount: _filteredExercises.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, idx) {
                    final ex = _filteredExercises[idx];
                    final isCustom = _isCustomExercise(ex);
                    final best1RM = widget.getBest1RM?.call(ex.id, ex.name) ?? 0.0;

                    return ListTile(
                      dense: true,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Text(ex.emoji, style: const TextStyle(fontSize: 22)),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              ex.name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isCustom)
                            Container(
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Custom',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: accent,
                                ),
                              ),
                            ),
                        ],
                      ),
                      subtitle: Text(
                        best1RM > 0
                            ? '${ex.muscleGroup} • ${ex.equipment} • PR ~${best1RM.round()} kg'
                            : '${ex.muscleGroup} • ${ex.equipment} • ${ex.primaryMuscles}',
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.58),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isCustom && widget.onDeleteCustomExercise != null)
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18),
                              color: Colors.redAccent.withValues(alpha: 0.7),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                widget.onDeleteCustomExercise!(ex.id);
                                setState(() {
                                  _customExercises
                                      .removeWhere((e) => e.id == ex.id);
                                });
                                _refreshFilter();
                              },
                            ),
                          const Icon(Icons.chevron_right_rounded, size: 20),
                        ],
                      ),
                      onTap: () => _openExerciseLogger(ex),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ===== ACTIVE EXERCISE SET / WEIGHT / REPS LOGGER =====
  Widget _buildActiveSetLogger(ThemeData theme, Color accent) {
    final def = _activeExercise!;
    final isCardio = def.category == ExerciseCategory.cardio;
    final currentSets = isCardio ? const <ExerciseSet>[] : _buildCurrentSets();
    final volDisplay = _currentTotalVolumeDisplay(currentSets);
    final currentBest1RM = _currentBest1RMKg(currentSets);
    final allTimeBest1RM =
        widget.getBest1RM?.call(def.id, def.name) ?? 0.0;
    final isNewPR =
        widget.initialEntry == null && currentBest1RM > 0 && currentBest1RM > allTimeBest1RM + 0.2;
    final lastPerf =
        widget.findLastPerformance?.call(def.id, def.name);
    final unitLabel = _useLbs ? 'lb' : 'kg';

    return Column(
      children: [
        // Logger Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () {
                  if (widget.initialEntry != null) {
                    Navigator.pop(context);
                  } else {
                    setState(() => _activeExercise = null);
                  }
                },
              ),
              Text(def.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      def.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${def.muscleGroup} • ${def.equipment}',
                      style: TextStyle(
                        fontSize: 11,
                        color: theme.colorScheme.onSurface
                            .withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isCardio) ...[
                ChoiceChip(
                  label: const Text('kg', style: TextStyle(fontSize: 11)),
                  selected: !_useLbs,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => _toggleUnit(false),
                ),
                const SizedBox(width: 4),
                ChoiceChip(
                  label: const Text('lb', style: TextStyle(fontSize: 11)),
                  selected: _useLbs,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => _toggleUnit(true),
                ),
              ],
            ],
          ),
        ),
        const Divider(height: 1),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (def.tip.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: accent.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      children: [
                        const Text('💡 ', style: TextStyle(fontSize: 14)),
                        Expanded(
                          child: Text(
                            def.tip,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.85),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                if (!isCardio && lastPerf != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: AppTheme.gradientCardDecoration(
                      context: context,
                      borderRadius: 14,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Previous Session',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                lastPerf.workingSets
                                    .take(4)
                                    .map((s) =>
                                        '${_formatNum(_displayWeight(s.weightKg))}×${s.reps}')
                                    .join(', '),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (allTimeBest1RM > 0)
                                Text(
                                  'All-Time Est. 1RM: ${_formatNum(_displayWeight(allTimeBest1RM))} $unitLabel',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            _openExerciseLogger(
                              def,
                              preloadSets: lastPerf.sets,
                            );
                          },
                          child: const Text(
                            'Copy',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                if (!isCardio) ...[
                  // Inline Rest Countdown Timer
                  _buildRestTimerBar(theme, accent),
                  const SizedBox(height: 12),

                  // Live Volume / 1RM / PR Summary
                  Row(
                    children: [
                      Expanded(
                        child: _summaryPill(
                          theme,
                          'Working Sets',
                          '${currentSets.where((s) => !s.isWarmup).length}',
                          accent,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _summaryPill(
                          theme,
                          'Volume',
                          '${volDisplay.round()} $unitLabel',
                          const Color(0xFF3B82F6),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _summaryPill(
                          theme,
                          isNewPR ? '🏆 NEW PR 1RM' : 'Est. 1RM',
                          currentBest1RM > 0
                              ? '${_formatNum(_displayWeight(currentBest1RM))} $unitLabel'
                              : '--',
                          isNewPR
                              ? const Color(0xFFF59E0B)
                              : const Color(0xFF8B5CF6),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Table Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 44,
                          child: Text(
                            'SET',
                            style: _headerStyle(theme),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              'WEIGHT ($unitLabel)',
                              style: _headerStyle(theme),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Center(
                            child: Text('REPS', style: _headerStyle(theme)),
                          ),
                        ),
                        const SizedBox(width: 34),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Set Rows
                  ...List.generate(_setRows.length, (i) {
                    final row = _setRows[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      decoration: AppTheme.gradientCardDecoration(
                        context: context,
                        accentGlow: row.isWarmup ? const Color(0xFFF59E0B) : null,
                        isSelected: row.isWarmup,
                        borderRadius: 12,
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() => row.isWarmup = !row.isWarmup);
                            },
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: row.isWarmup
                                    ? const Color(0xFFF59E0B)
                                        .withValues(alpha: 0.2)
                                    : accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Text(
                                  row.isWarmup ? 'W' : '${i + 1}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: row.isWarmup
                                        ? const Color(0xFFF59E0B)
                                        : accent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: row.weightCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              textAlign: TextAlign.center,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 8,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: row.repsCtrl,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 8,
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            color: Colors.redAccent.withValues(alpha: 0.75),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            onPressed: _setRows.length > 1
                                ? () {
                                    setState(() {
                                      final removed = _setRows.removeAt(i);
                                      removed.dispose();
                                      if (!_manualCaloriesOverride) {
                                        _durationController.text =
                                            (_setRows.length * 3)
                                                .clamp(5, 120)
                                                .toString();
                                        _recomputeAutoCalories();
                                      }
                                    });
                                  }
                                : null,
                          ),
                        ],
                      ),
                    );
                  }),

                  Text(
                    'Tip: Tap set number to mark as Warmup (W).',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: theme.colorScheme.onSurface
                          .withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _addSetRow(copyLast: true),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add Set'),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Duration & Calories Burned
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _recomputeAutoCalories(),
                        decoration: const InputDecoration(
                          labelText: 'Duration (min)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _caloriesController,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _manualCaloriesOverride = true,
                        decoration: const InputDecoration(
                          labelText: 'Burned (kcal)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _isEstimating ? null : _estimateActiveWithAI,
                    icon: _isEstimating
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome, size: 16),
                    label: Text(
                      _isEstimating
                          ? 'Estimating...'
                          : 'Refine Burn with AI',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),

                const SizedBox(height: 8),
                TextField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    hintText: 'e.g. Great form, increase +2.5 kg next time',
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bottom Save Button
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Container(
              width: double.infinity,
              height: 52,
              decoration: AppTheme.gradientButtonDecoration(
                gradientColors: [accent, accent.withValues(alpha: 0.78)],
                borderRadius: 16,
              ),
              child: ElevatedButton.icon(
                onPressed: _saveActiveExercise,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.check_rounded),
                label: Text(
                  widget.initialEntry != null
                      ? 'Update Workout'
                      : isCardio
                          ? 'Save Cardio Session'
                          : 'Log Workout (${currentSets.where((s) => !s.isWarmup).length} sets)',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  TextStyle _headerStyle(ThemeData theme) {
    return TextStyle(
      fontSize: 10,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.5,
      color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
    );
  }

  Widget _summaryPill(
    ThemeData theme,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: theme.colorScheme.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildRestTimerBar(ThemeData theme, Color accent) {
    final mins = (_restRemainingSeconds ~/ 60).toString().padLeft(1, '0');
    final secs = (_restRemainingSeconds % 60).toString().padLeft(2, '0');
    final progress = _restPresetSeconds > 0 && _restRemainingSeconds > 0
        ? (_restRemainingSeconds / _restPresetSeconds).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.gradientCardDecoration(
        context: context,
        accentGlow: _restCompleted
            ? const Color(0xFF10B981)
            : (_restRunning ? accent : null),
        isSelected: _restRunning || _restCompleted,
        borderRadius: 14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.timer_outlined,
                size: 18,
                color: _restCompleted ? const Color(0xFF10B981) : accent,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _restCompleted
                      ? 'Rest Complete — Start Next Set! 💪'
                      : _restRemainingSeconds > 0
                          ? 'Rest Timer: $mins:$secs'
                          : 'Rest Timer (Preset: ${_restPresetSeconds}s)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: _restCompleted
                        ? const Color(0xFF10B981)
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
              if (_restRemainingSeconds > 0) ...[
                IconButton(
                  icon: Icon(
                    _restRunning
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    size: 20,
                  ),
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 30, minHeight: 30),
                  onPressed: _pauseOrResumeRestTimer,
                ),
                IconButton(
                  icon: const Icon(Icons.stop_rounded, size: 18),
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 30, minHeight: 30),
                  onPressed: _resetRestTimer,
                ),
              ],
            ],
          ),
          if (_restRemainingSeconds > 0) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: theme.dividerColor.withValues(alpha: 0.25),
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final sec in [60, 90, 120, 180])
                ChoiceChip(
                  label: Text('${sec}s', style: const TextStyle(fontSize: 11)),
                  selected: _restPresetSeconds == sec && _restRunning,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => _startRestTimer(sec),
                ),
              if (_restRemainingSeconds > 0) ...[
                ActionChip(
                  label: const Text('-15s', style: TextStyle(fontSize: 11)),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _adjustRestTimer(-15),
                ),
                ActionChip(
                  label: const Text('+15s', style: TextStyle(fontSize: 11)),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _adjustRestTimer(15),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ===== TAB 2: Workout Routines (Push / Pull / Legs / Custom) =====
  Widget _buildRoutinesTab(ThemeData theme, Color accent) {
    if (_creatingRoutine) {
      final q = _routineSearchController.text.trim().toLowerCase();
      final pool = ExerciseDatabase.filter(
        query: q,
        customExercises: _customExercises,
      ).where((e) => e.category != ExerciseCategory.cardio).take(30).toList();

      return SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => setState(() => _creatingRoutine = false),
                ),
                const Text(
                  'Create Workout Routine',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _routineNameController,
              decoration: const InputDecoration(
                labelText: 'Routine Name',
                hintText: 'e.g. Upper Body Power',
              ),
            ),
            const SizedBox(height: 10),
            if (_draftRoutineExercises.isNotEmpty) ...[
              Text(
                'Selected (${_draftRoutineExercises.length}):',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: accent,
                ),
              ),
              const SizedBox(height: 6),
              ...List.generate(_draftRoutineExercises.length, (i) {
                final item = _draftRoutineExercises[i];
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.name, style: const TextStyle(fontSize: 13)),
                  subtitle: Text(
                    '${item.targetSets} sets × ${item.targetReps} reps',
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: () =>
                        setState(() => _draftRoutineExercises.removeAt(i)),
                  ),
                );
              }),
            ],
            TextField(
              controller: _routineSearchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Tap exercises below to add (3×10 default)',
                prefixIcon: Icon(Icons.search, size: 18),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: theme.dividerColor.withValues(alpha: 0.4),
                ),
              ),
              child: ListView.separated(
                itemCount: pool.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, idx) {
                  final ex = pool[idx];
                  return ListTile(
                    dense: true,
                    leading:
                        Text(ex.emoji, style: const TextStyle(fontSize: 18)),
                    title: Text(ex.name, style: const TextStyle(fontSize: 13)),
                    subtitle: Text(
                      '${ex.muscleGroup} • ${ex.equipment}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: const Icon(Icons.add_circle_outline, size: 18),
                    onTap: () {
                      setState(() {
                        _draftRoutineExercises.add(
                          RoutineExerciseItem(
                            exerciseId: ex.id,
                            name: ex.name,
                            targetSets: 3,
                            targetReps: 10,
                            defaultWeightKg:
                                ex.category == ExerciseCategory.bodyweight
                                    ? 0
                                    : 20,
                          ),
                        );
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saveNewRoutine,
                icon: const Icon(Icons.save_rounded),
                label: const Text('Save Workout Routine'),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Workout Templates',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                onPressed: () => setState(() => _creatingRoutine = true),
                icon: const Icon(Icons.add, size: 18),
                label:
                    const Text('New Routine', style: TextStyle(fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              itemCount: _routines.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final routine = _routines[idx];
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.gradientCardDecoration(
                    context: context,
                    borderRadius: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            routine.emoji,
                            style: const TextStyle(fontSize: 22),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  routine.name,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (routine.subtitle.isNotEmpty)
                                  Text(
                                    routine.subtitle,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.6),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (!routine.isBuiltIn &&
                              widget.onDeleteCustomRoutine != null)
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 18),
                              color: Colors.redAccent.withValues(alpha: 0.7),
                              onPressed: () {
                                widget.onDeleteCustomRoutine!(routine.id);
                                setState(() => _routines.removeAt(idx));
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: routine.exercises.map((item) {
                          return ActionChip(
                            label: Text(
                              '${item.name} (${item.targetSets}×${item.targetReps})',
                              style: const TextStyle(fontSize: 11),
                            ),
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              final def =
                                  ExerciseDatabase.findById(item.exerciseId) ??
                                      ExerciseDefinition(
                                        id: item.exerciseId,
                                        name: item.name,
                                        muscleGroup: 'Full Body',
                                        equipment: 'Barbell',
                                        category: ExerciseCategory.strength,
                                        met: 5.5,
                                        emoji: '🏋️',
                                        primaryMuscles: 'Full Body',
                                      );
                              final seed = List.generate(
                                item.targetSets,
                                (sIdx) => ExerciseSet(
                                  setNumber: sIdx + 1,
                                  weightKg: item.defaultWeightKg,
                                  reps: item.targetReps,
                                ),
                              );
                              _openExerciseLogger(def, preloadSets: seed);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _logFullRoutine(routine),
                          icon: const Icon(Icons.playlist_add_check_rounded,
                              size: 18),
                          label: Text(
                            'Log Full Routine (${routine.exercises.length} exercises)',
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ===== TAB 3: Quick / Cardio Entry =====
  Widget _buildQuickCardioTab(ThemeData theme, Color accent) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _quickNameController,
            decoration: const InputDecoration(
              labelText: 'Activity Name',
              hintText: 'e.g. HIIT Workout, Running, Cycling',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _quickDurationController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Duration (min)',
                    hintText: '30',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _quickCaloriesController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Burned (kcal)',
                    hintText: '220',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _quickEstimating ? null : _estimateQuickCalories,
              icon: _quickEstimating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome, size: 18),
              label: Text(
                _quickEstimating
                    ? 'Calculating with AI...'
                    : '✨ Estimate Calories with AI',
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            height: 50,
            decoration: AppTheme.gradientButtonDecoration(
              gradientColors: [accent, accent.withValues(alpha: 0.78)],
              borderRadius: 14,
            ),
            child: ElevatedButton.icon(
              onPressed: _submitQuickCardio,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.check),
              label: const Text('Add Activity to Log'),
            ),
          ),
        ],
      ),
    );
  }

  // ===== TAB 3: Custom Exercise Creator =====
  Widget _buildCustomTab(ThemeData theme, Color accent) {
    final muscleOptions =
        ExerciseDatabase.muscleGroups.where((m) => m != 'All').toList();
    final equipOptions =
        ExerciseDatabase.equipmentTypes.where((e) => e != 'All').toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create Reusable Exercise',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Saved exercises appear right inside the Exercise Library for future weight & rep tracking.',
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _customNameController,
            decoration: const InputDecoration(
              labelText: 'Exercise Name',
              hintText: 'e.g. Smith Machine Split Squat',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey('cm_$_customMuscle'),
                  initialValue: _customMuscle,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Muscle Group'),
                  items: muscleOptions
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _customMuscle = v);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  key: ValueKey('ce_$_customEquipment'),
                  initialValue: _customEquipment,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Equipment'),
                  items: equipOptions
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _customEquipment = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<ExerciseCategory>(
                  key: ValueKey('cc_${_customCategory.name}'),
                  initialValue: _customCategory,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Type'),
                  items: const [
                    DropdownMenuItem(
                      value: ExerciseCategory.strength,
                      child: Text('Strength (Weight/Reps)'),
                    ),
                    DropdownMenuItem(
                      value: ExerciseCategory.bodyweight,
                      child: Text('Bodyweight'),
                    ),
                    DropdownMenuItem(
                      value: ExerciseCategory.cardio,
                      child: Text('Cardio (Duration)'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _customCategory = v);
                  },
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 96,
                child: TextField(
                  controller: _customMetController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'MET'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            height: 50,
            decoration: AppTheme.gradientButtonDecoration(
              gradientColors: [accent, accent.withValues(alpha: 0.78)],
              borderRadius: 14,
            ),
            child: ElevatedButton.icon(
              onPressed: _createCustomExercise,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Save & Start Logging Sets'),
            ),
          ),
        ],
      ),
    );
  }
}
