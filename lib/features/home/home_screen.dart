import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../core/models/muscle_group.dart';
import '../../core/models/workout_program.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/fitness_calculator.dart';
import '../anatomy/widgets/anatomy_map_widget.dart';
import '../workout/active_workout_provider.dart';
import '../workout/active_workout_screen.dart';
import '../workout/plate_calculator_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  MuscleGroup? _inspectedMuscle;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isTr = s.isTr;
    final profile = ref.watch(profileProvider);
    final activeProgram = ref.watch(activeProgramProvider);
    final activeWorkout = ref.watch(activeWorkoutProvider);
    final logs = ref.watch(workoutLogsProvider);
    final streak = ref.watch(streakProvider);
    final recoveryMap = ref.watch(recoveryHeatmapProvider);
    final dailyHabit = ref.watch(dailyHabitProvider);
    final supplements = ref.watch(supplementsListProvider);

    final todayWeekday = DateTime.now().weekday;
    WorkoutDay? todayDay;
    if (activeProgram != null) {
      for (final d in activeProgram.days) {
        if (d.weekday == todayWeekday) {
          todayDay = d;
          break;
        }
      }
    }

    final weekStart = DateTime.now().subtract(Duration(days: todayWeekday - 1));
    final weekStartDate =
        DateTime(weekStart.year, weekStart.month, weekStart.day);
    final thisWeekCount = logs
        .where((l) => !l.date.isBefore(weekStartDate))
        .map((l) => l.dateKey)
        .toSet()
        .length;

    final inspectedInfo =
        _inspectedMuscle != null ? recoveryMap[_inspectedMuscle!] : null;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 115),
          children: [
            // Branded Header
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Image.asset(
                    'assets/icon/app_icon.png',
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 44,
                      height: 44,
                      color: AppColors.crimson,
                      alignment: Alignment.center,
                      child: const Text(
                        'K',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'KORKMAZ FIT CENTER',
                        style: const TextStyle(
                          color: AppColors.crimson,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Text(
                        '${s.welcomeBack}, ${profile.name}',
                        style: Theme.of(context).textTheme.titleLarge,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: s.plateCalculator,
                  onPressed: () => showPlateCalculatorSheet(context),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.borderSubtle),
                  ),
                  icon: const Icon(Icons.calculate_rounded,
                      color: AppColors.amber, size: 21),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Quick Stats Strip
            Row(
              children: [
                Expanded(
                  child: _MiniStatCard(
                    icon: Icons.local_fire_department_rounded,
                    color: AppColors.amber,
                    value: '$streak',
                    label: s.streak,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniStatCard(
                    icon: Icons.calendar_today_rounded,
                    color: AppColors.crimson,
                    value: '$thisWeekCount/${profile.trainingDaysPerWeek}',
                    label: s.thisWeek,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniStatCard(
                    icon: Icons.check_circle_rounded,
                    color: AppColors.emerald,
                    value: '${logs.length}',
                    label: s.totalWorkouts,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Today's Workout Hero CTA
            GlassCard(
              accentColor:
                  activeWorkout != null ? AppColors.emerald : AppColors.crimson,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: (activeWorkout != null
                                  ? AppColors.emerald
                                  : AppColors.crimson)
                              .withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          activeWorkout != null
                              ? s.activeWorkoutBanner
                              : s.todayWorkout.toUpperCase(),
                          style: TextStyle(
                            color: activeWorkout != null
                                ? AppColors.emerald
                                : AppColors.crimson,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          const Icon(Icons.offline_pin_rounded,
                              size: 14, color: AppColors.emerald),
                          const SizedBox(width: 4),
                          Text(
                            s.offlineReady,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (activeWorkout != null) ...[
                    Text(
                      activeWorkout.dayName,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${activeWorkout.completedSetsCount}/${activeWorkout.totalSetsCount} ${s.sets} • ${activeWorkout.totalVolumeKg.toStringAsFixed(0)} kg',
                      style: kTabularStyle.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ActiveWorkoutScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.emerald,
                          foregroundColor: Colors.black,
                        ),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(s.resumeWorkout),
                      ),
                    ),
                  ] else if (todayDay != null && activeProgram != null) ...[
                    Text(
                      todayDay.name(isTr),
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${activeProgram.name(isTr)} • ${todayDay.exercises.length} ${isTr ? 'hareket' : 'exercises'}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              ref
                                  .read(activeWorkoutProvider.notifier)
                                  .startFromDay(
                                    programId: activeProgram.id,
                                    day: todayDay!,
                                    isTr: isTr,
                                  );
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const ActiveWorkoutScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.bolt_rounded),
                            label: Text(s.startWorkout),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: () {
                            ref
                                .read(activeWorkoutProvider.notifier)
                                .startFreestyle(isTr: isTr);
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ActiveWorkoutScreen(),
                              ),
                            );
                          },
                          child: Text(isTr ? 'Serbest' : 'Free'),
                        ),
                      ],
                    ),
                  ] else ...[
                    Text(
                      s.restDayTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.restDaySubtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              if (activeProgram != null &&
                                  activeProgram.days.isNotEmpty) {
                                ref
                                    .read(activeWorkoutProvider.notifier)
                                    .startFromDay(
                                      programId: activeProgram.id,
                                      day: activeProgram.days.first,
                                      isTr: isTr,
                                    );
                              } else {
                                ref
                                    .read(activeWorkoutProvider.notifier)
                                    .startFreestyle(isTr: isTr);
                              }
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const ActiveWorkoutScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(s.startWorkout),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: () {
                            ref
                                .read(activeWorkoutProvider.notifier)
                                .startFreestyle(isTr: isTr);
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ActiveWorkoutScreen(),
                              ),
                            );
                          },
                          child: Text(s.startQuickWorkout),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // PRO FEATURE #1: Muscle Recovery Heatmap (24-72h)
            GlassCard(
              padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.monitor_heart_rounded,
                          color: AppColors.crimson, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.recoveryHeatmap,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (logs.isEmpty)
                        TextButton(
                          onPressed: () async {
                            await seedSampleData(ref);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(s.demoLoaded)),
                              );
                            }
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            foregroundColor: AppColors.amber,
                          ),
                          child: Text(
                            isTr ? 'Demo' : 'Demo',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    s.recoveryHint,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AnatomyMapWidget(
                    mode: AnatomyDisplayMode.recoveryHeatmap,
                    isTr: isTr,
                    recoveryMap: recoveryMap,
                    selectedMuscle: _inspectedMuscle,
                    onMuscleTap: (m) => setState(() {
                      _inspectedMuscle = _inspectedMuscle == m ? null : m;
                    }),
                    height: 270,
                  ),
                  if (inspectedInfo != null) ...[
                    const SizedBox(height: 10),
                    _RecoveryInspectorBar(info: inspectedInfo, isTr: isTr),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // PRO FEATURE #5: Daily Water & Supplement Checklist
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.water_drop_rounded,
                          color: AppColors.cyan, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.dailyWaterAndSupps,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        '${(dailyHabit.waterMl / 1000).toStringAsFixed(2)} / ${(dailyHabit.waterGoalMl / 1000).toStringAsFixed(1)} L',
                        style: kTabularStyle.copyWith(
                          color: AppColors.cyan,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: dailyHabit.waterProgress,
                      minHeight: 10,
                      backgroundColor: AppColors.obsidian,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(AppColors.cyan),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _WaterChip(
                        label: '-250 ml',
                        onTap: () => ref
                            .read(dailyHabitProvider.notifier)
                            .addWater(-250),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _WaterChip(
                          label: '+250 ml',
                          highlighted: true,
                          onTap: () => ref
                              .read(dailyHabitProvider.notifier)
                              .addWater(250),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _WaterChip(
                          label: '+500 ml',
                          highlighted: true,
                          onTap: () => ref
                              .read(dailyHabitProvider.notifier)
                              .addWater(500),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      Text(
                        s.supplements,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => _showAddSupplementDialog(context),
                        child: Text(
                          '+ ${s.add}',
                          style: const TextStyle(
                            color: AppColors.crimson,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: supplements.map((supp) {
                      final taken =
                          dailyHabit.takenSupplements[supp.id] ?? false;
                      return GestureDetector(
                        onTap: () => ref
                            .read(dailyHabitProvider.notifier)
                            .toggleSupplement(supp.id),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: taken
                                ? AppColors.emerald.withValues(alpha: 0.16)
                                : AppColors.charcoal,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: taken
                                  ? AppColors.emerald
                                  : AppColors.borderSubtle,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                taken
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                size: 16,
                                color: taken
                                    ? AppColors.emerald
                                    : AppColors.textMuted,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${supp.name(isTr)}${supp.dosage.isNotEmpty ? ' (${supp.dosage})' : ''}',
                                style: TextStyle(
                                  color: taken
                                      ? AppColors.emerald
                                      : AppColors.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  decoration: taken
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Quick Pro Tools Row
            Row(
              children: [
                Expanded(
                  child: GlassCard(
                    onTap: () => showPlateCalculatorSheet(context),
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Icon(Icons.calculate_rounded,
                            color: AppColors.amber),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.plateCalculator,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GlassCard(
                    onTap: () =>
                        ref.read(navigationIndexProvider.notifier).state = 3,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Icon(Icons.show_chart_rounded,
                            color: AppColors.crimson),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s.oneRmShort,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddSupplementDialog(BuildContext context) async {
    final s = ref.read(stringsProvider);
    final nameCtrl = TextEditingController();
    final doseCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.isTr ? 'Takviye Ekle' : 'Add Supplement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: s.isTr ? 'Takviye Adı' : 'Supplement Name',
                hintText: s.isTr ? 'Örn: ZMA / BCAA' : 'e.g., ZMA / Electrolytes',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: doseCtrl,
              decoration: InputDecoration(
                labelText: s.isTr ? 'Doz (İsteğe bağlı)' : 'Dosage (Optional)',
                hintText: '1 ölçek / 5g',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isNotEmpty) {
                ref
                    .read(supplementsListProvider.notifier)
                    .addSupplement(name, doseCtrl.text.trim());
              }
              Navigator.of(ctx).pop();
            },
            child: Text(s.add),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    doseCtrl.dispose();
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      borderRadius: 16,
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 5),
          Text(
            value,
            style: kTabularStyle.copyWith(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecoveryInspectorBar extends StatelessWidget {
  const _RecoveryInspectorBar({required this.info, required this.isTr});

  final MuscleRecoveryInfo info;
  final bool isTr;

  @override
  Widget build(BuildContext context) {
    final Color color;
    switch (info.state) {
      case MuscleRecoveryState.fatigued:
        color = AppColors.crimson;
        break;
      case MuscleRecoveryState.recovering:
        color = AppColors.amber;
        break;
      case MuscleRecoveryState.ready:
        color = AppColors.emerald;
        break;
    }

    final timeStr = info.hoursSinceTrained != null
        ? ' • ${info.hoursSinceTrained!.round()} ${isTr ? 'saat önce' : 'h ago'} (${info.recentSets} ${isTr ? 'set' : 'sets'})'
        : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${info.muscle.label(isTr)} • ${info.state.label(isTr)} (%${info.recoveryPercent.round()})$timeStr',
              style: kTabularStyle.copyWith(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaterChip extends StatelessWidget {
  const _WaterChip({
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: highlighted
              ? AppColors.cyan.withValues(alpha: 0.16)
              : AppColors.charcoal,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: highlighted
                ? AppColors.cyan.withValues(alpha: 0.5)
                : AppColors.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: kTabularStyle.copyWith(
            color: highlighted ? AppColors.cyan : AppColors.textSecondary,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}
