import 'package:flutter_test/flutter_test.dart';
import 'package:korkmaz_fit_center/core/data/exercise_database.dart';
import 'package:korkmaz_fit_center/core/data/starter_programs.dart';
import 'package:korkmaz_fit_center/core/models/equipment_type.dart';
import 'package:korkmaz_fit_center/core/models/muscle_group.dart';
import 'package:korkmaz_fit_center/core/models/user_profile.dart';
import 'package:korkmaz_fit_center/core/models/workout_log.dart';
import 'package:korkmaz_fit_center/core/storage/hive_storage_service.dart';
import 'package:korkmaz_fit_center/core/utils/fitness_calculator.dart';

void main() {
  group('ExerciseDatabase Integrity', () {
    test('contains 80+ unique exercises across all equipment categories', () {
      expect(ExerciseDatabase.all.length, greaterThanOrEqualTo(80));
      expect(ExerciseDatabase.byId.length, ExerciseDatabase.all.length);

      for (final eq in EquipmentType.values) {
        final matching = ExerciseDatabase.filter(equipment: eq);
        expect(matching, isNotEmpty, reason: 'Missing exercises for $eq');
      }
    });

    test('every exercise resolves 3-5 valid alternative exercises', () {
      for (final ex in ExerciseDatabase.all) {
        for (final altId in ex.alternativeIds) {
          expect(
            ExerciseDatabase.getById(altId),
            isNotNull,
            reason: 'Broken alternativeId "$altId" on "${ex.id}"',
          );
        }
        final alts = ExerciseDatabase.getAlternatives(ex);
        expect(
          alts.length,
          inInclusiveRange(3, 5),
          reason: 'Expected 3-5 alternatives for ${ex.id}, got ${alts.length}',
        );
        expect(alts.any((a) => a.id == ex.id), isFalse);
      }
    });

    test('all starter programs reference valid exercise IDs', () {
      expect(StarterPrograms.all.length, greaterThanOrEqualTo(4));
      for (final p in StarterPrograms.all) {
        for (final d in p.days) {
          for (final pe in d.exercises) {
            expect(
              ExerciseDatabase.getById(pe.exerciseId),
              isNotNull,
              reason: 'Invalid starter exerciseId ${pe.exerciseId}',
            );
          }
        }
      }
    });
  });

  group('FitnessCalculator', () {
    test('calculates Epley 1RM accurately', () {
      expect(FitnessCalculator.calculateEpley1RM(100, 1), closeTo(100.0, 0.01));
      expect(
        FitnessCalculator.calculateEpley1RM(100, 10),
        closeTo(133.33, 0.05),
      );
      expect(FitnessCalculator.calculateEpley1RM(0, 10), 0);
    });

    test('calculates BMI, Mifflin-St Jeor BMR, TDEE, and Macros', () {
      const profile = UserProfile(
        heightCm: 180,
        weightKg: 80,
        age: 25,
        sex: BiologicalSex.male,
        trainingDaysPerWeek: 4,
        goal: FitnessGoal.muscleGain,
      );
      final metrics = FitnessCalculator.calculateNutrition(profile);
      expect(metrics.bmi, closeTo(24.69, 0.05));
      // 10*80 + 6.25*180 - 5*25 + 5 = 800 + 1125 - 125 + 5 = 1805
      expect(metrics.bmr, closeTo(1805.0, 0.1));
      expect(metrics.tdee, greaterThan(metrics.bmr));
      expect(metrics.calorieTarget, greaterThan(metrics.tdee));
      expect(metrics.proteinGrams, greaterThanOrEqualTo(150));
      expect(metrics.carbsGrams, greaterThan(100));
      expect(metrics.fatGrams, greaterThan(45));
    });

    test('calculates Olympic barbell plates per side accurately', () {
      final res80 = FitnessCalculator.calculateBarbellPlates(
        targetWeightKg: 80,
        barWeightKg: 20,
      );
      expect(res80.achievedWeightKg, 80);
      expect(res80.perSideWeightKg, 30);
      expect(res80.platesPerSide, [25.0, 5.0]);

      final res60 = FitnessCalculator.calculateBarbellPlates(
        targetWeightKg: 60,
        barWeightKg: 20,
      );
      expect(res60.platesPerSide, [20.0]);

      final res20 = FitnessCalculator.calculateBarbellPlates(
        targetWeightKg: 20,
        barWeightKg: 20,
      );
      expect(res20.platesPerSide, isEmpty);
    });

    test('computes Muscle Recovery Heatmap across 24-72h windows', () {
      final now = DateTime(2026, 12, 15, 18, 0);
      final logs = [
        WorkoutLog(
          id: 'recent_chest',
          date: now.subtract(const Duration(hours: 6)),
          programId: 'p1',
          dayId: 'd1',
          dayName: 'Push',
          durationSeconds: 3000,
          exercises: const [
            LoggedExercise(
              exerciseId: 'bb_bench_press',
              sets: [
                LoggedSet(setNumber: 1, weightKg: 80, reps: 8, completed: true),
                LoggedSet(setNumber: 2, weightKg: 80, reps: 8, completed: true),
                LoggedSet(setNumber: 3, weightKg: 80, reps: 8, completed: true),
                LoggedSet(setNumber: 4, weightKg: 80, reps: 8, completed: true),
              ],
            ),
          ],
        ),
        WorkoutLog(
          id: 'mid_legs',
          date: now.subtract(const Duration(hours: 40)),
          programId: 'p1',
          dayId: 'd2',
          dayName: 'Legs',
          durationSeconds: 3000,
          exercises: const [
            LoggedExercise(
              exerciseId: 'leg_extension',
              sets: [
                LoggedSet(setNumber: 1, weightKg: 60, reps: 12, completed: true),
                LoggedSet(setNumber: 2, weightKg: 60, reps: 12, completed: true),
                LoggedSet(setNumber: 3, weightKg: 60, reps: 12, completed: true),
                LoggedSet(setNumber: 4, weightKg: 60, reps: 12, completed: true),
              ],
            ),
          ],
        ),
      ];

      final map = FitnessCalculator.calculateRecoveryHeatmap(
        logs: logs,
        exerciseById: ExerciseDatabase.byId,
        now: now,
      );

      expect(map[MuscleGroup.chest]!.state, MuscleRecoveryState.fatigued);
      expect(map[MuscleGroup.quads]!.state, MuscleRecoveryState.recovering);
      expect(map[MuscleGroup.lats]!.state, MuscleRecoveryState.ready);
    });
  });

  group('Offline Backup Round-Trip', () {
    test('exports and re-imports full JSON snapshot cleanly', () async {
      final source = MemoryStorageService();
      await source.init();
      await source.saveProfile(
        const UserProfile(name: 'Burak', weightKg: 84, heightCm: 182),
      );
      final jsonBackup = source.exportBackupJson();

      final target = MemoryStorageService();
      await target.init();
      await target.importBackupJson(jsonBackup);

      expect(target.getProfile().name, 'Burak');
      expect(target.getProfile().weightKg, 84);
      expect(target.getProfile().heightCm, 182);
    });
  });
}
