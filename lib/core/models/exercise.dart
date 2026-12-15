import 'equipment_type.dart';
import 'muscle_group.dart';

enum ExerciseDifficulty {
  beginner,
  intermediate,
  advanced;

  String label(bool isTr) {
    switch (this) {
      case ExerciseDifficulty.beginner:
        return isTr ? 'Başlangıç' : 'Beginner';
      case ExerciseDifficulty.intermediate:
        return isTr ? 'Orta Seviye' : 'Intermediate';
      case ExerciseDifficulty.advanced:
        return isTr ? 'İleri Seviye' : 'Advanced';
    }
  }
}

class Exercise {
  const Exercise({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    required this.equipment,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.difficulty,
    required this.isCompound,
    required this.formCuesTr,
    required this.formCuesEn,
    required this.breathingTr,
    required this.breathingEn,
    required this.commonMistakesTr,
    required this.commonMistakesEn,
    this.alternativeIds = const [],
  });

  final String id;
  final String nameTr;
  final String nameEn;
  final EquipmentType equipment;
  final List<MuscleGroup> primaryMuscles;
  final List<MuscleGroup> secondaryMuscles;
  final ExerciseDifficulty difficulty;
  final bool isCompound;
  final List<String> formCuesTr;
  final List<String> formCuesEn;
  final String breathingTr;
  final String breathingEn;
  final List<String> commonMistakesTr;
  final List<String> commonMistakesEn;
  final List<String> alternativeIds;

  String name(bool isTr) => isTr ? nameTr : nameEn;
  List<String> formCues(bool isTr) => isTr ? formCuesTr : formCuesEn;
  String breathing(bool isTr) => isTr ? breathingTr : breathingEn;
  List<String> commonMistakes(bool isTr) =>
      isTr ? commonMistakesTr : commonMistakesEn;

  bool targetsMuscle(MuscleGroup muscle) =>
      primaryMuscles.contains(muscle) || secondaryMuscles.contains(muscle);
}
