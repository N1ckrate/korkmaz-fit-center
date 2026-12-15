import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/starter_programs.dart';
import '../models/app_settings.dart';
import '../models/body_measurement.dart';
import '../models/daily_habits.dart';
import '../models/user_profile.dart';
import '../models/workout_log.dart';
import '../models/workout_program.dart';
import 'storage_service.dart';

class HiveStorageService implements StorageService {
  static const String _metaBoxName = 'kfc_meta_box';
  static const String _programsBoxName = 'kfc_programs_box';
  static const String _logsBoxName = 'kfc_logs_box';
  static const String _measurementsBoxName = 'kfc_measurements_box';
  static const String _habitsBoxName = 'kfc_habits_box';

  late Box<String> _metaBox;
  late Box<String> _programsBox;
  late Box<String> _logsBox;
  late Box<String> _measurementsBox;
  late Box<String> _habitsBox;

  @override
  Future<void> init() async {
    await Hive.initFlutter();
    _metaBox = await Hive.openBox<String>(_metaBoxName);
    _programsBox = await Hive.openBox<String>(_programsBoxName);
    _logsBox = await Hive.openBox<String>(_logsBoxName);
    _measurementsBox = await Hive.openBox<String>(_measurementsBoxName);
    _habitsBox = await Hive.openBox<String>(_habitsBoxName);

    // Seed starter programs on first launch
    if (_programsBox.isEmpty) {
      await savePrograms(StarterPrograms.all);
    }
    if (!_metaBox.containsKey('supplements')) {
      await saveSupplements(SupplementItem.defaults);
    }
  }

  @override
  AppSettings getSettings() {
    final raw = _metaBox.get('settings');
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return const AppSettings();
    }
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _metaBox.put('settings', jsonEncode(settings.toJson()));
  }

  @override
  UserProfile getProfile() {
    final raw = _metaBox.get('profile');
    if (raw == null) return const UserProfile();
    try {
      return UserProfile.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return const UserProfile();
    }
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    await _metaBox.put('profile', jsonEncode(profile.toJson()));
  }

  @override
  List<WorkoutProgram> getPrograms() {
    final list = <WorkoutProgram>[];
    for (final raw in _programsBox.values) {
      try {
        list.add(
          WorkoutProgram.fromJson(
            Map<String, dynamic>.from(jsonDecode(raw) as Map),
          ),
        );
      } catch (_) {}
    }
    if (list.isEmpty) return StarterPrograms.all;
    return list;
  }

  @override
  Future<void> savePrograms(List<WorkoutProgram> programs) async {
    await _programsBox.clear();
    for (final p in programs) {
      await _programsBox.put(p.id, jsonEncode(p.toJson()));
    }
  }

  @override
  List<WorkoutLog> getWorkoutLogs() {
    final list = <WorkoutLog>[];
    for (final raw in _logsBox.values) {
      try {
        list.add(
          WorkoutLog.fromJson(
            Map<String, dynamic>.from(jsonDecode(raw) as Map),
          ),
        );
      } catch (_) {}
    }
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Future<void> saveWorkoutLog(WorkoutLog log) async {
    await _logsBox.put(log.id, jsonEncode(log.toJson()));
  }

  @override
  Future<void> deleteWorkoutLog(String id) async {
    await _logsBox.delete(id);
  }

  @override
  List<BodyMeasurement> getMeasurements() {
    final list = <BodyMeasurement>[];
    for (final raw in _measurementsBox.values) {
      try {
        list.add(
          BodyMeasurement.fromJson(
            Map<String, dynamic>.from(jsonDecode(raw) as Map),
          ),
        );
      } catch (_) {}
    }
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Future<void> saveMeasurement(BodyMeasurement measurement) async {
    await _measurementsBox.put(
      measurement.id,
      jsonEncode(measurement.toJson()),
    );
  }

  @override
  Future<void> deleteMeasurement(String id) async {
    await _measurementsBox.delete(id);
  }

  @override
  DailyHabitLog getDailyHabit(String dateKey, {int defaultWaterGoalMl = 3000}) {
    final raw = _habitsBox.get(dateKey);
    if (raw == null) {
      return DailyHabitLog(dateKey: dateKey, waterGoalMl: defaultWaterGoalMl);
    }
    try {
      return DailyHabitLog.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return DailyHabitLog(dateKey: dateKey, waterGoalMl: defaultWaterGoalMl);
    }
  }

  @override
  Future<void> saveDailyHabit(DailyHabitLog habit) async {
    await _habitsBox.put(habit.dateKey, jsonEncode(habit.toJson()));
  }

  @override
  List<SupplementItem> getSupplements() {
    final raw = _metaBox.get('supplements');
    if (raw == null) return SupplementItem.defaults;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => SupplementItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return SupplementItem.defaults;
    }
  }

  @override
  Future<void> saveSupplements(List<SupplementItem> items) async {
    await _metaBox.put(
      'supplements',
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  @override
  String exportBackupJson() {
    final allHabits = <Map<String, dynamic>>[];
    for (final raw in _habitsBox.values) {
      try {
        allHabits.add(Map<String, dynamic>.from(jsonDecode(raw) as Map));
      } catch (_) {}
    }
    final payload = {
      'app': 'Korkmaz Fit Center',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': getSettings().toJson(),
      'profile': getProfile().toJson(),
      'programs': getPrograms().map((p) => p.toJson()).toList(),
      'workoutLogs': getWorkoutLogs().map((l) => l.toJson()).toList(),
      'measurements': getMeasurements().map((m) => m.toJson()).toList(),
      'supplements': getSupplements().map((s) => s.toJson()).toList(),
      'dailyHabits': allHabits,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  @override
  Future<void> importBackupJson(String jsonString) async {
    final decoded = jsonDecode(jsonString);
    if (decoded is! Map) {
      throw const FormatException('Invalid JSON backup structure');
    }
    final map = Map<String, dynamic>.from(decoded);
    if (map['app'] != 'Korkmaz Fit Center') {
      throw const FormatException('Not a Korkmaz Fit Center backup file');
    }

    if (map['settings'] is Map) {
      await saveSettings(
        AppSettings.fromJson(Map<String, dynamic>.from(map['settings'] as Map)),
      );
    }
    if (map['profile'] is Map) {
      await saveProfile(
        UserProfile.fromJson(Map<String, dynamic>.from(map['profile'] as Map)),
      );
    }
    if (map['programs'] is List) {
      final programs = (map['programs'] as List)
          .map((p) => WorkoutProgram.fromJson(Map<String, dynamic>.from(p as Map)))
          .toList();
      if (programs.isNotEmpty) {
        await savePrograms(programs);
      }
    }
    if (map['workoutLogs'] is List) {
      await _logsBox.clear();
      for (final rawLog in (map['workoutLogs'] as List)) {
        final log = WorkoutLog.fromJson(Map<String, dynamic>.from(rawLog as Map));
        await saveWorkoutLog(log);
      }
    }
    if (map['measurements'] is List) {
      await _measurementsBox.clear();
      for (final rawM in (map['measurements'] as List)) {
        final m =
            BodyMeasurement.fromJson(Map<String, dynamic>.from(rawM as Map));
        await saveMeasurement(m);
      }
    }
    if (map['supplements'] is List) {
      final items = (map['supplements'] as List)
          .map((s) => SupplementItem.fromJson(Map<String, dynamic>.from(s as Map)))
          .toList();
      if (items.isNotEmpty) {
        await saveSupplements(items);
      }
    }
    if (map['dailyHabits'] is List) {
      await _habitsBox.clear();
      for (final rawH in (map['dailyHabits'] as List)) {
        final h = DailyHabitLog.fromJson(Map<String, dynamic>.from(rawH as Map));
        if (h.dateKey.isNotEmpty) {
          await saveDailyHabit(h);
        }
      }
    }
  }
}

/// Lightweight in-memory storage used for unit and widget tests.
class MemoryStorageService implements StorageService {
  AppSettings _settings = const AppSettings();
  UserProfile _profile = const UserProfile();
  List<WorkoutProgram> _programs = List<WorkoutProgram>.from(StarterPrograms.all);
  final Map<String, WorkoutLog> _logs = {};
  final Map<String, BodyMeasurement> _measurements = {};
  final Map<String, DailyHabitLog> _habits = {};
  List<SupplementItem> _supplements = List<SupplementItem>.from(SupplementItem.defaults);

  @override
  Future<void> init() async {}

  @override
  AppSettings getSettings() => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async => _settings = settings;

  @override
  UserProfile getProfile() => _profile;

  @override
  Future<void> saveProfile(UserProfile profile) async => _profile = profile;

  @override
  List<WorkoutProgram> getPrograms() => List<WorkoutProgram>.from(_programs);

  @override
  Future<void> savePrograms(List<WorkoutProgram> programs) async =>
      _programs = List<WorkoutProgram>.from(programs);

  @override
  List<WorkoutLog> getWorkoutLogs() {
    final list = _logs.values.toList()..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Future<void> saveWorkoutLog(WorkoutLog log) async => _logs[log.id] = log;

  @override
  Future<void> deleteWorkoutLog(String id) async => _logs.remove(id);

  @override
  List<BodyMeasurement> getMeasurements() {
    final list = _measurements.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Future<void> saveMeasurement(BodyMeasurement measurement) async =>
      _measurements[measurement.id] = measurement;

  @override
  Future<void> deleteMeasurement(String id) async => _measurements.remove(id);

  @override
  DailyHabitLog getDailyHabit(String dateKey, {int defaultWaterGoalMl = 3000}) {
    return _habits[dateKey] ??
        DailyHabitLog(dateKey: dateKey, waterGoalMl: defaultWaterGoalMl);
  }

  @override
  Future<void> saveDailyHabit(DailyHabitLog habit) async =>
      _habits[habit.dateKey] = habit;

  @override
  List<SupplementItem> getSupplements() => List<SupplementItem>.from(_supplements);

  @override
  Future<void> saveSupplements(List<SupplementItem> items) async =>
      _supplements = List<SupplementItem>.from(items);

  @override
  String exportBackupJson() {
    return const JsonEncoder.withIndent('  ').convert({
      'app': 'Korkmaz Fit Center',
      'schemaVersion': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': _settings.toJson(),
      'profile': _profile.toJson(),
      'programs': _programs.map((p) => p.toJson()).toList(),
      'workoutLogs': getWorkoutLogs().map((l) => l.toJson()).toList(),
      'measurements': getMeasurements().map((m) => m.toJson()).toList(),
      'supplements': _supplements.map((s) => s.toJson()).toList(),
      'dailyHabits': _habits.values.map((h) => h.toJson()).toList(),
    });
  }

  @override
  Future<void> importBackupJson(String jsonString) async {
    final decoded = jsonDecode(jsonString);
    if (decoded is! Map || decoded['app'] != 'Korkmaz Fit Center') {
      throw const FormatException('Invalid backup JSON');
    }
    final map = Map<String, dynamic>.from(decoded);
    if (map['settings'] is Map) {
      _settings = AppSettings.fromJson(Map<String, dynamic>.from(map['settings'] as Map));
    }
    if (map['profile'] is Map) {
      _profile = UserProfile.fromJson(Map<String, dynamic>.from(map['profile'] as Map));
    }
    if (map['programs'] is List) {
      _programs = (map['programs'] as List)
          .map((e) => WorkoutProgram.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    if (map['workoutLogs'] is List) {
      _logs.clear();
      for (final item in map['workoutLogs'] as List) {
        final l = WorkoutLog.fromJson(Map<String, dynamic>.from(item as Map));
        _logs[l.id] = l;
      }
    }
    if (map['measurements'] is List) {
      _measurements.clear();
      for (final item in map['measurements'] as List) {
        final m = BodyMeasurement.fromJson(Map<String, dynamic>.from(item as Map));
        _measurements[m.id] = m;
      }
    }
    if (map['dailyHabits'] is List) {
      _habits.clear();
      for (final item in map['dailyHabits'] as List) {
        final h = DailyHabitLog.fromJson(Map<String, dynamic>.from(item as Map));
        _habits[h.dateKey] = h;
      }
    }
  }
}
