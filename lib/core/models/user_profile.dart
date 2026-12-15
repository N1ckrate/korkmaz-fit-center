enum BiologicalSex {
  male,
  female;

  String label(bool isTr) => this == male
      ? (isTr ? 'Erkek' : 'Male')
      : (isTr ? 'Kadın' : 'Female');
}

enum ExperienceLevel {
  beginner,
  intermediate,
  advanced;

  String label(bool isTr) {
    switch (this) {
      case ExperienceLevel.beginner:
        return isTr ? 'Başlangıç (0-1 Yıl)' : 'Beginner (0-1 Yr)';
      case ExperienceLevel.intermediate:
        return isTr ? 'Orta (1-3 Yıl)' : 'Intermediate (1-3 Yrs)';
      case ExperienceLevel.advanced:
        return isTr ? 'İleri (3+ Yıl)' : 'Advanced (3+ Yrs)';
    }
  }
}

enum FitnessGoal {
  muscleGain,
  fatLoss,
  recomposition,
  strength;

  String label(bool isTr) {
    switch (this) {
      case FitnessGoal.muscleGain:
        return isTr ? 'Kas Kazanımı (Bulk)' : 'Muscle Gain (Bulk)';
      case FitnessGoal.fatLoss:
        return isTr ? 'Yağ Yakımı (Definasyon)' : 'Fat Loss (Cut)';
      case FitnessGoal.recomposition:
        return isTr ? 'Vücut Rekompozisyonu' : 'Body Recomposition';
      case FitnessGoal.strength:
        return isTr ? 'Maksimum Güç' : 'Strength & Power';
    }
  }
}

class UserProfile {
  const UserProfile({
    this.name = 'Sporcu',
    this.heightCm = 178,
    this.weightKg = 78,
    this.age = 26,
    this.sex = BiologicalSex.male,
    this.bodyFatPercent,
    this.experience = ExperienceLevel.intermediate,
    this.trainingDaysPerWeek = 4,
    this.goal = FitnessGoal.muscleGain,
  });

  final String name;
  final double heightCm;
  final double weightKg;
  final int age;
  final BiologicalSex sex;
  final double? bodyFatPercent;
  final ExperienceLevel experience;
  final int trainingDaysPerWeek;
  final FitnessGoal goal;

  UserProfile copyWith({
    String? name,
    double? heightCm,
    double? weightKg,
    int? age,
    BiologicalSex? sex,
    double? bodyFatPercent,
    bool clearBodyFat = false,
    ExperienceLevel? experience,
    int? trainingDaysPerWeek,
    FitnessGoal? goal,
  }) {
    return UserProfile(
      name: name ?? this.name,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      bodyFatPercent:
          clearBodyFat ? null : (bodyFatPercent ?? this.bodyFatPercent),
      experience: experience ?? this.experience,
      trainingDaysPerWeek: trainingDaysPerWeek ?? this.trainingDaysPerWeek,
      goal: goal ?? this.goal,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'age': age,
        'sex': sex.name,
        'bodyFatPercent': bodyFatPercent,
        'experience': experience.name,
        'trainingDaysPerWeek': trainingDaysPerWeek,
        'goal': goal.name,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String? ?? 'Sporcu',
        heightCm: (json['heightCm'] as num?)?.toDouble() ?? 178,
        weightKg: (json['weightKg'] as num?)?.toDouble() ?? 78,
        age: (json['age'] as num?)?.toInt() ?? 26,
        sex: BiologicalSex.values.firstWhere(
          (s) => s.name == json['sex'],
          orElse: () => BiologicalSex.male,
        ),
        bodyFatPercent: (json['bodyFatPercent'] as num?)?.toDouble(),
        experience: ExperienceLevel.values.firstWhere(
          (e) => e.name == json['experience'],
          orElse: () => ExperienceLevel.intermediate,
        ),
        trainingDaysPerWeek:
            (json['trainingDaysPerWeek'] as num?)?.toInt() ?? 4,
        goal: FitnessGoal.values.firstWhere(
          (g) => g.name == json['goal'],
          orElse: () => FitnessGoal.muscleGain,
        ),
      );
}
