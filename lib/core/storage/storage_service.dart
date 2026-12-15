import '../models/app_settings.dart';
import '../models/body_measurement.dart';
import '../models/daily_habits.dart';
import '../models/user_profile.dart';
import '../models/workout_log.dart';
import '../models/workout_program.dart';

/// Offline-first persistence contract (implemented by Hive in production and
/// in-memory storage in unit/widget tests).
abstract class StorageService {
  Future<void> init();

  // Settings
  AppSettings getSettings();
  Future<void> saveSettings(AppSettings settings);

  // User Profile
  UserProfile getProfile();
  Future<void> saveProfile(UserProfile profile);

  // Workout Programs
  List<WorkoutProgram> getPrograms();
  Future<void> savePrograms(List<WorkoutProgram> programs);

  // Completed Workout Logs
  List<WorkoutLog> getWorkoutLogs();
  Future<void> saveWorkoutLog(WorkoutLog log);
  Future<void> deleteWorkoutLog(String id);

  // Body Measurements
  List<BodyMeasurement> getMeasurements();
  Future<void> saveMeasurement(BodyMeasurement measurement);
  Future<void> deleteMeasurement(String id);

  // Daily Water & Supplements
  DailyHabitLog getDailyHabit(String dateKey, {int defaultWaterGoalMl = 3000});
  Future<void> saveDailyHabit(DailyHabitLog habit);
  List<SupplementItem> getSupplements();
  Future<void> saveSupplements(List<SupplementItem> items);

  // Full Offline JSON Backup Export & Import
  String exportBackupJson();
  Future<void> importBackupJson(String jsonString);
}
