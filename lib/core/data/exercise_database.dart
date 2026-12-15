import '../models/equipment_type.dart';
import '../models/exercise.dart';
import '../models/muscle_group.dart';
import 'exercise_data_lower.dart';
import 'exercise_data_upper.dart';

class ExerciseDatabase {
  ExerciseDatabase._();

  static final List<Exercise> all = List<Exercise>.unmodifiable([
    ...kUpperBodyExercises,
    ...kLowerAndCoreExercises,
  ]);

  static final Map<String, Exercise> byId = Map<String, Exercise>.unmodifiable({
    for (final e in all) e.id: e,
  });

  static Exercise? getById(String id) => byId[id];

  /// Returns 3-5 smart substitute exercises targeting the same primary muscle(s).
  static List<Exercise> getAlternatives(Exercise exercise, {int maxCount = 5}) {
    final result = <Exercise>[];
    final seen = <String>{exercise.id};

    // 1. Add explicit curated alternatives first
    for (final altId in exercise.alternativeIds) {
      final found = byId[altId];
      if (found != null && seen.add(found.id)) {
        result.add(found);
      }
    }

    // 2. Fill remaining slots by overlapping primary muscle score
    if (result.length < maxCount) {
      final candidates = all.where((e) => !seen.contains(e.id)).toList();
      candidates.sort((a, b) {
        final scoreA = _similarityScore(exercise, a);
        final scoreB = _similarityScore(exercise, b);
        return scoreB.compareTo(scoreA);
      });
      for (final c in candidates) {
        if (result.length >= maxCount) break;
        if (_similarityScore(exercise, c) > 0) {
          result.add(c);
          seen.add(c.id);
        }
      }
    }

    return result.take(maxCount).toList();
  }

  static int _similarityScore(Exercise source, Exercise candidate) {
    int score = 0;
    for (final m in source.primaryMuscles) {
      if (candidate.primaryMuscles.contains(m)) score += 10;
      if (candidate.secondaryMuscles.contains(m)) score += 3;
    }
    if (source.isCompound == candidate.isCompound) score += 2;
    // Prefer different equipment as an occupied-machine alternative
    if (source.equipment != candidate.equipment) score += 2;
    return score;
  }

  /// Filters exercises by optional muscle group, equipment type, and search query.
  static List<Exercise> filter({
    MuscleGroup? muscle,
    EquipmentType? equipment,
    String query = '',
    bool primaryOnly = false,
  }) {
    final q = query.trim().toLowerCase();
    return all.where((e) {
      if (muscle != null) {
        final matches = primaryOnly
            ? e.primaryMuscles.contains(muscle)
            : e.targetsMuscle(muscle);
        if (!matches) return false;
      }
      if (equipment != null && e.equipment != equipment) return false;
      if (q.isNotEmpty) {
        final hit = e.nameTr.toLowerCase().contains(q) ||
            e.nameEn.toLowerCase().contains(q) ||
            e.equipment.label(true).toLowerCase().contains(q) ||
            e.equipment.label(false).toLowerCase().contains(q) ||
            e.primaryMuscles.any(
              (m) =>
                  m.label(true).toLowerCase().contains(q) ||
                  m.label(false).toLowerCase().contains(q),
            );
        if (!hit) return false;
      }
      return true;
    }).toList();
  }
}
