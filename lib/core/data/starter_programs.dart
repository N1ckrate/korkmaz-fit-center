import '../models/workout_program.dart';

class StarterPrograms {
  StarterPrograms._();

  static final List<WorkoutProgram> all = [
    // 1. 4-Day Upper / Lower (Active by default)
    const WorkoutProgram(
      id: 'tpl_upper_lower_4d',
      nameTr: '4 Günlük Upper / Lower (Üst / Alt)',
      nameEn: '4-Day Upper / Lower Split',
      descriptionTr:
          'Her kas grubunu haftada 2 kez uyaran, hipertrofi ve güç dengesi için altın standart program.',
      descriptionEn:
          'Gold-standard hypertrophy & strength split hitting every muscle group twice weekly.',
      isTemplate: true,
      isActive: true,
      days: [
        WorkoutDay(
          id: 'ul_day_1',
          nameTr: 'Üst Vücut A (Güç & Göğüs/Sırt)',
          nameEn: 'Upper A (Strength Focus)',
          weekday: 1, // Monday
          exercises: [
            ProgramExercise(exerciseId: 'bb_bench_press', sets: 4, minReps: 6, maxReps: 8, restSeconds: 120),
            ProgramExercise(exerciseId: 'bb_bent_row', sets: 4, minReps: 6, maxReps: 8, restSeconds: 120),
            ProgramExercise(exerciseId: 'db_incline_press', sets: 3, minReps: 8, maxReps: 10, restSeconds: 90),
            ProgramExercise(exerciseId: 'lat_pulldown_wide', sets: 3, minReps: 8, maxReps: 12, restSeconds: 90),
            ProgramExercise(exerciseId: 'db_lateral_raise', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'ez_bar_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 60),
            ProgramExercise(exerciseId: 'cable_tricep_pushdown', sets: 3, minReps: 10, maxReps: 12, restSeconds: 60),
          ],
        ),
        WorkoutDay(
          id: 'ul_day_2',
          nameTr: 'Alt Vücut A (Ön Bacak & Kalça)',
          nameEn: 'Lower A (Quad Dominant)',
          weekday: 2, // Tuesday
          exercises: [
            ProgramExercise(exerciseId: 'bb_back_squat', sets: 4, minReps: 6, maxReps: 8, restSeconds: 150),
            ProgramExercise(exerciseId: 'bb_romanian_deadlift', sets: 3, minReps: 8, maxReps: 10, restSeconds: 120),
            ProgramExercise(exerciseId: 'leg_press', sets: 3, minReps: 10, maxReps: 12, restSeconds: 90),
            ProgramExercise(exerciseId: 'seated_leg_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 75),
            ProgramExercise(exerciseId: 'standing_calf_raise', sets: 4, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'cable_crunch', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
          ],
        ),
        WorkoutDay(
          id: 'ul_day_3',
          nameTr: 'Üst Vücut B (Hipertrofi & Omuz/Sırt)',
          nameEn: 'Upper B (Hypertrophy Focus)',
          weekday: 4, // Thursday
          exercises: [
            ProgramExercise(exerciseId: 'db_shoulder_press', sets: 4, minReps: 8, maxReps: 10, restSeconds: 105),
            ProgramExercise(exerciseId: 'pull_up', sets: 4, minReps: 6, maxReps: 10, restSeconds: 105),
            ProgramExercise(exerciseId: 'machine_chest_press', sets: 3, minReps: 10, maxReps: 12, restSeconds: 90),
            ProgramExercise(exerciseId: 'seated_cable_row', sets: 3, minReps: 10, maxReps: 12, restSeconds: 90),
            ProgramExercise(exerciseId: 'cable_face_pull', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'db_hammer_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 60),
            ProgramExercise(exerciseId: 'cable_overhead_ext', sets: 3, minReps: 10, maxReps: 14, restSeconds: 60),
          ],
        ),
        WorkoutDay(
          id: 'ul_day_4',
          nameTr: 'Alt Vücut B (Arka Bacak & Kalça)',
          nameEn: 'Lower B (Posterior Chain)',
          weekday: 5, // Friday
          exercises: [
            ProgramExercise(exerciseId: 'bb_deadlift', sets: 3, minReps: 5, maxReps: 6, restSeconds: 180),
            ProgramExercise(exerciseId: 'hack_squat', sets: 3, minReps: 8, maxReps: 12, restSeconds: 120),
            ProgramExercise(exerciseId: 'bb_hip_thrust', sets: 3, minReps: 8, maxReps: 12, restSeconds: 105),
            ProgramExercise(exerciseId: 'leg_extension', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'lying_leg_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 75),
            ProgramExercise(exerciseId: 'seated_calf_raise', sets: 4, minReps: 12, maxReps: 15, restSeconds: 60),
          ],
        ),
      ],
    ),

    // 2. Push / Pull / Legs (PPL)
    const WorkoutProgram(
      id: 'tpl_ppl_6d',
      nameTr: 'Push / Pull / Legs (İtiş / Çekiş / Bacak)',
      nameEn: 'Push / Pull / Legs (PPL)',
      descriptionTr:
          'İtiş, çekiş ve bacak günlerini ayıran yüksek hacimli profesyonel hipertrofi bölünmesi.',
      descriptionEn:
          'Classic high-volume hypertrophy split separating pushing, pulling, and leg sessions.',
      isTemplate: true,
      days: [
        WorkoutDay(
          id: 'ppl_push_1',
          nameTr: 'İtiş (Göğüs, Omuz, Triceps)',
          nameEn: 'Push (Chest, Shoulders, Triceps)',
          weekday: 1,
          exercises: [
            ProgramExercise(exerciseId: 'bb_bench_press', sets: 4, minReps: 6, maxReps: 8, restSeconds: 120),
            ProgramExercise(exerciseId: 'db_incline_press', sets: 3, minReps: 8, maxReps: 12, restSeconds: 90),
            ProgramExercise(exerciseId: 'machine_shoulder_press', sets: 3, minReps: 8, maxReps: 12, restSeconds: 90),
            ProgramExercise(exerciseId: 'pec_deck_fly', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'cable_lateral_raise', sets: 4, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'cable_tricep_pushdown', sets: 3, minReps: 10, maxReps: 12, restSeconds: 60),
            ProgramExercise(exerciseId: 'cable_overhead_ext', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
          ],
        ),
        WorkoutDay(
          id: 'ppl_pull_1',
          nameTr: 'Çekiş (Sırt, Arka Omuz, Biceps)',
          nameEn: 'Pull (Back, Rear Delts, Biceps)',
          weekday: 2,
          exercises: [
            ProgramExercise(exerciseId: 'lat_pulldown_wide', sets: 4, minReps: 8, maxReps: 10, restSeconds: 90),
            ProgramExercise(exerciseId: 'machine_chest_supported_row', sets: 4, minReps: 8, maxReps: 12, restSeconds: 90),
            ProgramExercise(exerciseId: 'db_one_arm_row', sets: 3, minReps: 10, maxReps: 12, restSeconds: 75),
            ProgramExercise(exerciseId: 'reverse_pec_deck', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'db_shrug', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'ez_bar_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 60),
            ProgramExercise(exerciseId: 'db_hammer_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 60),
          ],
        ),
        WorkoutDay(
          id: 'ppl_legs_1',
          nameTr: 'Bacak & Karın',
          nameEn: 'Legs & Core',
          weekday: 3,
          exercises: [
            ProgramExercise(exerciseId: 'bb_back_squat', sets: 4, minReps: 6, maxReps: 8, restSeconds: 150),
            ProgramExercise(exerciseId: 'bb_romanian_deadlift', sets: 3, minReps: 8, maxReps: 10, restSeconds: 120),
            ProgramExercise(exerciseId: 'bulgarian_split_squat', sets: 3, minReps: 8, maxReps: 10, restSeconds: 90),
            ProgramExercise(exerciseId: 'leg_extension', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'seated_leg_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 75),
            ProgramExercise(exerciseId: 'standing_calf_raise', sets: 4, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'hanging_leg_raise', sets: 3, minReps: 10, maxReps: 15, restSeconds: 60),
          ],
        ),
        WorkoutDay(
          id: 'ppl_push_2',
          nameTr: 'İtiş B (Üst Göğüs & Omuz)',
          nameEn: 'Push B (Upper Chest & Delts)',
          weekday: 4,
          exercises: [
            ProgramExercise(exerciseId: 'smith_incline_press', sets: 4, minReps: 8, maxReps: 10, restSeconds: 105),
            ProgramExercise(exerciseId: 'bb_overhead_press', sets: 3, minReps: 6, maxReps: 8, restSeconds: 120),
            ProgramExercise(exerciseId: 'cable_crossover_high', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'db_lateral_raise', sets: 4, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'ez_skull_crusher', sets: 3, minReps: 10, maxReps: 12, restSeconds: 75),
          ],
        ),
        WorkoutDay(
          id: 'ppl_pull_2',
          nameTr: 'Çekiş B (Genişlik & Kalınlık)',
          nameEn: 'Pull B (Width & Thickness)',
          weekday: 5,
          exercises: [
            ProgramExercise(exerciseId: 'pull_up', sets: 4, minReps: 6, maxReps: 10, restSeconds: 105),
            ProgramExercise(exerciseId: 't_bar_row', sets: 4, minReps: 8, maxReps: 10, restSeconds: 105),
            ProgramExercise(exerciseId: 'straight_arm_pulldown', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'cable_face_pull', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'db_incline_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 60),
          ],
        ),
        WorkoutDay(
          id: 'ppl_legs_2',
          nameTr: 'Bacak B (Kalça & Arka Bacak)',
          nameEn: 'Legs B (Glutes & Hamstrings)',
          weekday: 6,
          exercises: [
            ProgramExercise(exerciseId: 'hack_squat', sets: 4, minReps: 8, maxReps: 10, restSeconds: 120),
            ProgramExercise(exerciseId: 'bb_hip_thrust', sets: 4, minReps: 8, maxReps: 12, restSeconds: 105),
            ProgramExercise(exerciseId: 'lying_leg_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 75),
            ProgramExercise(exerciseId: 'hip_adduction_machine', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'seated_calf_raise', sets: 4, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'cable_crunch', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
          ],
        ),
      ],
    ),

    // 3. 3-Day Full Body
    const WorkoutProgram(
      id: 'tpl_full_body_3d',
      nameTr: '3 Günlük Full Body (Tüm Vücut)',
      nameEn: '3-Day Full Body Foundation',
      descriptionTr:
          'Yoğun çalışma temposu veya başlangıç-orta seviye için haftada 3 gün maksimum verim.',
      descriptionEn:
          'High-efficiency 3-day compound routine ideal for busy schedules or beginners.',
      isTemplate: true,
      days: [
        WorkoutDay(
          id: 'fb_a',
          nameTr: 'Tüm Vücut A',
          nameEn: 'Full Body A',
          weekday: 1,
          exercises: [
            ProgramExercise(exerciseId: 'bb_back_squat', sets: 3, minReps: 6, maxReps: 8, restSeconds: 150),
            ProgramExercise(exerciseId: 'bb_bench_press', sets: 3, minReps: 6, maxReps: 8, restSeconds: 120),
            ProgramExercise(exerciseId: 'lat_pulldown_wide', sets: 3, minReps: 8, maxReps: 12, restSeconds: 90),
            ProgramExercise(exerciseId: 'db_shoulder_press', sets: 3, minReps: 8, maxReps: 10, restSeconds: 90),
            ProgramExercise(exerciseId: 'seated_leg_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 75),
            ProgramExercise(exerciseId: 'plank', sets: 3, minReps: 45, maxReps: 60, restSeconds: 60),
          ],
        ),
        WorkoutDay(
          id: 'fb_b',
          nameTr: 'Tüm Vücut B',
          nameEn: 'Full Body B',
          weekday: 3,
          exercises: [
            ProgramExercise(exerciseId: 'bb_romanian_deadlift', sets: 3, minReps: 8, maxReps: 10, restSeconds: 120),
            ProgramExercise(exerciseId: 'db_incline_press', sets: 3, minReps: 8, maxReps: 12, restSeconds: 90),
            ProgramExercise(exerciseId: 'seated_cable_row', sets: 3, minReps: 10, maxReps: 12, restSeconds: 90),
            ProgramExercise(exerciseId: 'leg_press', sets: 3, minReps: 10, maxReps: 12, restSeconds: 90),
            ProgramExercise(exerciseId: 'db_lateral_raise', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'ez_bar_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 60),
          ],
        ),
        WorkoutDay(
          id: 'fb_c',
          nameTr: 'Tüm Vücut C',
          nameEn: 'Full Body C',
          weekday: 5,
          exercises: [
            ProgramExercise(exerciseId: 'hack_squat', sets: 3, minReps: 8, maxReps: 10, restSeconds: 120),
            ProgramExercise(exerciseId: 'machine_chest_press', sets: 3, minReps: 10, maxReps: 12, restSeconds: 90),
            ProgramExercise(exerciseId: 'db_one_arm_row', sets: 3, minReps: 10, maxReps: 12, restSeconds: 75),
            ProgramExercise(exerciseId: 'cable_face_pull', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'cable_tricep_pushdown', sets: 3, minReps: 10, maxReps: 12, restSeconds: 60),
            ProgramExercise(exerciseId: 'cable_crunch', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
          ],
        ),
      ],
    ),

    // 4. 4-Day Classic Bodybuilding Split
    const WorkoutProgram(
      id: 'tpl_classic_4d',
      nameTr: '4 Günlük Klasik Bölgesel Split',
      nameEn: '4-Day Classic Body-Part Split',
      descriptionTr:
          'Göğüs+Triceps, Sırt+Biceps, Omuz+Karın ve Bacak odaklı yüksek pompalama (pump) programı.',
      descriptionEn:
          'Dedicated body-part focus: Chest+Tri, Back+Bi, Shoulders+Abs, and Legs.',
      isTemplate: true,
      days: [
        WorkoutDay(
          id: 'cl_chest_tri',
          nameTr: 'Göğüs & Triceps',
          nameEn: 'Chest & Triceps',
          weekday: 1,
          exercises: [
            ProgramExercise(exerciseId: 'bb_bench_press', sets: 4, minReps: 6, maxReps: 8, restSeconds: 120),
            ProgramExercise(exerciseId: 'db_incline_press', sets: 4, minReps: 8, maxReps: 10, restSeconds: 90),
            ProgramExercise(exerciseId: 'pec_deck_fly', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'cable_crossover_high', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'ez_skull_crusher', sets: 3, minReps: 10, maxReps: 12, restSeconds: 75),
            ProgramExercise(exerciseId: 'cable_tricep_pushdown', sets: 3, minReps: 10, maxReps: 14, restSeconds: 60),
          ],
        ),
        WorkoutDay(
          id: 'cl_back_bi',
          nameTr: 'Sırt & Biceps',
          nameEn: 'Back & Biceps',
          weekday: 2,
          exercises: [
            ProgramExercise(exerciseId: 'lat_pulldown_wide', sets: 4, minReps: 8, maxReps: 12, restSeconds: 90),
            ProgramExercise(exerciseId: 'bb_bent_row', sets: 4, minReps: 6, maxReps: 10, restSeconds: 105),
            ProgramExercise(exerciseId: 'seated_cable_row', sets: 3, minReps: 10, maxReps: 12, restSeconds: 75),
            ProgramExercise(exerciseId: 'straight_arm_pulldown', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'machine_preacher_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 60),
            ProgramExercise(exerciseId: 'db_hammer_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 60),
          ],
        ),
        WorkoutDay(
          id: 'cl_shoulders',
          nameTr: 'Omuz, Trapez & Karın',
          nameEn: 'Shoulders, Traps & Abs',
          weekday: 4,
          exercises: [
            ProgramExercise(exerciseId: 'db_shoulder_press', sets: 4, minReps: 8, maxReps: 10, restSeconds: 105),
            ProgramExercise(exerciseId: 'cable_lateral_raise', sets: 4, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'reverse_pec_deck', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'db_shrug', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'cable_crunch', sets: 4, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'cable_woodchopper', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
          ],
        ),
        WorkoutDay(
          id: 'cl_legs',
          nameTr: 'Bacak (Tam Kapsamlı)',
          nameEn: 'Full Leg Day',
          weekday: 5,
          exercises: [
            ProgramExercise(exerciseId: 'bb_back_squat', sets: 4, minReps: 6, maxReps: 8, restSeconds: 150),
            ProgramExercise(exerciseId: 'leg_press', sets: 4, minReps: 10, maxReps: 12, restSeconds: 105),
            ProgramExercise(exerciseId: 'bb_romanian_deadlift', sets: 3, minReps: 8, maxReps: 10, restSeconds: 120),
            ProgramExercise(exerciseId: 'leg_extension', sets: 3, minReps: 12, maxReps: 15, restSeconds: 60),
            ProgramExercise(exerciseId: 'lying_leg_curl', sets: 3, minReps: 10, maxReps: 12, restSeconds: 75),
            ProgramExercise(exerciseId: 'standing_calf_raise', sets: 4, minReps: 12, maxReps: 15, restSeconds: 60),
          ],
        ),
      ],
    ),
  ];
}
