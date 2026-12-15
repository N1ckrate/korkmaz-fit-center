import '../models/exercise.dart';
import '../models/muscle_group.dart';
import '../models/user_profile.dart';
import '../models/workout_log.dart';

enum MuscleRecoveryState {
  fatigued, // Red: trained recently (0 - ~35% recovered, typically <24h)
  recovering, // Amber: partially recovered (~35% - 85%, typically 24-48/60h)
  ready; // Green: ready to train (>= 85% recovered or >72h)

  String label(bool isTr) {
    switch (this) {
      case MuscleRecoveryState.fatigued:
        return isTr ? 'Yorgun' : 'Fatigued';
      case MuscleRecoveryState.recovering:
        return isTr ? 'Toparlanıyor' : 'Recovering';
      case MuscleRecoveryState.ready:
        return isTr ? 'Antrenmana Hazır' : 'Ready to Train';
    }
  }
}

class MuscleRecoveryInfo {
  const MuscleRecoveryInfo({
    required this.muscle,
    required this.state,
    required this.recoveryPercent,
    required this.hoursSinceTrained,
    required this.recentSets,
  });

  final MuscleGroup muscle;
  final MuscleRecoveryState state;
  final double recoveryPercent;
  final double? hoursSinceTrained;
  final int recentSets;
}

class NutritionMetrics {
  const NutritionMetrics({
    required this.bmi,
    required this.bmiCategoryTr,
    required this.bmiCategoryEn,
    required this.bmr,
    required this.tdee,
    required this.calorieTarget,
    required this.proteinGrams,
    required this.carbsGrams,
    required this.fatGrams,
    required this.recommendedWaterMl,
  });

  final double bmi;
  final String bmiCategoryTr;
  final String bmiCategoryEn;
  final double bmr;
  final double tdee;
  final double calorieTarget;
  final int proteinGrams;
  final int carbsGrams;
  final int fatGrams;
  final int recommendedWaterMl;

  String bmiCategory(bool isTr) => isTr ? bmiCategoryTr : bmiCategoryEn;
}

class SmartRecommendation {
  const SmartRecommendation({
    required this.suggestedSplitTr,
    required this.suggestedSplitEn,
    required this.weeklySetsRangeTr,
    required this.weeklySetsRangeEn,
    required this.repRangeFocusTr,
    required this.repRangeFocusEn,
    required this.trainingTipsTr,
    required this.trainingTipsEn,
    required this.nutritionTipsTr,
    required this.nutritionTipsEn,
  });

  final String suggestedSplitTr;
  final String suggestedSplitEn;
  final String weeklySetsRangeTr;
  final String weeklySetsRangeEn;
  final String repRangeFocusTr;
  final String repRangeFocusEn;
  final List<String> trainingTipsTr;
  final List<String> trainingTipsEn;
  final List<String> nutritionTipsTr;
  final List<String> nutritionTipsEn;

  String suggestedSplit(bool isTr) => isTr ? suggestedSplitTr : suggestedSplitEn;
  String weeklySetsRange(bool isTr) =>
      isTr ? weeklySetsRangeTr : weeklySetsRangeEn;
  String repRangeFocus(bool isTr) => isTr ? repRangeFocusTr : repRangeFocusEn;
  List<String> trainingTips(bool isTr) => isTr ? trainingTipsTr : trainingTipsEn;
  List<String> nutritionTips(bool isTr) =>
      isTr ? nutritionTipsTr : nutritionTipsEn;
}

class PlateLoadResult {
  const PlateLoadResult({
    required this.targetWeightKg,
    required this.barWeightKg,
    required this.achievedWeightKg,
    required this.platesPerSide,
    required this.remainderKg,
  });

  final double targetWeightKg;
  final double barWeightKg;
  final double achievedWeightKg;
  final List<double> platesPerSide;
  final double remainderKg;

  double get perSideWeightKg =>
      platesPerSide.fold<double>(0.0, (sum, p) => sum + p);
}

class FitnessCalculator {
  FitnessCalculator._();

  /// Epley formula for estimated 1-Rep Max: weight * (1 + reps / 30).
  static double calculateEpley1RM(double weightKg, int reps) {
    if (weightKg <= 0 || reps <= 0) return 0;
    if (reps == 1) return weightKg;
    return weightKg * (1.0 + (reps / 30.0));
  }

  /// Calculates BMI, Mifflin-St Jeor BMR, TDEE, Daily Calorie Target & Macros.
  static NutritionMetrics calculateNutrition(UserProfile profile) {
    final heightM = (profile.heightCm / 100.0).clamp(0.5, 2.5);
    final weight = profile.weightKg.clamp(25.0, 300.0);
    final age = profile.age.clamp(12, 100);

    final bmi = weight / (heightM * heightM);

    String bmiTr;
    String bmiEn;
    if (bmi < 18.5) {
      bmiTr = 'Zayıf';
      bmiEn = 'Underweight';
    } else if (bmi < 25.0) {
      bmiTr = 'Normal / Atletik';
      bmiEn = 'Normal / Athletic';
    } else if (bmi < 30.0) {
      bmiTr = 'Fazla Kilolu / Kaslı';
      bmiEn = 'Overweight / Muscular';
    } else {
      bmiTr = 'Obezite Aralığı';
      bmiEn = 'Obese Range';
    }

    // Mifflin-St Jeor BMR Equation
    final double bmr = profile.sex == BiologicalSex.male
        ? (10.0 * weight) + (6.25 * profile.heightCm) - (5.0 * age) + 5.0
        : (10.0 * weight) + (6.25 * profile.heightCm) - (5.0 * age) - 161.0;

    // Activity multiplier based on weekly training days
    final double activityFactor;
    if (profile.trainingDaysPerWeek <= 1) {
      activityFactor = 1.25;
    } else if (profile.trainingDaysPerWeek <= 3) {
      activityFactor = 1.42;
    } else if (profile.trainingDaysPerWeek <= 5) {
      activityFactor = 1.55;
    } else {
      activityFactor = 1.72;
    }

    final tdee = bmr * activityFactor;

    // Goal-based calorie adjustment
    double calorieTarget;
    switch (profile.goal) {
      case FitnessGoal.muscleGain:
        calorieTarget = tdee + 300;
        break;
      case FitnessGoal.fatLoss:
        calorieTarget = (tdee - 450).clamp(bmr * 0.95, tdee);
        break;
      case FitnessGoal.recomposition:
        calorieTarget = tdee - 100;
        break;
      case FitnessGoal.strength:
        calorieTarget = tdee + 150;
        break;
    }

    // Lean mass aware protein calculation when bodyFat% is provided
    final double effectiveMass = profile.bodyFatPercent != null
        ? weight * (1.0 - (profile.bodyFatPercent!.clamp(4.0, 60.0) / 100.0))
        : weight;

    double proteinMultiplier;
    double fatPercent;
    switch (profile.goal) {
      case FitnessGoal.muscleGain:
        proteinMultiplier = profile.bodyFatPercent != null ? 2.4 : 2.0;
        fatPercent = 0.25;
        break;
      case FitnessGoal.fatLoss:
        proteinMultiplier = profile.bodyFatPercent != null ? 2.7 : 2.2;
        fatPercent = 0.26;
        break;
      case FitnessGoal.recomposition:
        proteinMultiplier = profile.bodyFatPercent != null ? 2.6 : 2.1;
        fatPercent = 0.27;
        break;
      case FitnessGoal.strength:
        proteinMultiplier = profile.bodyFatPercent != null ? 2.3 : 1.9;
        fatPercent = 0.28;
        break;
    }

    final proteinGrams = (effectiveMass * proteinMultiplier).round().clamp(80, 320);
    final fatGrams = ((calorieTarget * fatPercent) / 9.0).round().clamp(40, 140);
    final remainingCals =
        (calorieTarget - (proteinGrams * 4) - (fatGrams * 9)).clamp(200.0, 3500.0);
    final carbsGrams = (remainingCals / 4.0).round();

    final recommendedWaterMl =
        (((weight * 35) + (profile.trainingDaysPerWeek >= 4 ? 500 : 300)) / 250)
                .round() *
            250;

    return NutritionMetrics(
      bmi: bmi,
      bmiCategoryTr: bmiTr,
      bmiCategoryEn: bmiEn,
      bmr: bmr,
      tdee: tdee,
      calorieTarget: calorieTarget,
      proteinGrams: proteinGrams,
      carbsGrams: carbsGrams,
      fatGrams: fatGrams,
      recommendedWaterMl: recommendedWaterMl.clamp(2250, 5000),
    );
  }

  /// Dynamic training & nutrition recommendation engine tailored to profile & metrics.
  static SmartRecommendation generateRecommendations(
    UserProfile profile,
    NutritionMetrics metrics,
  ) {
    final days = profile.trainingDaysPerWeek;
    String splitTr;
    String splitEn;
    if (days <= 3) {
      splitTr = '3 Günlük Full Body (Tüm Vücut)';
      splitEn = '3-Day Full Body Split';
    } else if (days == 4) {
      splitTr = '4 Günlük Upper / Lower (Üst / Alt Vücut)';
      splitEn = '4-Day Upper / Lower Split';
    } else if (days == 5) {
      splitTr = '5 Günlük PPL + Upper/Lower Hibrit';
      splitEn = '5-Day PPL + Upper/Lower Hybrid';
    } else {
      splitTr = '6 Günlük Push / Pull / Legs (İtiş / Çekiş / Bacak)';
      splitEn = '6-Day Push / Pull / Legs Split';
    }

    String setsTr;
    String setsEn;
    switch (profile.experience) {
      case ExperienceLevel.beginner:
        setsTr = 'Kas grubu başına haftalık 10–12 efektif set';
        setsEn = '10–12 working sets per muscle group / week';
        break;
      case ExperienceLevel.intermediate:
        setsTr = 'Kas grubu başına haftalık 14–18 efektif set';
        setsEn = '14–18 working sets per muscle group / week';
        break;
      case ExperienceLevel.advanced:
        setsTr = 'Kas grubu başına haftalık 16–22 efektif set';
        setsEn = '16–22 working sets per muscle group / week';
        break;
    }

    String repTr;
    String repEn;
    switch (profile.goal) {
      case FitnessGoal.strength:
        repTr = 'Ana bileşik hareketlerde 3–6 tekrar (2–3 dk dinlenme)';
        repEn = '3–6 reps on main compounds (2–3 min rest)';
        break;
      case FitnessGoal.muscleGain:
        repTr = 'Bileşiklerde 6–10, izolasyonlarda 10–15 tekrar (RIR 1–2)';
        repEn = '6–10 reps compounds, 10–15 reps isolations (1–2 RIR)';
        break;
      case FitnessGoal.fatLoss:
        repTr = 'Ağırlıkları koruyarak 6–12 tekrar, yüksek yoğunluklu setler';
        repEn = 'Maintain load in 6–12 rep range to preserve lean tissue';
        break;
      case FitnessGoal.recomposition:
        repTr = '8–12 tekrar aralığında kademeli ağırlık artışı (Progressive Overload)';
        repEn = 'Progressive overload across the 8–12 hypertrophy rep range';
        break;
    }

    final trainingTipsTr = <String>[
      'Önerilen program: $splitTr. Her kas grubunu haftada en az 2 kez uyarmanız hipertrofiyi hızlandırır.',
      'Hacim hedefi: $setsTr. Büyük kaslarda (bacak, sırt, göğüs) daha fazla set kullanın.',
      'Her hafta aynı hareketlerde +1 tekrar veya +1.25–2.5 kg ağırlık artırarak Progressive Overload sağlayın.',
      if (profile.experience == ExperienceLevel.beginner)
        'İlk 6 ayda makine ve temel serbest ağırlık formlarını kusursuzlaştırmaya odaklanın.'
      else
        'Her 6–8 haftada bir hacmi %40 düşürerek 1 haftalık Deload (aktif dinlenme) uygulayın.',
    ];

    final trainingTipsEn = <String>[
      'Suggested split: $splitEn. Training each muscle 2x/week maximizes hypertrophy stimulus.',
      'Weekly volume: $setsEn. Allocate higher volume to large groups (quads, back, chest).',
      'Aim for progressive overload weekly by adding +1 rep or +1.25–2.5 kg with strict form.',
      if (profile.experience == ExperienceLevel.beginner)
        'Focus on mastering full range-of-motion mechanics on compounds and machines.'
      else
        'Schedule a 1-week deload (40% lower volume) every 6–8 weeks to dissipate fatigue.',
    ];

    final cal = metrics.calorieTarget.round();
    final nutritionTipsTr = <String>[
      'Günlük kalori hedefiniz $cal kcal (TDEE: ${metrics.tdee.round()} kcal).',
      'Günde ${metrics.proteinGrams}g proteini 3–4 öğüne (öğün başı ~${(metrics.proteinGrams / 4).round()}g) bölün.',
      'Antrenmandan 60–90 dk önce ${((metrics.carbsGrams) * 0.30).round()}g kompleks karbonhidrat performansınızı artırır.',
      'Günlük en az ${(metrics.recommendedWaterMl / 1000).toStringAsFixed(1)} L su ve 5g kreatin monohidrat toparlanmayı destekler.',
    ];

    final nutritionTipsEn = <String>[
      'Daily calorie target: $cal kcal (estimated TDEE: ${metrics.tdee.round()} kcal).',
      'Distribute ${metrics.proteinGrams}g protein across 3–4 meals (~${(metrics.proteinGrams / 4).round()}g/meal).',
      'Consume ~${((metrics.carbsGrams) * 0.30).round()}g carbs 60–90 mins pre-workout to fuel heavy sets.',
      'Aim for ${(metrics.recommendedWaterMl / 1000).toStringAsFixed(1)} L water daily and 5g creatine monohydrate.',
    ];

    return SmartRecommendation(
      suggestedSplitTr: splitTr,
      suggestedSplitEn: splitEn,
      weeklySetsRangeTr: setsTr,
      weeklySetsRangeEn: setsEn,
      repRangeFocusTr: repTr,
      repRangeFocusEn: repEn,
      trainingTipsTr: trainingTipsTr,
      trainingTipsEn: trainingTipsEn,
      nutritionTipsTr: nutritionTipsTr,
      nutritionTipsEn: nutritionTipsEn,
    );
  }

  /// Calculates Muscle Recovery Heatmap across all 18 muscles from logs in the last 72h.
  static Map<MuscleGroup, MuscleRecoveryInfo> calculateRecoveryHeatmap({
    required List<WorkoutLog> logs,
    required Map<String, Exercise> exerciseById,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final Map<MuscleGroup, double> fatigueLoad = {
      for (final m in MuscleGroup.values) m: 0.0,
    };
    final Map<MuscleGroup, double?> mostRecentHours = {
      for (final m in MuscleGroup.values) m: null,
    };
    final Map<MuscleGroup, int> recentSetCount = {
      for (final m in MuscleGroup.values) m: 0,
    };

    for (final log in logs) {
      final hoursAgo = current.difference(log.date).inMinutes / 60.0;
      if (hoursAgo < 0 || hoursAgo > 96) continue;

      for (final loggedEx in log.exercises) {
        final exercise = exerciseById[loggedEx.exerciseId];
        if (exercise == null) continue;
        final workingSets =
            loggedEx.sets.where((s) => s.completed && !s.isWarmup).length;
        if (workingSets == 0) continue;

        void applyStimulus(MuscleGroup m, double weightFactor) {
          final fullHours = m.fullRecoveryHours.toDouble();
          if (hoursAgo >= fullHours) return;
          final timeDecay = 1.0 - (hoursAgo / fullHours);
          // 4+ primary sets recently creates high fatigue (~1.0); decays linearly over recovery window
          final stimulus = (workingSets / 4.0).clamp(0.25, 1.35) * weightFactor;
          fatigueLoad[m] = (fatigueLoad[m]! + stimulus * timeDecay).clamp(0.0, 1.5);
          recentSetCount[m] = recentSetCount[m]! + workingSets;
          if (mostRecentHours[m] == null || hoursAgo < mostRecentHours[m]!) {
            mostRecentHours[m] = hoursAgo;
          }
        }

        for (final m in exercise.primaryMuscles) {
          applyStimulus(m, 1.0);
        }
        for (final m in exercise.secondaryMuscles) {
          applyStimulus(m, 0.45);
        }
      }
    }

    final result = <MuscleGroup, MuscleRecoveryInfo>{};
    for (final m in MuscleGroup.values) {
      final fatigue = fatigueLoad[m]!.clamp(0.0, 1.0);
      final recoveryPct = ((1.0 - fatigue) * 100.0).clamp(0.0, 100.0);
      final MuscleRecoveryState state;
      if (recoveryPct < 45.0) {
        state = MuscleRecoveryState.fatigued;
      } else if (recoveryPct < 82.0) {
        state = MuscleRecoveryState.recovering;
      } else {
        state = MuscleRecoveryState.ready;
      }
      result[m] = MuscleRecoveryInfo(
        muscle: m,
        state: state,
        recoveryPercent: recoveryPct,
        hoursSinceTrained: mostRecentHours[m],
        recentSets: recentSetCount[m]!,
      );
    }
    return result;
  }

  /// Calculates Olympic barbell plates per side for a given total target weight.
  static PlateLoadResult calculateBarbellPlates({
    required double targetWeightKg,
    double barWeightKg = 20.0,
    List<double> availablePlates = const [25, 20, 15, 10, 5, 2.5, 1.25],
  }) {
    if (targetWeightKg <= barWeightKg) {
      return PlateLoadResult(
        targetWeightKg: targetWeightKg,
        barWeightKg: barWeightKg,
        achievedWeightKg: barWeightKg,
        platesPerSide: const [],
        remainderKg: 0,
      );
    }

    double remainingPerSide = (targetWeightKg - barWeightKg) / 2.0;
    final sorted = List<double>.from(availablePlates)
      ..sort((a, b) => b.compareTo(a));
    final chosen = <double>[];

    for (final plate in sorted) {
      while (remainingPerSide + 0.001 >= plate) {
        chosen.add(plate);
        remainingPerSide -= plate;
      }
    }

    final loadedPerSide = chosen.fold<double>(0.0, (a, b) => a + b);
    final achieved = barWeightKg + loadedPerSide * 2.0;
    final remainder = (targetWeightKg - achieved).abs();

    return PlateLoadResult(
      targetWeightKg: targetWeightKg,
      barWeightKg: barWeightKg,
      achievedWeightKg: achieved,
      platesPerSide: chosen,
      remainderKg: remainder < 0.01 ? 0 : remainder,
    );
  }

  /// Calculates consecutive workout week/day streak from workout logs.
  /// Returns current active streak (consecutive workout days allowing 1 rest day gap).
  static int calculateStreakDays(List<WorkoutLog> logs, {DateTime? now}) {
    if (logs.isEmpty) return 0;
    final uniqueDays = logs
        .map((l) => DateTime(l.date.year, l.date.month, l.date.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final today = now ?? DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    // If last workout was more than 2 days ago, active streak has reset
    if (todayDate.difference(uniqueDays.first).inDays > 2) return 0;

    int streak = 1;
    for (int i = 0; i < uniqueDays.length - 1; i++) {
      final diff = uniqueDays[i].difference(uniqueDays[i + 1]).inDays;
      // Allow up to 2 days gap (1 rest day between sessions) to keep athletic streak fair
      if (diff <= 2) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }
}
