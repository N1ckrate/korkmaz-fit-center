import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../core/data/exercise_database.dart';
import '../../core/models/workout_log.dart';
import '../../core/models/workout_program.dart';
import '../../core/providers/app_providers.dart';
import '../workout/active_workout_provider.dart';
import '../workout/active_workout_screen.dart';
import 'program_editor_screen.dart';

class ProgramsScreen extends ConsumerStatefulWidget {
  const ProgramsScreen({super.key});

  @override
  ConsumerState<ProgramsScreen> createState() => _ProgramsScreenState();
}

class _ProgramsScreenState extends ConsumerState<ProgramsScreen> {
  DateTime _focusedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selectedDate = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );
  bool _weeklyView = false;

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isTr = s.isTr;
    final programs = ref.watch(programsProvider);
    final activeProgram = ref.watch(activeProgramProvider);
    final logs = ref.watch(workoutLogsProvider);
    final streak = ref.watch(streakProvider);

    final logsByDate = <String, List<WorkoutLog>>{};
    for (final l in logs) {
      logsByDate.putIfAbsent(l.dateKey, () => []).add(l);
    }

    final scheduledWeekdays = <int, WorkoutDay>{};
    if (activeProgram != null) {
      for (final d in activeProgram.days) {
        scheduledWeekdays[d.weekday] = d;
      }
    }

    final selectedKey = _dateKey(_selectedDate);
    final selectedLogs = logsByDate[selectedKey] ?? const [];
    final scheduledForSelected = scheduledWeekdays[_selectedDate.weekday];

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
          children: [
            // Header + Streak badge
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.programsAndCalendar,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.amber.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.amber.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.local_fire_department_rounded,
                          color: AppColors.amber, size: 17),
                      const SizedBox(width: 4),
                      Text(
                        '$streak ${s.streak}',
                        style: kTabularStyle.copyWith(
                          color: AppColors.amber,
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Interactive Monthly / Weekly Calendar Card
            GlassCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left_rounded),
                        onPressed: () {
                          setState(() {
                            if (_weeklyView) {
                              _selectedDate =
                                  _selectedDate.subtract(const Duration(days: 7));
                              _focusedMonth = DateTime(
                                  _selectedDate.year, _selectedDate.month);
                            } else {
                              _focusedMonth = DateTime(
                                _focusedMonth.year,
                                _focusedMonth.month - 1,
                              );
                            }
                          });
                        },
                      ),
                      Expanded(
                        child: Text(
                          '${s.monthNames[_focusedMonth.month - 1]} ${_focusedMonth.year}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right_rounded),
                        onPressed: () {
                          setState(() {
                            if (_weeklyView) {
                              _selectedDate =
                                  _selectedDate.add(const Duration(days: 7));
                              _focusedMonth = DateTime(
                                  _selectedDate.year, _selectedDate.month);
                            } else {
                              _focusedMonth = DateTime(
                                _focusedMonth.year,
                                _focusedMonth.month + 1,
                              );
                            }
                          });
                        },
                      ),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => setState(() => _weeklyView = !_weeklyView),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Text(
                            _weeklyView
                                ? (isTr ? 'Aylık' : 'Month')
                                : (isTr ? 'Haftalık' : 'Week'),
                            style: const TextStyle(
                              color: AppColors.crimson,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Weekday headers (Mon..Sun)
                  Row(
                    children: s.weekdayShorts
                        .map(
                          (wd) => Expanded(
                            child: Text(
                              wd,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 8),

                  if (_weeklyView)
                    _buildWeekGrid(logsByDate, scheduledWeekdays)
                  else
                    _buildMonthGrid(logsByDate, scheduledWeekdays),

                  const SizedBox(height: 10),
                  // Legend
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _CalLegend(
                        color: AppColors.emerald,
                        label: s.completedDay,
                        icon: Icons.check_circle_rounded,
                      ),
                      const SizedBox(width: 16),
                      _CalLegend(
                        color: AppColors.crimson,
                        label: s.scheduledDay,
                        icon: Icons.circle,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Selected Day Details Card
            GlassCard(
              padding: const EdgeInsets.all(14),
              accentColor: selectedLogs.isNotEmpty
                  ? AppColors.emerald
                  : (scheduledForSelected != null ? AppColors.crimson : null),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${_selectedDate.day} ${s.monthNames[_selectedDate.month - 1]} ${_selectedDate.year}',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                      const Spacer(),
                      if (selectedLogs.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.emerald.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '✓ ${s.completedDay}',
                            style: const TextStyle(
                              color: AppColors.emerald,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (selectedLogs.isNotEmpty)
                    ...selectedLogs.map(
                      (log) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded,
                                color: AppColors.emerald, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    log.dayName,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${log.totalCompletedSets} ${s.sets} • ${log.totalVolumeKg.toStringAsFixed(0)} kg • ${(log.durationSeconds / 60).round()} ${s.min}${log.prCount > 0 ? ' • ${log.prCount} PR' : ''}',
                                    style: kTabularStyle.copyWith(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (scheduledForSelected != null && activeProgram != null)
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                scheduledForSelected.name(isTr),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                '${scheduledForSelected.exercises.length} ${isTr ? 'hareket planlı' : 'exercises scheduled'}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () {
                            ref
                                .read(activeWorkoutProvider.notifier)
                                .startFromDay(
                                  programId: activeProgram.id,
                                  day: scheduledForSelected,
                                  isTr: isTr,
                                );
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ActiveWorkoutScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: Text(s.start),
                        ),
                      ],
                    )
                  else
                    Text(
                      s.restDayTitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Programs & Templates Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.myPrograms,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    final created =
                        await Navigator.of(context).push<WorkoutProgram>(
                      MaterialPageRoute<WorkoutProgram>(
                        builder: (_) => const ProgramEditorScreen(),
                      ),
                    );
                    if (created != null) {
                      await ref
                          .read(programsProvider.notifier)
                          .upsertProgram(created);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(isTr ? 'Oluştur' : 'Create'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Program Cards
            ...programs.map(
              (program) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ProgramCard(
                  program: program,
                  isTr: isTr,
                  onActivate: () => ref
                      .read(programsProvider.notifier)
                      .setActiveProgram(program.id),
                  onEdit: () async {
                    final updated =
                        await Navigator.of(context).push<WorkoutProgram>(
                      MaterialPageRoute<WorkoutProgram>(
                        builder: (_) => ProgramEditorScreen(existing: program),
                      ),
                    );
                    if (updated != null) {
                      await ref
                          .read(programsProvider.notifier)
                          .upsertProgram(updated);
                    }
                  },
                  onDelete: program.isTemplate
                      ? null
                      : () => ref
                          .read(programsProvider.notifier)
                          .deleteProgram(program.id),
                  onStartDay: (day) {
                    ref.read(activeWorkoutProvider.notifier).startFromDay(
                          programId: program.id,
                          day: day,
                          isTr: isTr,
                        );
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ActiveWorkoutScreen(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekGrid(
    Map<String, List<WorkoutLog>> logsByDate,
    Map<int, WorkoutDay> scheduledWeekdays,
  ) {
    final startOfWeek = _selectedDate.subtract(
      Duration(days: _selectedDate.weekday - 1),
    );
    return Row(
      children: List.generate(7, (i) {
        final d = startOfWeek.add(Duration(days: i));
        return Expanded(
          child: _buildDayCell(d, logsByDate, scheduledWeekdays, inMonth: true),
        );
      }),
    );
  }

  Widget _buildMonthGrid(
    Map<String, List<WorkoutLog>> logsByDate,
    Map<int, WorkoutDay> scheduledWeekdays,
  ) {
    final firstOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final leadingBlanks = firstOfMonth.weekday - 1;
    final daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        childAspectRatio: 1.05,
      ),
      itemCount: totalCells,
      itemBuilder: (_, idx) {
        final dayNum = idx - leadingBlanks + 1;
        if (dayNum < 1 || dayNum > daysInMonth) {
          return const SizedBox.shrink();
        }
        final date = DateTime(_focusedMonth.year, _focusedMonth.month, dayNum);
        return _buildDayCell(date, logsByDate, scheduledWeekdays, inMonth: true);
      },
    );
  }

  Widget _buildDayCell(
    DateTime date,
    Map<String, List<WorkoutLog>> logsByDate,
    Map<int, WorkoutDay> scheduledWeekdays, {
    required bool inMonth,
  }) {
    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    final isSelected = date.year == _selectedDate.year &&
        date.month == _selectedDate.month &&
        date.day == _selectedDate.day;
    final isCompleted = logsByDate.containsKey(_dateKey(date));
    final isScheduled = scheduledWeekdays.containsKey(date.weekday);

    return GestureDetector(
      onTap: () => setState(() => _selectedDate = date),
      child: Container(
        margin: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.crimson.withValues(alpha: 0.24)
              : (isCompleted
                  ? AppColors.emerald.withValues(alpha: 0.14)
                  : Colors.transparent),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: isSelected
                ? AppColors.crimson
                : (isToday
                    ? AppColors.amber.withValues(alpha: 0.7)
                    : Colors.transparent),
            width: isSelected || isToday ? 1.4 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              style: kTabularStyle.copyWith(
                color: inMonth ? AppColors.textPrimary : AppColors.textMuted,
                fontSize: 12.5,
                fontWeight:
                    isToday || isSelected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            if (isCompleted)
              const Icon(Icons.check_circle_rounded,
                  size: 11, color: AppColors.emerald)
            else if (isScheduled)
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: AppColors.crimson,
                  shape: BoxShape.circle,
                ),
              )
            else
              const SizedBox(height: 11),
          ],
        ),
      ),
    );
  }
}

class _CalLegend extends StatelessWidget {
  const _CalLegend({
    required this.color,
    required this.label,
    required this.icon,
  });

  final Color color;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 11),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ProgramCard extends ConsumerStatefulWidget {
  const _ProgramCard({
    required this.program,
    required this.isTr,
    required this.onActivate,
    required this.onEdit,
    required this.onDelete,
    required this.onStartDay,
  });

  final WorkoutProgram program;
  final bool isTr;
  final VoidCallback onActivate;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;
  final ValueChanged<WorkoutDay> onStartDay;

  @override
  ConsumerState<_ProgramCard> createState() => _ProgramCardState();
}

class _ProgramCardState extends ConsumerState<_ProgramCard> {
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _expanded = widget.program.isActive;
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final p = widget.program;

    return GlassCard(
      padding: const EdgeInsets.all(14),
      accentColor: p.isActive ? AppColors.crimson : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: p.isActive
                                  ? AppColors.crimson.withValues(alpha: 0.22)
                                  : AppColors.surfaceElevated,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              p.isActive
                                  ? s.active.toUpperCase()
                                  : (p.isTemplate
                                      ? s.starterTemplate
                                      : s.customSplit),
                              style: TextStyle(
                                color: p.isActive
                                    ? AppColors.crimson
                                    : AppColors.textSecondary,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${p.days.length} ${widget.isTr ? 'gün/hafta' : 'days/wk'}',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        p.name(widget.isTr),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (p.description(widget.isTr).isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          p.description(widget.isTr),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              if (!p.isActive)
                OutlinedButton(
                  onPressed: widget.onActivate,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    side: BorderSide(
                      color: AppColors.crimson.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Text(
                    s.setActive,
                    style: const TextStyle(
                      color: AppColors.crimson,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (!p.isActive) const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: widget.onEdit,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                ),
                icon: const Icon(Icons.edit_rounded, size: 15),
                label: Text(
                  s.edit,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              if (widget.onDelete != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: widget.onDelete,
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 19, color: AppColors.textMuted),
                ),
              ],
            ],
          ),

          if (_expanded) ...[
            const Divider(height: 22),
            ...p.days.map((day) {
              final wdLabel = s.weekdayShorts[(day.weekday - 1).clamp(0, 6)];
              final previewNames = day.exercises
                  .take(3)
                  .map((e) =>
                      ExerciseDatabase.getById(e.exerciseId)?.name(widget.isTr) ??
                      e.exerciseId)
                  .join(' • ');

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: AppColors.charcoal,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.crimson.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        wdLabel,
                        style: const TextStyle(
                          color: AppColors.crimson,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            day.name(widget.isTr),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                            ),
                          ),
                          Text(
                            '${day.exercises.length} ${widget.isTr ? 'hareket' : 'exercises'} • $previewNames',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => widget.onStartDay(day),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.crimson,
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
