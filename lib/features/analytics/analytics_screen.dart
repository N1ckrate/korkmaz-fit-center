import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/theme/app_theme.dart';
import '../../core/data/exercise_database.dart';
import '../../core/models/body_measurement.dart';
import '../../core/models/workout_log.dart';
import '../../core/providers/app_providers.dart';

const _uuid = Uuid();

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String? _selectedExerciseId;
  bool _showVolumeMode = false;
  String _selectedMetricKey = 'weight'; // weight, chest, waist, arms, thighs

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      s.analyticsTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: AppColors.crimson,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: AppColors.textSecondary,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
                tabs: [
                  Tab(text: s.overloadTab),
                  Tab(text: s.measurementsTab),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildOverloadTab(),
                  _buildMeasurementsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverloadTab() {
    final s = ref.watch(stringsProvider);
    final isTr = s.isTr;
    final logs = ref.watch(workoutLogsProvider);

    if (logs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.show_chart_rounded,
                  size: 56, color: AppColors.textMuted),
              const SizedBox(height: 14),
              Text(
                s.noWorkoutDataYet,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  await seedSampleData(ref);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.demoLoaded)),
                    );
                  }
                },
                icon: const Icon(Icons.auto_graph_rounded),
                label: Text(s.loadDemoData),
              ),
            ],
          ),
        ),
      );
    }

    // Collect all logged exercise IDs and personal records
    final loggedIds = <String>{};
    final prBest1RM = <String, double>{};
    final prBestSetLabel = <String, String>{};

    for (final log in logs) {
      for (final ex in log.exercises) {
        if (ex.completedSetsCount == 0) continue;
        loggedIds.add(ex.exerciseId);
        for (final set in ex.sets) {
          if (!set.completed || set.isWarmup) continue;
          final e1rm = set.estimated1RM;
          if (e1rm > (prBest1RM[ex.exerciseId] ?? 0)) {
            prBest1RM[ex.exerciseId] = e1rm;
            prBestSetLabel[ex.exerciseId] =
                '${set.weightKg.toStringAsFixed(set.weightKg == set.weightKg.roundToDouble() ? 0 : 1)} kg × ${set.reps}';
          }
        }
      }
    }

    final orderedIds = loggedIds.toList();
    final activeExId = (_selectedExerciseId != null &&
            orderedIds.contains(_selectedExerciseId))
        ? _selectedExerciseId!
        : (orderedIds.isNotEmpty ? orderedIds.first : 'bb_bench_press');

    // Build chronological points for activeExId
    final chronologicalLogs = List<WorkoutLog>.from(logs)
      ..sort((a, b) => a.date.compareTo(b.date));
    final points = <({DateTime date, double e1rm, double volume})>[];
    for (final log in chronologicalLogs) {
      for (final ex in log.exercises) {
        if (ex.exerciseId == activeExId && ex.completedSetsCount > 0) {
          points.add((
            date: log.date,
            e1rm: ex.bestEstimated1RM,
            volume: ex.totalVolumeKg,
          ));
        }
      }
    }

    final spots = <FlSpot>[
      for (int i = 0; i < points.length; i++)
        FlSpot(
          i.toDouble(),
          _showVolumeMode ? points[i].volume : points[i].e1rm,
        ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
      children: [
        // Exercise selector
        GlassCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: activeExId,
                      dropdownColor: AppColors.surfaceElevated,
                      decoration: InputDecoration(
                        labelText: s.selectExercise,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: orderedIds.map((id) {
                        final name =
                            ExerciseDatabase.getById(id)?.name(isTr) ?? id;
                        return DropdownMenuItem(
                          value: id,
                          child: Text(
                            name,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) =>
                          setState(() => _selectedExerciseId = val),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ChoiceChip(
                    label: Text(s.estimated1Rm),
                    selected: !_showVolumeMode,
                    selectedColor: AppColors.crimson.withValues(alpha: 0.25),
                    onSelected: (_) => setState(() => _showVolumeMode = false),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('${s.volume} (kg)'),
                    selected: _showVolumeMode,
                    selectedColor: AppColors.amber.withValues(alpha: 0.25),
                    onSelected: (_) => setState(() => _showVolumeMode = true),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 210,
                child: spots.isEmpty
                    ? Center(
                        child: Text(
                          isTr ? 'Veri yok' : 'No data',
                          style: const TextStyle(color: AppColors.textMuted),
                        ),
                      )
                    : _StyledLineChart(
                        spots: spots,
                        dates: points.map((p) => p.date).toList(),
                        color: _showVolumeMode
                            ? AppColors.amber
                            : AppColors.crimson,
                        unit: 'kg',
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Personal Records Wall
        Row(
          children: [
            const Icon(Icons.emoji_events_rounded,
                color: AppColors.amber, size: 20),
            const SizedBox(width: 8),
            Text(
              s.personalRecords,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...prBest1RM.entries.map((entry) {
          final exName =
              ExerciseDatabase.getById(entry.key)?.name(isTr) ?? entry.key;
          final setStr = prBestSetLabel[entry.key] ?? '';
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              borderRadius: 15,
              onTap: () => setState(() => _selectedExerciseId = entry.key),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.amber.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.emoji_events_rounded,
                        color: AppColors.amber, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exName,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${isTr ? 'En iyi set' : 'Best set'}: $setStr',
                          style: kTabularStyle.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${entry.value.toStringAsFixed(1)} kg',
                        style: kTabularStyle.copyWith(
                          color: AppColors.amber,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const Text(
                        'e1RM',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMeasurementsTab() {
    final s = ref.watch(stringsProvider);
    final isTr = s.isTr;
    final items = ref.watch(measurementsProvider);

    final metricDefs = <({String key, String label, String unit, Color color})>[
      (key: 'weight', label: s.bodyWeight, unit: 'kg', color: AppColors.crimson),
      (key: 'chest', label: s.chest, unit: 'cm', color: AppColors.amber),
      (key: 'waist', label: s.waist, unit: 'cm', color: AppColors.cyan),
      (key: 'arms', label: s.arms, unit: 'cm', color: AppColors.emerald),
      (key: 'thighs', label: s.thighs, unit: 'cm', color: AppColors.violet),
    ];

    final currentMetric = metricDefs.firstWhere(
      (m) => m.key == _selectedMetricKey,
      orElse: () => metricDefs.first,
    );

    final chrono = List<BodyMeasurement>.from(items)
      ..sort((a, b) => a.date.compareTo(b.date));

    double? extractValue(BodyMeasurement m, String key) {
      switch (key) {
        case 'weight':
          return m.weightKg;
        case 'chest':
          return m.chestCm;
        case 'waist':
          return m.waistCm;
        case 'arms':
          return m.armsCm;
        case 'thighs':
          return m.thighsCm;
        default:
          return m.weightKg;
      }
    }

    final validEntries = <({DateTime date, double val})>[];
    for (final m in chrono) {
      final v = extractValue(m, currentMetric.key);
      if (v != null && v > 0) {
        validEntries.add((date: m.date, val: v));
      }
    }

    final spots = [
      for (int i = 0; i < validEntries.length; i++)
        FlSpot(i.toDouble(), validEntries[i].val),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isTr ? 'Vücut Değişim Grafiği' : 'Body Trend Chart',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddMeasurementDialog(context),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(s.addMeasurement),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Metric chips
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: metricDefs.map((m) {
              final sel = _selectedMetricKey == m.key;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(m.label),
                  selected: sel,
                  selectedColor: m.color.withValues(alpha: 0.25),
                  onSelected: (_) => setState(() => _selectedMetricKey = m.key),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),

        GlassCard(
          padding: const EdgeInsets.all(14),
          child: SizedBox(
            height: 210,
            child: spots.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        s.noMeasurementsYet,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                : _StyledLineChart(
                    spots: spots,
                    dates: validEntries.map((e) => e.date).toList(),
                    color: currentMetric.color,
                    unit: currentMetric.unit,
                  ),
          ),
        ),
        const SizedBox(height: 16),

        ...items.map((m) {
          final dateStr =
              '${m.date.day.toString().padLeft(2, '0')}.${m.date.month.toString().padLeft(2, '0')}.${m.date.year}';
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        dateStr,
                        style: kTabularStyle.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${m.weightKg.toStringAsFixed(1)} kg',
                        style: kTabularStyle.copyWith(
                          color: AppColors.crimson,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => ref
                            .read(measurementsProvider.notifier)
                            .remove(m.id),
                        child: const Icon(Icons.delete_outline_rounded,
                            size: 18, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      if (m.chestCm != null)
                        _MeasBadge(label: s.chest, val: '${m.chestCm} cm'),
                      if (m.waistCm != null)
                        _MeasBadge(label: s.waist, val: '${m.waistCm} cm'),
                      if (m.armsCm != null)
                        _MeasBadge(label: s.arms, val: '${m.armsCm} cm'),
                      if (m.thighsCm != null)
                        _MeasBadge(label: s.thighs, val: '${m.thighsCm} cm'),
                      if (m.bodyFatPercent != null)
                        _MeasBadge(
                            label: s.bodyFat, val: '%${m.bodyFatPercent}'),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _showAddMeasurementDialog(BuildContext context) async {
    final s = ref.read(stringsProvider);
    final profile = ref.read(profileProvider);
    final weightCtrl =
        TextEditingController(text: profile.weightKg.toStringAsFixed(1));
    final chestCtrl = TextEditingController();
    final waistCtrl = TextEditingController();
    final armsCtrl = TextEditingController();
    final thighsCtrl = TextEditingController();
    final bfCtrl = TextEditingController();

    double? parse(String raw) => double.tryParse(raw.trim().replaceAll(',', '.'));

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.addMeasurement),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: weightCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: s.bodyWeight),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: chestCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: '${s.chest} (cm)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: waistCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: '${s.waist} (cm)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: armsCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: '${s.arms} (cm)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: thighsCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration:
                          InputDecoration(labelText: '${s.thighs} (cm)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bfCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: s.bodyFat),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final w = parse(weightCtrl.text);
              if (w != null && w > 20) {
                ref.read(measurementsProvider.notifier).add(
                      BodyMeasurement(
                        id: _uuid.v4(),
                        date: DateTime.now(),
                        weightKg: w,
                        chestCm: parse(chestCtrl.text),
                        waistCm: parse(waistCtrl.text),
                        armsCm: parse(armsCtrl.text),
                        thighsCm: parse(thighsCtrl.text),
                        bodyFatPercent: parse(bfCtrl.text),
                      ),
                    );
                // Keep profile weight synced with latest log
                ref
                    .read(profileProvider.notifier)
                    .update(profile.copyWith(weightKg: w));
              }
              Navigator.of(ctx).pop();
            },
            child: Text(s.save),
          ),
        ],
      ),
    );

    weightCtrl.dispose();
    chestCtrl.dispose();
    waistCtrl.dispose();
    armsCtrl.dispose();
    thighsCtrl.dispose();
    bfCtrl.dispose();
  }
}

class _MeasBadge extends StatelessWidget {
  const _MeasBadge({required this.label, required this.val});
  final String label;
  final String val;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.charcoal,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $val',
        style: kTabularStyle.copyWith(
          color: AppColors.textSecondary,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StyledLineChart extends StatelessWidget {
  const _StyledLineChart({
    required this.spots,
    required this.dates,
    required this.color,
    required this.unit,
  });

  final List<FlSpot> spots;
  final List<DateTime> dates;
  final Color color;
  final String unit;

  @override
  Widget build(BuildContext context) {
    double minY = spots.first.y;
    double maxY = spots.first.y;
    for (final s in spots) {
      if (s.y < minY) minY = s.y;
      if (s.y > maxY) maxY = s.y;
    }
    final rawSpan = (maxY - minY).abs();
    final step = rawSpan <= 10
        ? 2.0
        : (rawSpan <= 40 ? 5.0 : (rawSpan <= 120 ? 20.0 : 50.0));
    final chartMinY = ((minY - step) / step).floorToDouble() * step;
    final chartMaxY = ((maxY + step) / step).ceilToDouble() * step;
    final clampedMinY = chartMinY < 0 ? 0.0 : chartMinY;

    return Padding(
      padding: const EdgeInsets.only(right: 16, top: 6),
      child: LineChart(
        LineChartData(
          minY: clampedMinY,
          maxY: chartMaxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: step,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.borderSubtle,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 44,
                interval: step,
                getTitlesWidget: (v, meta) {
                  if (v == meta.max || v == meta.min) {
                    return Text(
                      v.toStringAsFixed(0),
                      style: kTabularStyle.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                      ),
                    );
                  }
                  return Text(
                    v.toStringAsFixed(0),
                    style: kTabularStyle.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval:
                    spots.length > 5 ? (spots.length / 4).ceilToDouble() : 1,
                getTitlesWidget: (v, _) {
                  final idx = v.round();
                  if (idx < 0 || idx >= dates.length) {
                    return const SizedBox.shrink();
                  }
                  final d = dates[idx];
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${d.day}/${d.month}',
                      style: kTabularStyle.copyWith(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => AppColors.surfaceElevated,
              getTooltipItems: (touchedSpots) => touchedSpots
                  .map(
                    (t) => LineTooltipItem(
                      '${t.y.toStringAsFixed(1)} $unit',
                      TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: spots.length > 2,
              color: color,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                  radius: 4.5,
                  color: color,
                  strokeWidth: 2,
                  strokeColor: AppColors.obsidian,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    color.withValues(alpha: 0.30),
                    color.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
