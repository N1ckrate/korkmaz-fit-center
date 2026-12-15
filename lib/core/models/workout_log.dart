import '../utils/fitness_calculator.dart';

class LoggedSet {
  const LoggedSet({
    required this.setNumber,
    required this.weightKg,
    required this.reps,
    required this.completed,
    this.isWarmup = false,
    this.isPR = false,
  });

  final int setNumber;
  final double weightKg;
  final int reps;
  final bool completed;
  final bool isWarmup;
  final bool isPR;

  double get estimated1RM =>
      FitnessCalculator.calculateEpley1RM(weightKg, reps);

  double get volumeKg => completed && !isWarmup ? weightKg * reps : 0;

  LoggedSet copyWith({
    int? setNumber,
    double? weightKg,
    int? reps,
    bool? completed,
    bool? isWarmup,
    bool? isPR,
  }) {
    return LoggedSet(
      setNumber: setNumber ?? this.setNumber,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      completed: completed ?? this.completed,
      isWarmup: isWarmup ?? this.isWarmup,
      isPR: isPR ?? this.isPR,
    );
  }

  Map<String, dynamic> toJson() => {
        'setNumber': setNumber,
        'weightKg': weightKg,
        'reps': reps,
        'completed': completed,
        'isWarmup': isWarmup,
        'isPR': isPR,
      };

  factory LoggedSet.fromJson(Map<String, dynamic> json) => LoggedSet(
        setNumber: (json['setNumber'] as num?)?.toInt() ?? 1,
        weightKg: (json['weightKg'] as num?)?.toDouble() ?? 0.0,
        reps: (json['reps'] as num?)?.toInt() ?? 0,
        completed: json['completed'] as bool? ?? false,
        isWarmup: json['isWarmup'] as bool? ?? false,
        isPR: json['isPR'] as bool? ?? false,
      );
}

class LoggedExercise {
  const LoggedExercise({
    required this.exerciseId,
    required this.sets,
    this.targetRepRange = '8-12',
    this.restSeconds = 90,
  });

  final String exerciseId;
  final List<LoggedSet> sets;
  final String targetRepRange;
  final int restSeconds;

  double get totalVolumeKg =>
      sets.fold<double>(0.0, (sum, s) => sum + s.volumeKg);

  double get bestEstimated1RM {
    double best = 0;
    for (final s in sets) {
      if (s.completed && !s.isWarmup && s.estimated1RM > best) {
        best = s.estimated1RM;
      }
    }
    return best;
  }

  int get completedSetsCount => sets.where((s) => s.completed).length;

  LoggedExercise copyWith({
    String? exerciseId,
    List<LoggedSet>? sets,
    String? targetRepRange,
    int? restSeconds,
  }) {
    return LoggedExercise(
      exerciseId: exerciseId ?? this.exerciseId,
      sets: sets ?? this.sets,
      targetRepRange: targetRepRange ?? this.targetRepRange,
      restSeconds: restSeconds ?? this.restSeconds,
    );
  }

  Map<String, dynamic> toJson() => {
        'exerciseId': exerciseId,
        'sets': sets.map((s) => s.toJson()).toList(),
        'targetRepRange': targetRepRange,
        'restSeconds': restSeconds,
      };

  factory LoggedExercise.fromJson(Map<String, dynamic> json) => LoggedExercise(
        exerciseId: json['exerciseId'] as String,
        sets: (json['sets'] as List<dynamic>? ?? const [])
            .map((s) => LoggedSet.fromJson(Map<String, dynamic>.from(s as Map)))
            .toList(),
        targetRepRange: json['targetRepRange'] as String? ?? '8-12',
        restSeconds: (json['restSeconds'] as num?)?.toInt() ?? 90,
      );
}

class WorkoutLog {
  const WorkoutLog({
    required this.id,
    required this.date,
    required this.programId,
    required this.dayId,
    required this.dayName,
    required this.durationSeconds,
    required this.exercises,
    this.notes = '',
  });

  final String id;
  final DateTime date;
  final String programId;
  final String dayId;
  final String dayName;
  final int durationSeconds;
  final List<LoggedExercise> exercises;
  final String notes;

  double get totalVolumeKg =>
      exercises.fold<double>(0.0, (sum, e) => sum + e.totalVolumeKg);

  int get totalCompletedSets =>
      exercises.fold<int>(0, (sum, e) => sum + e.completedSetsCount);

  int get prCount => exercises.fold<int>(
        0,
        (sum, e) => sum + e.sets.where((s) => s.completed && s.isPR).length,
      );

  String get dateKey =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'programId': programId,
        'dayId': dayId,
        'dayName': dayName,
        'durationSeconds': durationSeconds,
        'exercises': exercises.map((e) => e.toJson()).toList(),
        'notes': notes,
      };

  factory WorkoutLog.fromJson(Map<String, dynamic> json) => WorkoutLog(
        id: json['id'] as String,
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        programId: json['programId'] as String? ?? '',
        dayId: json['dayId'] as String? ?? '',
        dayName: json['dayName'] as String? ?? 'Antrenman',
        durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
        exercises: (json['exercises'] as List<dynamic>? ?? const [])
            .map((e) =>
                LoggedExercise.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        notes: json['notes'] as String? ?? '',
      );
}
