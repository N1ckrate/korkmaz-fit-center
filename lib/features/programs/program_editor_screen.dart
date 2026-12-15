import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/theme/app_theme.dart';
import '../../core/data/exercise_database.dart';
import '../../core/models/workout_program.dart';
import '../../core/providers/app_providers.dart';

const _uuid = Uuid();

class ProgramEditorScreen extends ConsumerStatefulWidget {
  const ProgramEditorScreen({super.key, this.existing});

  final WorkoutProgram? existing;

  @override
  ConsumerState<ProgramEditorScreen> createState() =>
      _ProgramEditorScreenState();
}

class _ProgramEditorScreenState extends ConsumerState<ProgramEditorScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late List<WorkoutDay> _days;

  @override
  void initState() {
    super.initState();
    final isTr = ref.read(settingsProvider).isTurkish;
    final ex = widget.existing;
    _nameCtrl = TextEditingController(
      text: ex != null ? ex.name(isTr) : '',
    );
    _descCtrl = TextEditingController(
      text: ex != null ? ex.description(isTr) : '',
    );
    _days = ex != null
        ? List<WorkoutDay>.from(ex.days)
        : [
            WorkoutDay(
              id: _uuid.v4(),
              nameTr: '1. Gün — Üst Vücut',
              nameEn: 'Day 1 — Upper Body',
              weekday: 1,
              exercises: const [
                ProgramExercise(
                  exerciseId: 'bb_bench_press',
                  sets: 4,
                  minReps: 6,
                  maxReps: 10,
                  restSeconds: 120,
                ),
                ProgramExercise(
                  exerciseId: 'lat_pulldown_wide',
                  sets: 4,
                  minReps: 8,
                  maxReps: 12,
                  restSeconds: 90,
                ),
              ],
            ),
          ];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _addDay() {
    final nextWeekday = ((_days.length) % 7) + 1;
    setState(() {
      _days.add(
        WorkoutDay(
          id: _uuid.v4(),
          nameTr: '${_days.length + 1}. Gün',
          nameEn: 'Day ${_days.length + 1}',
          weekday: nextWeekday,
          exercises: const [],
        ),
      );
    });
  }

  Future<void> _pickExerciseForDay(int dayIndex) async {
    final s = ref.read(stringsProvider);
    final isTr = s.isTr;
    String query = '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.charcoal,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final results = ExerciseDatabase.filter(query: query);
          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.78,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              child: Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      hintText: s.searchExercises,
                      prefixIcon: const Icon(Icons.search_rounded),
                    ),
                    onChanged: (v) => setModalState(() => query = v),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView.separated(
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final ex = results[i];
                        return ListTile(
                          tileColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          leading: Icon(ex.equipment.icon,
                              color: AppColors.crimson),
                          title: Text(ex.name(isTr),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            '${ex.equipment.label(isTr)} • ${ex.primaryMuscles.map((m) => m.label(isTr)).join(', ')}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: const Icon(Icons.add_circle_rounded,
                              color: AppColors.emerald),
                          onTap: () {
                            setState(() {
                              final d = _days[dayIndex];
                              _days[dayIndex] = d.copyWith(
                                exercises: [
                                  ...d.exercises,
                                  ProgramExercise(
                                    exerciseId: ex.id,
                                    sets: 3,
                                    minReps: 8,
                                    maxReps: 12,
                                    restSeconds: 90,
                                  ),
                                ],
                              );
                            });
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

  Future<void> _editExercisePrescription(int dayIdx, int exIdx) async {
    final s = ref.read(stringsProvider);
    final current = _days[dayIdx].exercises[exIdx];
    int sets = current.sets;
    int minReps = current.minReps;
    int maxReps = current.maxReps;
    int rest = current.restSeconds;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: Text(
            ExerciseDatabase.getById(current.exerciseId)?.name(s.isTr) ??
                current.exerciseId,
            style: const TextStyle(fontSize: 16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StepperRow(
                label: s.sets,
                value: '$sets',
                onDec: () => setDialog(() => sets = (sets - 1).clamp(1, 12)),
                onInc: () => setDialog(() => sets = (sets + 1).clamp(1, 12)),
              ),
              _StepperRow(
                label: s.isTr ? 'Min Tekrar' : 'Min Reps',
                value: '$minReps',
                onDec: () => setDialog(() {
                  minReps = (minReps - 1).clamp(1, 30);
                  if (maxReps < minReps) maxReps = minReps;
                }),
                onInc: () => setDialog(() {
                  minReps = (minReps + 1).clamp(1, 30);
                  if (maxReps < minReps) maxReps = minReps;
                }),
              ),
              _StepperRow(
                label: s.isTr ? 'Maks Tekrar' : 'Max Reps',
                value: '$maxReps',
                onDec: () =>
                    setDialog(() => maxReps = (maxReps - 1).clamp(minReps, 50)),
                onInc: () =>
                    setDialog(() => maxReps = (maxReps + 1).clamp(minReps, 50)),
              ),
              _StepperRow(
                label: '${s.rest} (${s.sec})',
                value: '${rest}s',
                onDec: () =>
                    setDialog(() => rest = (rest - 15).clamp(30, 300)),
                onInc: () =>
                    setDialog(() => rest = (rest + 15).clamp(30, 300)),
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
                setState(() {
                  final list =
                      List<ProgramExercise>.from(_days[dayIdx].exercises);
                  list[exIdx] = current.copyWith(
                    sets: sets,
                    minReps: minReps,
                    maxReps: maxReps,
                    restSeconds: rest,
                  );
                  _days[dayIdx] = _days[dayIdx].copyWith(exercises: list);
                });
                Navigator.of(ctx).pop();
              },
              child: Text(s.save),
            ),
          ],
        ),
      ),
    );
  }

  void _saveProgram() {
    final s = ref.read(stringsProvider);
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            s.isTr ? 'Lütfen program adı girin.' : 'Please enter a program name.',
          ),
        ),
      );
      return;
    }

    final ex = widget.existing;
    final result = WorkoutProgram(
      id: ex?.id ?? _uuid.v4(),
      nameTr: name,
      nameEn: name,
      descriptionTr: _descCtrl.text.trim(),
      descriptionEn: _descCtrl.text.trim(),
      days: _days,
      isTemplate: false,
      isActive: ex?.isActive ?? false,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isTr = s.isTr;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.programEditor),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton(
              onPressed: _saveProgram,
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: Text(s.save),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 60),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(
              labelText: s.programName,
              hintText: isTr
                  ? 'Örn: 4 Günlük Güç & Hipertrofi'
                  : 'e.g., 4-Day Power Hypertrophy',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _descCtrl,
            decoration: InputDecoration(
              labelText: s.programDescription,
            ),
          ),
          const SizedBox(height: 18),

          ..._days.asMap().entries.map((entry) {
            final dayIdx = entry.key;
            final day = entry.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: day.name(isTr),
                            decoration: InputDecoration(
                              labelText: s.dayName,
                              isDense: true,
                            ),
                            onChanged: (v) {
                              _days[dayIdx] = day.copyWith(
                                nameTr: v,
                                nameEn: v,
                              );
                            },
                          ),
                        ),
                        if (_days.length > 1) ...[
                          const SizedBox(width: 6),
                          IconButton(
                            onPressed: () =>
                                setState(() => _days.removeAt(dayIdx)),
                            icon: const Icon(Icons.delete_outline_rounded,
                                color: AppColors.crimson),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Weekday picker
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: List.generate(7, (wdIdx) {
                        final wd = wdIdx + 1;
                        final sel = day.weekday == wd;
                        return ChoiceChip(
                          label: Text(s.weekdayShorts[wdIdx]),
                          selected: sel,
                          selectedColor:
                              AppColors.crimson.withValues(alpha: 0.25),
                          onSelected: (_) {
                            setState(() {
                              _days[dayIdx] = day.copyWith(weekday: wd);
                            });
                          },
                        );
                      }),
                    ),
                    const SizedBox(height: 12),

                    // Exercises inside this day
                    ...day.exercises.asMap().entries.map((exEntry) {
                      final exIdx = exEntry.key;
                      final pe = exEntry.value;
                      final exInfo = ExerciseDatabase.getById(pe.exerciseId);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.charcoal,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    exInfo?.name(isTr) ?? pe.exerciseId,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  Text(
                                    '${pe.sets} ${s.sets} × ${pe.repRangeLabel} ${s.reps} • ${pe.restSeconds}s ${s.rest}',
                                    style: kTabularStyle.copyWith(
                                      color: AppColors.amber,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.tune_rounded,
                                  size: 18, color: AppColors.textSecondary),
                              onPressed: () =>
                                  _editExercisePrescription(dayIdx, exIdx),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded,
                                  size: 18, color: AppColors.textMuted),
                              onPressed: () {
                                setState(() {
                                  final list = List<ProgramExercise>.from(
                                      day.exercises)
                                    ..removeAt(exIdx);
                                  _days[dayIdx] = day.copyWith(exercises: list);
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 6),
                    TextButton.icon(
                      onPressed: () => _pickExerciseForDay(dayIdx),
                      icon: const Icon(Icons.add_circle_outline_rounded,
                          color: AppColors.crimson, size: 18),
                      label: Text(
                        s.addExercise,
                        style: const TextStyle(
                          color: AppColors.crimson,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          OutlinedButton.icon(
            onPressed: _addDay,
            icon: const Icon(Icons.add_rounded),
            label: Text(s.addWorkoutDay),
          ),
        ],
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.onDec,
    required this.onInc,
  });

  final String label;
  final String value;
  final VoidCallback onDec;
  final VoidCallback onInc;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ),
          IconButton(
            onPressed: onDec,
            icon: const Icon(Icons.remove_circle_outline_rounded,
                color: AppColors.crimson),
          ),
          SizedBox(
            width: 48,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: kTabularStyle.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
          IconButton(
            onPressed: onInc,
            icon: const Icon(Icons.add_circle_outline_rounded,
                color: AppColors.emerald),
          ),
        ],
      ),
    );
  }
}
