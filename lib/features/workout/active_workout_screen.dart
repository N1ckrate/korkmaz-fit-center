import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../core/data/exercise_database.dart';
import '../../core/models/exercise.dart';
import '../../core/models/workout_log.dart';
import '../../core/providers/app_providers.dart';
import '../explorer/exercise_detail_screen.dart';
import 'active_workout_provider.dart';
import 'plate_calculator_sheet.dart';

class ActiveWorkoutScreen extends ConsumerWidget {
  const ActiveWorkoutScreen({super.key});

  String _formatDuration(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final isTr = s.isTr;
    final workout = ref.watch(activeWorkoutProvider);

    if (workout == null) {
      return Scaffold(
        appBar: AppBar(title: Text(s.liveWorkout)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.fitness_center_rounded,
                    size: 56, color: AppColors.textMuted),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    ref
                        .read(activeWorkoutProvider.notifier)
                        .startFreestyle(isTr: isTr);
                  },
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(s.startQuickWorkout),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final notifier = ref.read(activeWorkoutProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              workout.dayName,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${_formatDuration(workout.elapsedSeconds)}  •  ${workout.totalVolumeKg.toStringAsFixed(0)} kg  •  ${workout.completedSetsCount}/${workout.totalSetsCount} ${s.sets}',
              style: kTabularStyle.copyWith(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: s.plateCalculator,
            onPressed: () => showPlateCalculatorSheet(context),
            icon: const Icon(Icons.calculate_rounded, color: AppColors.amber),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton(
              onPressed: () => _confirmFinish(context, ref),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.emerald.withValues(alpha: 0.2),
                foregroundColor: AppColors.emerald,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                s.finishWorkout,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Automatic Rest Timer Strip
          if (workout.isRestRunning || workout.restRemainingSeconds > 0)
            _RestTimerBanner(
              remaining: workout.restRemainingSeconds,
              total: workout.restTotalSeconds,
              isTr: isTr,
              onAdjust: notifier.adjustRestTimer,
              onSkip: notifier.skipRestTimer,
            ),

          // Live PR celebration banner
          if (workout.lastPrMessage != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: LinearGradient(
                  colors: [
                    AppColors.amber.withValues(alpha: 0.26),
                    AppColors.crimson.withValues(alpha: 0.22),
                  ],
                ),
                border: Border.all(color: AppColors.amber.withValues(alpha: 0.6)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events_rounded,
                      color: AppColors.amber, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${s.newPrBadge} ${workout.lastPrMessage}',
                      style: kTabularStyle.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Exercise Cards List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
              children: [
                ...workout.exercises.asMap().entries.map((entry) {
                  final exIdx = entry.key;
                  final loggedEx = entry.value;
                  final exercise = ExerciseDatabase.getById(loggedEx.exerciseId);
                  if (exercise == null) return const SizedBox.shrink();
                  final prevSets = notifier.getPreviousSessionSets(exercise.id);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _WorkoutExerciseCard(
                      exerciseIndex: exIdx,
                      exercise: exercise,
                      loggedExercise: loggedEx,
                      previousSets: prevSets,
                      isTr: isTr,
                      onSwapTap: () =>
                          _showSwapAlternativeSheet(context, ref, exercise),
                    ),
                  );
                }),

                // Add exercise + Discard actions
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showAddExercisePicker(context, ref),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(s.addExercise),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () => _confirmDiscard(context, ref),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.crimson,
                        side: BorderSide(
                          color: AppColors.crimson.withValues(alpha: 0.4),
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: Text(s.discardWorkout),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showSwapAlternativeSheet(
    BuildContext context,
    WidgetRef ref,
    Exercise currentExercise,
  ) async {
    final s = ref.read(stringsProvider);
    final isTr = s.isTr;
    final alts = ExerciseDatabase.getAlternatives(currentExercise, maxCount: 5);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.charcoal,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              s.alternativeExercises,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              '${currentExercise.name(isTr)} →',
              style: const TextStyle(
                color: AppColors.crimson,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 14),
            ...alts.map(
              (alt) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  borderRadius: 14,
                  onTap: () {
                    ref.read(activeWorkoutProvider.notifier).swapExercise(
                          currentExerciseId: currentExercise.id,
                          replacementExerciseId: alt.id,
                        );
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.swappedSuccess)),
                    );
                  },
                  child: Row(
                    children: [
                      Icon(alt.equipment.icon,
                          color: AppColors.amber, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alt.name(isTr),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '${alt.equipment.label(isTr)} • ${alt.primaryMuscles.map((m) => m.label(isTr)).join(', ')}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.swap_horiz_rounded,
                          color: AppColors.crimson),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddExercisePicker(BuildContext context, WidgetRef ref) async {
    final s = ref.read(stringsProvider);
    final isTr = s.isTr;
    String query = '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.charcoal,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final items = ExerciseDatabase.filter(query: query);
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.78,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    autofocus: false,
                    decoration: InputDecoration(
                      hintText: s.searchExercises,
                      prefixIcon: const Icon(Icons.search_rounded),
                    ),
                    onChanged: (v) => setModalState(() => query = v),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final ex = items[i];
                        return ListTile(
                          tileColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          leading: Icon(ex.equipment.icon,
                              color: AppColors.crimson),
                          title: Text(
                            ex.name(isTr),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${ex.equipment.label(isTr)} • ${ex.primaryMuscles.map((m) => m.label(isTr)).join(', ')}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(Icons.add_circle_rounded,
                              color: AppColors.emerald),
                          onTap: () {
                            ref
                                .read(activeWorkoutProvider.notifier)
                                .addExercise(ex.id);
                            Navigator.of(ctx).pop();
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmFinish(BuildContext context, WidgetRef ref) async {
    final s = ref.read(stringsProvider);
    final workout = ref.read(activeWorkoutProvider);
    if (workout == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.finishWorkout),
        content: Text(
          '${workout.completedSetsCount} ${s.completedSets} • ${workout.totalVolumeKg.toStringAsFixed(0)} kg ${s.volume}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.save),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(activeWorkoutProvider.notifier).finishAndSave();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.workoutSaved)),
        );
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _confirmDiscard(BuildContext context, WidgetRef ref) async {
    final s = ref.read(stringsProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.discardWorkout),
        content: Text(
          s.isTr
              ? 'Bu canlı antrenman kaydedilmeden kapatılacak.'
              : 'This live workout session will be discarded without saving.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.discardWorkout),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(activeWorkoutProvider.notifier).discard();
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}

class _RestTimerBanner extends StatelessWidget {
  const _RestTimerBanner({
    required this.remaining,
    required this.total,
    required this.isTr,
    required this.onAdjust,
    required this.onSkip,
  });

  final int remaining;
  final int total;
  final bool isTr;
  final ValueChanged<int> onAdjust;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final progress = total > 0 ? (remaining / total).clamp(0.0, 1.0) : 0.0;
    final mins = remaining ~/ 60;
    final secs = remaining % 60;
    final formatted =
        '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.crimson.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.timer_rounded,
                  color: AppColors.crimson, size: 20),
              const SizedBox(width: 8),
              Text(
                isTr ? 'Dinlenme' : 'Rest',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                formatted,
                style: kTabularStyle.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              _TimerPill(label: '-15s', onTap: () => onAdjust(-15)),
              const SizedBox(width: 6),
              _TimerPill(label: '+15s', onTap: () => onAdjust(15)),
              const SizedBox(width: 6),
              _TimerPill(
                label: isTr ? 'Atla' : 'Skip',
                isAccent: true,
                onTap: onSkip,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: AppColors.obsidian,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.crimson),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimerPill extends StatelessWidget {
  const _TimerPill({
    required this.label,
    required this.onTap,
    this.isAccent = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isAccent;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: isAccent
              ? AppColors.crimson.withValues(alpha: 0.22)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isAccent
                ? AppColors.crimson.withValues(alpha: 0.6)
                : AppColors.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isAccent ? AppColors.crimson : AppColors.textPrimary,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _WorkoutExerciseCard extends ConsumerWidget {
  const _WorkoutExerciseCard({
    required this.exerciseIndex,
    required this.exercise,
    required this.loggedExercise,
    required this.previousSets,
    required this.isTr,
    required this.onSwapTap,
  });

  final int exerciseIndex;
  final Exercise exercise;
  final LoggedExercise loggedExercise;
  final List<LoggedSet> previousSets;
  final bool isTr;
  final VoidCallback onSwapTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final notifier = ref.read(activeWorkoutProvider.notifier);

    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            ExerciseDetailScreen(exercise: exercise),
                      ),
                    );
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.name(isTr),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${exercise.equipment.label(isTr)} • ${isTr ? 'Hedef' : 'Target'}: ${loggedExercise.targetRepRange} • ${loggedExercise.restSeconds}s',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: s.swapAlternative,
                onPressed: onSwapTap,
                icon: const Icon(Icons.swap_horiz_rounded,
                    color: AppColors.amber, size: 22),
              ),
              IconButton(
                tooltip: s.plateCalculator,
                onPressed: () {
                  final w = loggedExercise.sets.isNotEmpty &&
                          loggedExercise.sets.first.weightKg >= 20
                      ? loggedExercise.sets.first.weightKg
                      : 60.0;
                  showPlateCalculatorSheet(context, initialWeight: w);
                },
                icon: const Icon(Icons.fitness_center_rounded,
                    color: AppColors.textSecondary, size: 19),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Table header
          Row(
            children: [
              const SizedBox(
                width: 30,
                child: Text(
                  '#',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  s.previousSession,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  '${s.weight} (kg)',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  s.reps,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 44),
            ],
          ),
          const SizedBox(height: 6),

          // Set rows
          ...loggedExercise.sets.asMap().entries.map((entry) {
            final setIdx = entry.key;
            final setItem = entry.value;
            final prev = setIdx < previousSets.length ? previousSets[setIdx] : null;
            return _SetRowWidget(
              key: ValueKey('${loggedExercise.exerciseId}_${setItem.setNumber}_$setIdx'),
              setItem: setItem,
              previousSet: prev,
              onWeightChanged: (w) => notifier.updateSetValues(
                exerciseIndex: exerciseIndex,
                setIndex: setIdx,
                weightKg: w,
              ),
              onRepsChanged: (r) => notifier.updateSetValues(
                exerciseIndex: exerciseIndex,
                setIndex: setIdx,
                reps: r,
              ),
              onToggleComplete: () =>
                  notifier.toggleSetCompleted(exerciseIndex, setIdx),
            );
          }),
          const SizedBox(height: 8),

          Row(
            children: [
              TextButton.icon(
                onPressed: () => notifier.addSet(exerciseIndex),
                icon: const Icon(Icons.add_rounded, size: 17),
                label: Text(s.addSet),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
              ),
              const Spacer(),
              if (loggedExercise.sets.length > 1)
                TextButton(
                  onPressed: () => notifier.removeSet(
                    exerciseIndex,
                    loggedExercise.sets.length - 1,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textMuted,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(isTr ? '- Set' : '- Set'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SetRowWidget extends StatefulWidget {
  const _SetRowWidget({
    super.key,
    required this.setItem,
    required this.previousSet,
    required this.onWeightChanged,
    required this.onRepsChanged,
    required this.onToggleComplete,
  });

  final LoggedSet setItem;
  final LoggedSet? previousSet;
  final ValueChanged<double> onWeightChanged;
  final ValueChanged<int> onRepsChanged;
  final VoidCallback onToggleComplete;

  @override
  State<_SetRowWidget> createState() => _SetRowWidgetState();
}

class _SetRowWidgetState extends State<_SetRowWidget> {
  late final TextEditingController _weightCtrl;
  late final TextEditingController _repsCtrl;

  @override
  void initState() {
    super.initState();
    _weightCtrl = TextEditingController(
      text: widget.setItem.weightKg > 0 ? _fmt(widget.setItem.weightKg) : '',
    );
    _repsCtrl = TextEditingController(
      text: widget.setItem.reps > 0 ? widget.setItem.reps.toString() : '',
    );
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    _weightCtrl.dispose();
    _repsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = widget.setItem.completed;
    final prev = widget.previousSet;
    final prevText = prev != null
        ? '${_fmt(prev.weightKg)}×${prev.reps}'
        : '—';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
      decoration: BoxDecoration(
        color: done
            ? AppColors.emerald.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: done
              ? AppColors.emerald.withValues(alpha: 0.35)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Text(
                  '${widget.setItem.setNumber}',
                  textAlign: TextAlign.center,
                  style: kTabularStyle.copyWith(
                    color: done ? AppColors.emerald : AppColors.textSecondary,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                if (widget.setItem.isPR)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: AppColors.amber,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'PR',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              prevText,
              textAlign: TextAlign.center,
              style: kTabularStyle.copyWith(
                color: AppColors.textMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: TextField(
                controller: _weightCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.center,
                style: kTabularStyle.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
                decoration: const InputDecoration(
                  hintText: '0',
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                ),
                onChanged: (v) {
                  final parsed =
                      double.tryParse(v.replaceAll(',', '.')) ?? 0.0;
                  widget.onWeightChanged(parsed);
                },
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: TextField(
                controller: _repsCtrl,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: kTabularStyle.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
                decoration: const InputDecoration(
                  hintText: '0',
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                ),
                onChanged: (v) {
                  final parsed = int.tryParse(v) ?? 0;
                  widget.onRepsChanged(parsed);
                },
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: IconButton(
              onPressed: widget.onToggleComplete,
              icon: Icon(
                done
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: done ? AppColors.emerald : AppColors.textMuted,
                size: 26,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
