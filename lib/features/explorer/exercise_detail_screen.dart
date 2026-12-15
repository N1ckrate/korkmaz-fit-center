import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../core/data/exercise_database.dart';
import '../../core/models/exercise.dart';
import '../../core/providers/app_providers.dart';
import '../anatomy/widgets/anatomy_map_widget.dart';
import '../workout/active_workout_provider.dart';
import '../workout/active_workout_screen.dart';

class ExerciseDetailScreen extends ConsumerWidget {
  const ExerciseDetailScreen({super.key, required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isTr = s.isTr;
    final activeWorkout = ref.watch(activeWorkoutProvider);
    final alternatives = ExerciseDatabase.getAlternatives(exercise, maxCount: 5);
    final best1RM = ref
        .read(activeWorkoutProvider.notifier)
        .getHistoricalBest1RM(exercise.id);

    final isInActiveWorkout = activeWorkout != null &&
        activeWorkout.exercises.any((e) => e.exerciseId == exercise.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          exercise.name(isTr),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (activeWorkout != null && !isInActiveWorkout)
            TextButton.icon(
              onPressed: () {
                ref
                    .read(activeWorkoutProvider.notifier)
                    .addExercise(exercise.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(s.addedToWorkout)),
                );
              },
              icon: const Icon(Icons.add_circle_rounded,
                  color: AppColors.crimson, size: 18),
              label: Text(
                s.add,
                style: const TextStyle(
                  color: AppColors.crimson,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          // Top badges
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PillBadge(
                icon: exercise.equipment.icon,
                label: exercise.equipment.label(isTr),
                color: AppColors.textPrimary,
                bg: AppColors.surfaceElevated,
              ),
              _PillBadge(
                icon: Icons.bolt_rounded,
                label: exercise.isCompound ? s.compound : s.isolation,
                color: AppColors.crimson,
                bg: AppColors.crimson.withValues(alpha: 0.16),
              ),
              _PillBadge(
                icon: Icons.signal_cellular_alt_rounded,
                label: exercise.difficulty.label(isTr),
                color: AppColors.amber,
                bg: AppColors.amber.withValues(alpha: 0.16),
              ),
              if (best1RM > 0)
                _PillBadge(
                  icon: Icons.emoji_events_rounded,
                  label: 'PR: ${best1RM.toStringAsFixed(1)} kg e1RM',
                  color: AppColors.emerald,
                  bg: AppColors.emerald.withValues(alpha: 0.16),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // Dual-View Anatomy Diagram (Glowing Crimson Primary + Amber Secondary)
          GlassCard(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
            accentColor: AppColors.crimson,
            child: Column(
              children: [
                AnatomyMapWidget(
                  mode: AnatomyDisplayMode.exerciseHighlight,
                  isTr: isTr,
                  primaryMuscles: exercise.primaryMuscles,
                  secondaryMuscles: exercise.secondaryMuscles,
                  height: 295,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    ...exercise.primaryMuscles.map(
                      (m) => _MuscleChip(
                        label: m.label(isTr),
                        color: AppColors.crimson,
                      ),
                    ),
                    ...exercise.secondaryMuscles.map(
                      (m) => _MuscleChip(
                        label: m.label(isTr),
                        color: AppColors.amber,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Form Cues
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeading(
                  icon: Icons.check_circle_outline_rounded,
                  title: s.formCues,
                  color: AppColors.emerald,
                ),
                const SizedBox(height: 10),
                ...exercise.formCues(isTr).asMap().entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.emerald.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            '${entry.key + 1}',
                            style: const TextStyle(
                              color: AppColors.emerald,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Breathing Technique
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeading(
                  icon: Icons.air_rounded,
                  title: s.breathingTip,
                  color: AppColors.cyan,
                ),
                const SizedBox(height: 8),
                Text(
                  exercise.breathing(isTr),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Common Mistakes
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeading(
                  icon: Icons.warning_amber_rounded,
                  title: s.commonMistakes,
                  color: AppColors.amber,
                ),
                const SizedBox(height: 8),
                ...exercise.commonMistakes(isTr).map(
                      (mistake) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 4),
                              child: Icon(
                                Icons.close_rounded,
                                size: 15,
                                color: AppColors.crimson,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                mistake,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13.5,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // SMART ALTERNATIVE EXERCISES ("Benzer / Alternatif Hareketler")
          Row(
            children: [
              const Icon(Icons.swap_horiz_rounded,
                  color: AppColors.crimson, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.alternativeExercises,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      s.alternativeSubtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          SizedBox(
            height: 190,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: alternatives.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, idx) {
                final alt = alternatives[idx];
                return SizedBox(
                  width: 228,
                  child: GlassCard(
                    onTap: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => ExerciseDetailScreen(exercise: alt),
                        ),
                      );
                    },
                    padding: const EdgeInsets.all(14),
                    borderRadius: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: AppColors.amber.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                alt.equipment.icon,
                                size: 17,
                                color: AppColors.amber,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                alt.equipment.label(isTr),
                                style: const TextStyle(
                                  color: AppColors.amber,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          alt.name(isTr),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          alt.primaryMuscles.map((m) => m.label(isTr)).join(' • '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              final notifier =
                                  ref.read(activeWorkoutProvider.notifier);
                              if (activeWorkout == null) {
                                // Start quick workout directly with this alternative!
                                notifier.startFreestyle(
                                  isTr: isTr,
                                  initialExerciseIds: [alt.id],
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(s.addedToWorkout)),
                                );
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const ActiveWorkoutScreen(),
                                  ),
                                );
                              } else if (isInActiveWorkout) {
                                notifier.swapExercise(
                                  currentExerciseId: exercise.id,
                                  replacementExerciseId: alt.id,
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(s.swappedSuccess)),
                                );
                              } else {
                                notifier.addExercise(alt.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(s.addedToWorkout)),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              backgroundColor: isInActiveWorkout
                                  ? AppColors.crimson
                                  : AppColors.surfaceElevated,
                              foregroundColor: Colors.white,
                              textStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                            label: Text(
                              isInActiveWorkout
                                  ? s.swapIntoWorkout
                                  : s.addToActiveWorkout,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MuscleChip extends StatelessWidget {
  const _MuscleChip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.icon,
    required this.title,
    required this.color,
  });

  final IconData icon;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
