class ProgramExercise {
  const ProgramExercise({
    required this.exerciseId,
    required this.sets,
    required this.minReps,
    required this.maxReps,
    required this.restSeconds,
    this.notes = '',
  });

  final String exerciseId;
  final int sets;
  final int minReps;
  final int maxReps;
  final int restSeconds;
  final String notes;

  String get repRangeLabel =>
      minReps == maxReps ? '$minReps' : '$minReps-$maxReps';

  ProgramExercise copyWith({
    String? exerciseId,
    int? sets,
    int? minReps,
    int? maxReps,
    int? restSeconds,
    String? notes,
  }) {
    return ProgramExercise(
      exerciseId: exerciseId ?? this.exerciseId,
      sets: sets ?? this.sets,
      minReps: minReps ?? this.minReps,
      maxReps: maxReps ?? this.maxReps,
      restSeconds: restSeconds ?? this.restSeconds,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'sets': sets,
        'minReps': minReps,
        'maxReps': maxReps,
        'restSeconds': restSeconds,
        'notes': notes,
      };

  factory ProgramExercise.fromJson(Map<String, dynamic> json) =>
      ProgramExercise(
        exerciseId: json['exerciseId'] as String,
        sets: (json['sets'] as num?)?.toInt() ?? 3,
        minReps: (json['minReps'] as num?)?.toInt() ?? 8,
        maxReps: (json['maxReps'] as num?)?.toInt() ?? 12,
        restSeconds: (json['restSeconds'] as num?)?.toInt() ?? 90,
        notes: (json['notes'] as String?) ?? '',
      );
}

class WorkoutDay {
  const WorkoutDay({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    required this.weekday,
    required this.exercises,
  });

  final String id;
  final String nameTr;
  final String nameEn;

  /// 1 = Monday .. 7 = Sunday
  final int weekday;
  final List<ProgramExercise> exercises;

  String name(bool isTr) => isTr ? nameTr : (nameEn.isNotEmpty ? nameEn : nameTr);

  WorkoutDay copyWith({
    String? id,
    String? nameTr,
    String? nameEn,
    int? weekday,
    List<ProgramExercise>? exercises,
  }) {
    return WorkoutDay(
      id: id ?? this.id,
      nameTr: nameTr ?? this.nameTr,
      nameEn: nameEn ?? this.nameEn,
      weekday: weekday ?? this.weekday,
      exercises: exercises ?? this.exercises,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameTr': nameTr,
        'nameEn': nameEn,
        'weekday': weekday,
        'exercises': exercises.map((e) => e.toJson()).toList(),
      };

  factory WorkoutDay.fromJson(Map<String, dynamic> json) => WorkoutDay(
        id: json['id'] as String,
        nameTr: json['nameTr'] as String? ?? 'Antrenman',
        nameEn: json['nameEn'] as String? ?? json['nameTr'] as String? ?? 'Workout',
        weekday: (json['weekday'] as num?)?.toInt() ?? 1,
        exercises: (json['exercises'] as List<dynamic>? ?? const [])
            .map((e) => ProgramExercise.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class WorkoutProgram {
  const WorkoutProgram({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    required this.descriptionTr,
    required this.descriptionEn,
    required this.days,
    this.isTemplate = false,
    this.isActive = false,
  });

  final String id;
  final String nameTr;
  final String nameEn;
  final String descriptionTr;
  final String descriptionEn;
  final List<WorkoutDay> days;
  final bool isTemplate;
  final bool isActive;

  String name(bool isTr) => isTr ? nameTr : (nameEn.isNotEmpty ? nameEn : nameTr);
  String description(bool isTr) =>
      isTr ? descriptionTr : (descriptionEn.isNotEmpty ? descriptionEn : descriptionTr);

  WorkoutProgram copyWith({
    String? id,
    String? nameTr,
    String? nameEn,
    String? descriptionTr,
    String? descriptionEn,
    List<WorkoutDay>? days,
    bool? isTemplate,
    bool? isActive,
  }) {
    return WorkoutProgram(
      id: id ?? this.id,
      nameTr: nameTr ?? this.nameTr,
      nameEn: nameEn ?? this.nameEn,
      descriptionTr: descriptionTr ?? this.descriptionTr,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      days: days ?? this.days,
      isTemplate: isTemplate ?? this.isTemplate,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nameTr': nameTr,
        'nameEn': nameEn,
        'descriptionTr': descriptionTr,
        'descriptionEn': descriptionEn,
        'days': days.map((d) => d.toJson()).toList(),
        'isTemplate': isTemplate,
        'isActive': isActive,
      };

  factory WorkoutProgram.fromJson(Map<String, dynamic> json) => WorkoutProgram(
        id: json['id'] as String,
        nameTr: json['nameTr'] as String? ?? 'Program',
        nameEn: json['nameEn'] as String? ?? json['nameTr'] as String? ?? 'Program',
        descriptionTr: json['descriptionTr'] as String? ?? '',
        descriptionEn: json['descriptionEn'] as String? ?? '',
        days: (json['days'] as List<dynamic>? ?? const [])
            .map((d) => WorkoutDay.fromJson(Map<String, dynamic>.from(d as Map)))
            .toList(),
        isTemplate: json['isTemplate'] as bool? ?? false,
        isActive: json['isActive'] as bool? ?? false,
      );
}
