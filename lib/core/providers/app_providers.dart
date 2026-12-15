import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/l10n/app_strings.dart';
import '../data/exercise_database.dart';
import '../models/app_settings.dart';
import '../models/body_measurement.dart';
import '../models/daily_habits.dart';
import '../models/muscle_group.dart';
import '../models/user_profile.dart';
import '../models/workout_log.dart';
import '../models/workout_program.dart';
import '../storage/storage_service.dart';
import '../utils/fitness_calculator.dart';

const _uuid = Uuid();

/// Must be overridden at app startup with initialized [HiveStorageService]
/// (or [MemoryStorageService] in tests).
final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError('storageServiceProvider must be overridden');
});

/// Bottom navigation tab index (0=Home, 1=Explorer, 2=Programs, 3=Analytics, 4=Profile).
final navigationIndexProvider = StateProvider<int>((ref) => 0);

// ===================== SETTINGS =====================
class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier(this._storage) : super(_storage.getSettings());
  final StorageService _storage;

  Future<void> update(AppSettings next) async {
    state = next;
    await _storage.saveSettings(next);
  }

  Future<void> toggleLanguage() async {
    await update(
      state.copyWith(languageCode: state.isTurkish ? 'en' : 'tr'),
    );
  }

  void refresh() => state = _storage.getSettings();
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier(ref.watch(storageServiceProvider));
});

final stringsProvider = Provider<AppStrings>((ref) {
  final settings = ref.watch(settingsProvider);
  return AppStrings(settings.isTurkish);
});

// ===================== USER PROFILE =====================
class ProfileNotifier extends StateNotifier<UserProfile> {
  ProfileNotifier(this._storage) : super(_storage.getProfile());
  final StorageService _storage;

  Future<void> update(UserProfile profile) async {
    state = profile;
    await _storage.saveProfile(profile);
  }

  void refresh() => state = _storage.getProfile();
}

final profileProvider =
    StateNotifierProvider<ProfileNotifier, UserProfile>((ref) {
  return ProfileNotifier(ref.watch(storageServiceProvider));
});

final nutritionMetricsProvider = Provider<NutritionMetrics>((ref) {
  final profile = ref.watch(profileProvider);
  return FitnessCalculator.calculateNutrition(profile);
});

final smartRecommendationProvider = Provider<SmartRecommendation>((ref) {
  final profile = ref.watch(profileProvider);
  final metrics = ref.watch(nutritionMetricsProvider);
  return FitnessCalculator.generateRecommendations(profile, metrics);
});

// ===================== WORKOUT PROGRAMS =====================
class ProgramsNotifier extends StateNotifier<List<WorkoutProgram>> {
  ProgramsNotifier(this._storage) : super(_storage.getPrograms());
  final StorageService _storage;

  Future<void> setActiveProgram(String programId) async {
    state = [
      for (final p in state) p.copyWith(isActive: p.id == programId),
    ];
    await _storage.savePrograms(state);
  }

  Future<void> upsertProgram(WorkoutProgram program) async {
    final idx = state.indexWhere((p) => p.id == program.id);
    if (idx >= 0) {
      final updated = List<WorkoutProgram>.from(state);
      updated[idx] = program;
      state = updated;
    } else {
      state = [...state, program];
    }
    await _storage.savePrograms(state);
  }

  Future<void> deleteProgram(String programId) async {
    final remaining = state.where((p) => p.id != programId).toList();
    if (remaining.isEmpty) return;
    if (!remaining.any((p) => p.isActive)) {
      remaining[0] = remaining[0].copyWith(isActive: true);
    }
    state = remaining;
    await _storage.savePrograms(state);
  }

  void refresh() => state = _storage.getPrograms();
}

final programsProvider =
    StateNotifierProvider<ProgramsNotifier, List<WorkoutProgram>>((ref) {
  return ProgramsNotifier(ref.watch(storageServiceProvider));
});

final activeProgramProvider = Provider<WorkoutProgram?>((ref) {
  final programs = ref.watch(programsProvider);
  if (programs.isEmpty) return null;
  return programs.firstWhere(
    (p) => p.isActive,
    orElse: () => programs.first,
  );
});

// ===================== WORKOUT LOGS =====================
class WorkoutLogsNotifier extends StateNotifier<List<WorkoutLog>> {
  WorkoutLogsNotifier(this._storage) : super(_storage.getWorkoutLogs());
  final StorageService _storage;

  Future<void> addLog(WorkoutLog log) async {
    await _storage.saveWorkoutLog(log);
    state = _storage.getWorkoutLogs();
  }

  Future<void> deleteLog(String id) async {
    await _storage.deleteWorkoutLog(id);
    state = _storage.getWorkoutLogs();
  }

  void refresh() => state = _storage.getWorkoutLogs();
}

final workoutLogsProvider =
    StateNotifierProvider<WorkoutLogsNotifier, List<WorkoutLog>>((ref) {
  return WorkoutLogsNotifier(ref.watch(storageServiceProvider));
});

/// Muscle recovery heatmap across all 18 muscles from logs in the last 72h.
final recoveryHeatmapProvider =
    Provider<Map<MuscleGroup, MuscleRecoveryInfo>>((ref) {
  final logs = ref.watch(workoutLogsProvider);
  return FitnessCalculator.calculateRecoveryHeatmap(
    logs: logs,
    exerciseById: ExerciseDatabase.byId,
  );
});

final streakProvider = Provider<int>((ref) {
  final logs = ref.watch(workoutLogsProvider);
  return FitnessCalculator.calculateStreakDays(logs);
});

// ===================== BODY MEASUREMENTS =====================
class MeasurementsNotifier extends StateNotifier<List<BodyMeasurement>> {
  MeasurementsNotifier(this._storage) : super(_storage.getMeasurements());
  final StorageService _storage;

  Future<void> add(BodyMeasurement item) async {
    await _storage.saveMeasurement(item);
    state = _storage.getMeasurements();
  }

  Future<void> remove(String id) async {
    await _storage.deleteMeasurement(id);
    state = _storage.getMeasurements();
  }

  void refresh() => state = _storage.getMeasurements();
}

final measurementsProvider =
    StateNotifierProvider<MeasurementsNotifier, List<BodyMeasurement>>((ref) {
  return MeasurementsNotifier(ref.watch(storageServiceProvider));
});

// ===================== DAILY HABITS (WATER & SUPPLEMENTS) =====================
String todayDateKey([DateTime? dt]) {
  final d = dt ?? DateTime.now();
  return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

class DailyHabitsNotifier extends StateNotifier<DailyHabitLog> {
  DailyHabitsNotifier(this._storage, int defaultGoal)
      : super(
          _storage.getDailyHabit(
            todayDateKey(),
            defaultWaterGoalMl: defaultGoal,
          ),
        );

  final StorageService _storage;

  Future<void> addWater(int deltaMl) async {
    final nextMl = (state.waterMl + deltaMl).clamp(0, 10000);
    state = state.copyWith(waterMl: nextMl);
    await _storage.saveDailyHabit(state);
  }

  Future<void> setWaterGoal(int goalMl) async {
    state = state.copyWith(waterGoalMl: goalMl.clamp(1000, 8000));
    await _storage.saveDailyHabit(state);
  }

  Future<void> toggleSupplement(String supplementId) async {
    final map = Map<String, bool>.from(state.takenSupplements);
    map[supplementId] = !(map[supplementId] ?? false);
    state = state.copyWith(takenSupplements: map);
    await _storage.saveDailyHabit(state);
  }

  void refresh(int defaultGoal) {
    state = _storage.getDailyHabit(
      todayDateKey(),
      defaultWaterGoalMl: defaultGoal,
    );
  }
}

final supplementsListProvider =
    StateNotifierProvider<SupplementsListNotifier, List<SupplementItem>>((ref) {
  return SupplementsListNotifier(ref.watch(storageServiceProvider));
});

class SupplementsListNotifier extends StateNotifier<List<SupplementItem>> {
  SupplementsListNotifier(this._storage) : super(_storage.getSupplements());
  final StorageService _storage;

  Future<void> addSupplement(String name, String dosage) async {
    final item = SupplementItem(
      id: _uuid.v4(),
      nameTr: name,
      nameEn: name,
      dosage: dosage,
    );
    state = [...state, item];
    await _storage.saveSupplements(state);
  }

  Future<void> removeSupplement(String id) async {
    state = state.where((s) => s.id != id).toList();
    await _storage.saveSupplements(state);
  }

  void refresh() => state = _storage.getSupplements();
}

final dailyHabitProvider =
    StateNotifierProvider<DailyHabitsNotifier, DailyHabitLog>((ref) {
  final storage = ref.watch(storageServiceProvider);
  final metrics = ref.watch(nutritionMetricsProvider);
  return DailyHabitsNotifier(storage, metrics.recommendedWaterMl);
});

/// Helper to seed realistic sample progression & recovery logs for immediate demo preview.
Future<void> seedSampleData(WidgetRef ref) async {
  final now = DateTime.now();
  final logsNotifier = ref.read(workoutLogsProvider.notifier);
  final measNotifier = ref.read(measurementsProvider.notifier);

  final sampleLogs = [
    // 14 days ago - Upper A
    WorkoutLog(
      id: 'demo_log_1',
      date: now.subtract(const Duration(days: 14)),
      programId: 'tpl_upper_lower_4d',
      dayId: 'ul_day_1',
      dayName: 'Üst Vücut A',
      durationSeconds: 3420,
      exercises: const [
        LoggedExercise(
          exerciseId: 'bb_bench_press',
          sets: [
            LoggedSet(setNumber: 1, weightKg: 75, reps: 8, completed: true),
            LoggedSet(setNumber: 2, weightKg: 77.5, reps: 8, completed: true),
            LoggedSet(setNumber: 3, weightKg: 80, reps: 7, completed: true),
          ],
        ),
        LoggedExercise(
          exerciseId: 'bb_bent_row',
          sets: [
            LoggedSet(setNumber: 1, weightKg: 70, reps: 8, completed: true),
            LoggedSet(setNumber: 2, weightKg: 72.5, reps: 8, completed: true),
            LoggedSet(setNumber: 3, weightKg: 72.5, reps: 8, completed: true),
          ],
        ),
      ],
    ),
    // 7 days ago - Upper A (Progressive overload)
    WorkoutLog(
      id: 'demo_log_2',
      date: now.subtract(const Duration(days: 7)),
      programId: 'tpl_upper_lower_4d',
      dayId: 'ul_day_1',
      dayName: 'Üst Vücut A',
      durationSeconds: 3580,
      exercises: const [
        LoggedExercise(
          exerciseId: 'bb_bench_press',
          sets: [
            LoggedSet(setNumber: 1, weightKg: 77.5, reps: 8, completed: true),
            LoggedSet(setNumber: 2, weightKg: 80, reps: 8, completed: true),
            LoggedSet(setNumber: 3, weightKg: 82.5, reps: 7, completed: true, isPR: true),
          ],
        ),
        LoggedExercise(
          exerciseId: 'bb_bent_row',
          sets: [
            LoggedSet(setNumber: 1, weightKg: 72.5, reps: 8, completed: true),
            LoggedSet(setNumber: 2, weightKg: 75, reps: 8, completed: true),
            LoggedSet(setNumber: 3, weightKg: 75, reps: 8, completed: true, isPR: true),
          ],
        ),
      ],
    ),
    // 32 hours ago - Lower A (Shows amber recovering on Quads/Glutes!)
    WorkoutLog(
      id: 'demo_log_3',
      date: now.subtract(const Duration(hours: 34)),
      programId: 'tpl_upper_lower_4d',
      dayId: 'ul_day_2',
      dayName: 'Alt Vücut A',
      durationSeconds: 3720,
      exercises: const [
        LoggedExercise(
          exerciseId: 'bb_back_squat',
          sets: [
            LoggedSet(setNumber: 1, weightKg: 100, reps: 8, completed: true),
            LoggedSet(setNumber: 2, weightKg: 105, reps: 7, completed: true),
            LoggedSet(setNumber: 3, weightKg: 110, reps: 6, completed: true, isPR: true),
          ],
        ),
        LoggedExercise(
          exerciseId: 'bb_romanian_deadlift',
          sets: [
            LoggedSet(setNumber: 1, weightKg: 90, reps: 10, completed: true),
            LoggedSet(setNumber: 2, weightKg: 95, reps: 9, completed: true),
            LoggedSet(setNumber: 3, weightKg: 95, reps: 8, completed: true),
          ],
        ),
      ],
    ),
    // 10 hours ago - Upper A (Shows red fatigued on Chest/Triceps/Front Delts!)
    WorkoutLog(
      id: 'demo_log_4',
      date: now.subtract(const Duration(hours: 10)),
      programId: 'tpl_upper_lower_4d',
      dayId: 'ul_day_1',
      dayName: 'Üst Vücut A',
      durationSeconds: 3640,
      exercises: const [
        LoggedExercise(
          exerciseId: 'bb_bench_press',
          sets: [
            LoggedSet(setNumber: 1, weightKg: 80, reps: 8, completed: true),
            LoggedSet(setNumber: 2, weightKg: 82.5, reps: 8, completed: true),
            LoggedSet(setNumber: 3, weightKg: 85, reps: 7, completed: true, isPR: true),
            LoggedSet(setNumber: 4, weightKg: 85, reps: 6, completed: true),
          ],
        ),
        LoggedExercise(
          exerciseId: 'db_incline_press',
          sets: [
            LoggedSet(setNumber: 1, weightKg: 30, reps: 10, completed: true),
            LoggedSet(setNumber: 2, weightKg: 32.5, reps: 9, completed: true),
            LoggedSet(setNumber: 3, weightKg: 32.5, reps: 8, completed: true),
          ],
        ),
        LoggedExercise(
          exerciseId: 'cable_tricep_pushdown',
          sets: [
            LoggedSet(setNumber: 1, weightKg: 30, reps: 12, completed: true),
            LoggedSet(setNumber: 2, weightKg: 32.5, reps: 12, completed: true),
            LoggedSet(setNumber: 3, weightKg: 35, reps: 10, completed: true),
          ],
        ),
      ],
    ),
  ];

  for (final l in sampleLogs) {
    await logsNotifier.addLog(l);
  }

  final sampleMeasurements = [
    BodyMeasurement(
      id: 'demo_m_1',
      date: now.subtract(const Duration(days: 28)),
      weightKg: 76.8,
      chestCm: 101.0,
      waistCm: 83.5,
      armsCm: 36.8,
      thighsCm: 57.5,
      bodyFatPercent: 15.8,
    ),
    BodyMeasurement(
      id: 'demo_m_2',
      date: now.subtract(const Duration(days: 14)),
      weightKg: 77.5,
      chestCm: 102.0,
      waistCm: 82.8,
      armsCm: 37.3,
      thighsCm: 58.2,
      bodyFatPercent: 15.2,
    ),
    BodyMeasurement(
      id: 'demo_m_3',
      date: now.subtract(const Duration(days: 1)),
      weightKg: 78.2,
      chestCm: 103.2,
      waistCm: 82.0,
      armsCm: 37.9,
      thighsCm: 59.0,
      bodyFatPercent: 14.6,
    ),
  ];

  for (final m in sampleMeasurements) {
    await measNotifier.add(m);
  }
}
