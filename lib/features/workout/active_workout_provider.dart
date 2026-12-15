import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/models/workout_log.dart';
import '../../core/models/workout_program.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/fitness_calculator.dart';

const _uuid = Uuid();

class ActiveWorkoutState {
  const ActiveWorkoutState({
    required this.programId,
    required this.dayId,
    required this.dayName,
    required this.startedAt,
    required this.elapsedSeconds,
    required this.exercises,
    this.restRemainingSeconds = 0,
    this.restTotalSeconds = 0,
    this.isRestRunning = false,
    this.lastPrMessage,
  });

  final String programId;
  final String dayId;
  final String dayName;
  final DateTime startedAt;
  final int elapsedSeconds;
  final List<LoggedExercise> exercises;
  final int restRemainingSeconds;
  final int restTotalSeconds;
  final bool isRestRunning;
  final String? lastPrMessage;

  double get totalVolumeKg =>
      exercises.fold<double>(0, (sum, e) => sum + e.totalVolumeKg);

  int get completedSetsCount =>
      exercises.fold<int>(0, (sum, e) => sum + e.completedSetsCount);

  int get totalSetsCount =>
      exercises.fold<int>(0, (sum, e) => sum + e.sets.length);

  ActiveWorkoutState copyWith({
    String? programId,
    String? dayId,
    String? dayName,
    DateTime? startedAt,
    int? elapsedSeconds,
    List<LoggedExercise>? exercises,
    int? restRemainingSeconds,
    int? restTotalSeconds,
    bool? isRestRunning,
    String? lastPrMessage,
    bool clearPrMessage = false,
  }) {
    return ActiveWorkoutState(
      programId: programId ?? this.programId,
      dayId: dayId ?? this.dayId,
      dayName: dayName ?? this.dayName,
      startedAt: startedAt ?? this.startedAt,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      exercises: exercises ?? this.exercises,
      restRemainingSeconds: restRemainingSeconds ?? this.restRemainingSeconds,
      restTotalSeconds: restTotalSeconds ?? this.restTotalSeconds,
      isRestRunning: isRestRunning ?? this.isRestRunning,
      lastPrMessage:
          clearPrMessage ? null : (lastPrMessage ?? this.lastPrMessage),
    );
  }
}

class ActiveWorkoutNotifier extends StateNotifier<ActiveWorkoutState?> {
  ActiveWorkoutNotifier(this._ref) : super(null);

  final Ref _ref;
  Timer? _ticker;

  void _ensureTicker() {
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      final current = state;
      if (current == null) {
        _stopTicker();
        return;
      }
      int nextRest = current.restRemainingSeconds;
      bool running = current.isRestRunning;
      if (running && nextRest > 0) {
        nextRest -= 1;
        if (nextRest == 0) {
          running = false;
          _triggerRestCompleteAlert();
        }
      }
      state = current.copyWith(
        elapsedSeconds: current.elapsedSeconds + 1,
        restRemainingSeconds: nextRest,
        isRestRunning: running,
      );
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<void> _triggerRestCompleteAlert() async {
    final settings = _ref.read(settingsProvider);
    if (settings.hapticsEnabled) {
      await HapticFeedback.heavyImpact();
    }
    if (settings.soundEnabled) {
      await SystemSound.play(SystemSoundType.alert);
    }
  }

  /// Looks up the most recent logged sets for [exerciseId] from offline history.
  List<LoggedSet> getPreviousSessionSets(String exerciseId) {
    final logs = _ref.read(workoutLogsProvider);
    for (final log in logs) {
      for (final ex in log.exercises) {
        if (ex.exerciseId == exerciseId && ex.sets.any((s) => s.completed)) {
          return ex.sets.where((s) => s.completed).toList();
        }
      }
    }
    return const [];
  }

  /// Highest historical estimated 1RM for [exerciseId] across all past sessions.
  double getHistoricalBest1RM(String exerciseId) {
    final logs = _ref.read(workoutLogsProvider);
    double best = 0;
    for (final log in logs) {
      for (final ex in log.exercises) {
        if (ex.exerciseId == exerciseId && ex.bestEstimated1RM > best) {
          best = ex.bestEstimated1RM;
        }
      }
    }
    return best;
  }

  void startFromDay({
    required String programId,
    required WorkoutDay day,
    required bool isTr,
  }) {
    final loggedExercises = day.exercises.map((pe) {
      final prev = getPreviousSessionSets(pe.exerciseId);
      final sets = List<LoggedSet>.generate(pe.sets, (idx) {
        final prevSet = idx < prev.length
            ? prev[idx]
            : (prev.isNotEmpty ? prev.last : null);
        return LoggedSet(
          setNumber: idx + 1,
          weightKg: prevSet?.weightKg ?? 0,
          reps: prevSet?.reps ?? pe.minReps,
          completed: false,
        );
      });
      return LoggedExercise(
        exerciseId: pe.exerciseId,
        sets: sets,
        targetRepRange: pe.repRangeLabel,
        restSeconds: pe.restSeconds,
      );
    }).toList();

    state = ActiveWorkoutState(
      programId: programId,
      dayId: day.id,
      dayName: day.name(isTr),
      startedAt: DateTime.now(),
      elapsedSeconds: 0,
      exercises: loggedExercises,
    );
    _ensureTicker();
  }

  void startFreestyle({required bool isTr, List<String> initialExerciseIds = const []}) {
    final defaultRest = _ref.read(settingsProvider).defaultRestSeconds;
    final exercises = initialExerciseIds.map((id) {
      final prev = getPreviousSessionSets(id);
      return LoggedExercise(
        exerciseId: id,
        targetRepRange: '8-12',
        restSeconds: defaultRest,
        sets: List<LoggedSet>.generate(
          3,
          (i) => LoggedSet(
            setNumber: i + 1,
            weightKg: i < prev.length ? prev[i].weightKg : 0,
            reps: i < prev.length ? prev[i].reps : 10,
            completed: false,
          ),
        ),
      );
    }).toList();

    state = ActiveWorkoutState(
      programId: 'freestyle',
      dayId: 'freestyle_${DateTime.now().millisecondsSinceEpoch}',
      dayName: isTr ? 'Serbest Antrenman' : 'Freestyle Workout',
      startedAt: DateTime.now(),
      elapsedSeconds: 0,
      exercises: exercises,
    );
    _ensureTicker();
  }

  void addExercise(String exerciseId) {
    final current = state;
    if (current == null) return;
    final defaultRest = _ref.read(settingsProvider).defaultRestSeconds;
    final prev = getPreviousSessionSets(exerciseId);
    final newEx = LoggedExercise(
      exerciseId: exerciseId,
      targetRepRange: '8-12',
      restSeconds: defaultRest,
      sets: List<LoggedSet>.generate(
        3,
        (i) => LoggedSet(
          setNumber: i + 1,
          weightKg: i < prev.length ? prev[i].weightKg : 0,
          reps: i < prev.length ? prev[i].reps : 10,
          completed: false,
        ),
      ),
    );
    state = current.copyWith(exercises: [...current.exercises, newEx]);
  }

  /// One-tap swap of an exercise in the active workout with an alternative!
  bool swapExercise({
    required String currentExerciseId,
    required String replacementExerciseId,
  }) {
    final current = state;
    if (current == null) return false;
    final idx = current.exercises
        .indexWhere((e) => e.exerciseId == currentExerciseId);
    if (idx < 0) return false;

    final prev = getPreviousSessionSets(replacementExerciseId);
    final oldEx = current.exercises[idx];
    final newSets = List<LoggedSet>.generate(oldEx.sets.length, (i) {
      final prevSet = i < prev.length ? prev[i] : null;
      return LoggedSet(
        setNumber: i + 1,
        weightKg: prevSet?.weightKg ?? oldEx.sets[i].weightKg,
        reps: prevSet?.reps ?? oldEx.sets[i].reps,
        completed: false,
      );
    });

    final updated = List<LoggedExercise>.from(current.exercises);
    updated[idx] = oldEx.copyWith(
      exerciseId: replacementExerciseId,
      sets: newSets,
    );
    state = current.copyWith(exercises: updated);
    return true;
  }

  void removeExercise(int exerciseIndex) {
    final current = state;
    if (current == null) return;
    final updated = List<LoggedExercise>.from(current.exercises)
      ..removeAt(exerciseIndex);
    state = current.copyWith(exercises: updated);
  }

  void addSet(int exerciseIndex) {
    final current = state;
    if (current == null) return;
    final ex = current.exercises[exerciseIndex];
    final last = ex.sets.isNotEmpty ? ex.sets.last : null;
    final nextSet = LoggedSet(
      setNumber: ex.sets.length + 1,
      weightKg: last?.weightKg ?? 0,
      reps: last?.reps ?? 10,
      completed: false,
    );
    final updated = List<LoggedExercise>.from(current.exercises);
    updated[exerciseIndex] = ex.copyWith(sets: [...ex.sets, nextSet]);
    state = current.copyWith(exercises: updated);
  }

  void removeSet(int exerciseIndex, int setIndex) {
    final current = state;
    if (current == null) return;
    final ex = current.exercises[exerciseIndex];
    if (ex.sets.length <= 1) return;
    final sets = List<LoggedSet>.from(ex.sets)..removeAt(setIndex);
    final renumbered = [
      for (int i = 0; i < sets.length; i++) sets[i].copyWith(setNumber: i + 1),
    ];
    final updated = List<LoggedExercise>.from(current.exercises);
    updated[exerciseIndex] = ex.copyWith(sets: renumbered);
    state = current.copyWith(exercises: updated);
  }

  void updateSetValues({
    required int exerciseIndex,
    required int setIndex,
    double? weightKg,
    int? reps,
  }) {
    final current = state;
    if (current == null) return;
    final ex = current.exercises[exerciseIndex];
    final sets = List<LoggedSet>.from(ex.sets);
    final target = sets[setIndex];
    sets[setIndex] = target.copyWith(
      weightKg: weightKg ?? target.weightKg,
      reps: reps ?? target.reps,
    );
    final updated = List<LoggedExercise>.from(current.exercises);
    updated[exerciseIndex] = ex.copyWith(sets: sets);
    state = current.copyWith(exercises: updated);
  }

  Future<bool> toggleSetCompleted(int exerciseIndex, int setIndex) async {
    final current = state;
    if (current == null) return false;
    final ex = current.exercises[exerciseIndex];
    final sets = List<LoggedSet>.from(ex.sets);
    final target = sets[setIndex];
    final nextCompleted = !target.completed;

    bool achievedPR = false;
    String? prMsg;
    if (nextCompleted && target.weightKg > 0 && target.reps > 0) {
      final est1RM =
          FitnessCalculator.calculateEpley1RM(target.weightKg, target.reps);
      final histBest = getHistoricalBest1RM(ex.exerciseId);
      // Also compare against earlier completed sets in the same workout
      double sessionBest = histBest;
      for (int i = 0; i < sets.length; i++) {
        if (i != setIndex && sets[i].completed && sets[i].estimated1RM > sessionBest) {
          sessionBest = sets[i].estimated1RM;
        }
      }
      if (est1RM > sessionBest && est1RM > 0) {
        achievedPR = true;
        prMsg = '${est1RM.toStringAsFixed(1)} kg e1RM';
      }
    }

    sets[setIndex] = target.copyWith(
      completed: nextCompleted,
      isPR: nextCompleted && achievedPR,
    );
    final updated = List<LoggedExercise>.from(current.exercises);
    updated[exerciseIndex] = ex.copyWith(sets: sets);

    final settings = _ref.read(settingsProvider);
    if (nextCompleted && settings.hapticsEnabled) {
      await (achievedPR
          ? HapticFeedback.heavyImpact()
          : HapticFeedback.mediumImpact());
    }

    state = current.copyWith(
      exercises: updated,
      restRemainingSeconds: nextCompleted ? ex.restSeconds : current.restRemainingSeconds,
      restTotalSeconds: nextCompleted ? ex.restSeconds : current.restTotalSeconds,
      isRestRunning: nextCompleted ? true : current.isRestRunning,
      lastPrMessage: achievedPR ? prMsg : null,
      clearPrMessage: !achievedPR,
    );
    return achievedPR;
  }

  void startRestTimer(int seconds) {
    final current = state;
    if (current == null) return;
    state = current.copyWith(
      restRemainingSeconds: seconds,
      restTotalSeconds: seconds,
      isRestRunning: true,
    );
  }

  void adjustRestTimer(int deltaSeconds) {
    final current = state;
    if (current == null) return;
    final next = (current.restRemainingSeconds + deltaSeconds).clamp(0, 600);
    state = current.copyWith(
      restRemainingSeconds: next,
      restTotalSeconds:
          next > current.restTotalSeconds ? next : current.restTotalSeconds,
      isRestRunning: next > 0,
    );
  }

  void skipRestTimer() {
    final current = state;
    if (current == null) return;
    state = current.copyWith(
      restRemainingSeconds: 0,
      isRestRunning: false,
    );
  }

  Future<WorkoutLog?> finishAndSave({String notes = ''}) async {
    final current = state;
    if (current == null) return null;

    final log = WorkoutLog(
      id: _uuid.v4(),
      date: DateTime.now(),
      programId: current.programId,
      dayId: current.dayId,
      dayName: current.dayName,
      durationSeconds: current.elapsedSeconds,
      exercises: current.exercises,
      notes: notes,
    );

    await _ref.read(workoutLogsProvider.notifier).addLog(log);
    _stopTicker();
    state = null;
    return log;
  }

  void discard() {
    _stopTicker();
    state = null;
  }

  @override
  void dispose() {
    _stopTicker();
    super.dispose();
  }
}

final activeWorkoutProvider =
    StateNotifierProvider<ActiveWorkoutNotifier, ActiveWorkoutState?>((ref) {
  return ActiveWorkoutNotifier(ref);
});
