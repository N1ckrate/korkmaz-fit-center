import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/fitness_calculator.dart';

Future<void> showPlateCalculatorSheet(
  BuildContext context, {
  double initialWeight = 80.0,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.charcoal,
    builder: (_) => PlateCalculatorSheet(initialWeight: initialWeight),
  );
}

class PlateCalculatorSheet extends ConsumerStatefulWidget {
  const PlateCalculatorSheet({super.key, this.initialWeight = 80.0});

  final double initialWeight;

  @override
  ConsumerState<PlateCalculatorSheet> createState() =>
      _PlateCalculatorSheetState();
}

class _PlateCalculatorSheetState extends ConsumerState<PlateCalculatorSheet> {
  late double _targetWeight;
  late double _barWeight;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _targetWeight = widget.initialWeight.clamp(20.0, 320.0);
    _barWeight = ref.read(settingsProvider).barbellWeightKg;
    _controller = TextEditingController(
      text: _formatWeight(_targetWeight),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatWeight(double w) =>
      w == w.roundToDouble() ? w.toInt().toString() : w.toStringAsFixed(2);

  void _setTarget(double val) {
    final clamped = val.clamp(_barWeight, 350.0);
    setState(() {
      _targetWeight = clamped;
      _controller.text = _formatWeight(clamped);
    });
  }

  Color _plateColor(double plateKg) {
    if (plateKg >= 25) return AppColors.crimson;
    if (plateKg >= 20) return const Color(0xFF0A84FF);
    if (plateKg >= 15) return AppColors.amber;
    if (plateKg >= 10) return AppColors.emerald;
    if (plateKg >= 5) return const Color(0xFFE5E9F0);
    if (plateKg >= 2.5) return const Color(0xFF4A5164);
    return const Color(0xFF7B8499);
  }

  double _plateHeight(double plateKg) {
    if (plateKg >= 25) return 94;
    if (plateKg >= 20) return 90;
    if (plateKg >= 15) return 80;
    if (plateKg >= 10) return 70;
    if (plateKg >= 5) return 56;
    if (plateKg >= 2.5) return 44;
    return 34;
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isTr = s.isTr;
    final result = FitnessCalculator.calculateBarbellPlates(
      targetWeightKg: _targetWeight,
      barWeightKg: _barWeight,
    );

    // Group counts for readable summary (e.g. 2x 20 kg)
    final Map<double, int> counts = {};
    for (final p in result.platesPerSide) {
      counts[p] = (counts[p] ?? 0) + 1;
    }

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.fitness_center_rounded,
                    color: AppColors.crimson),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    s.plateCalcTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Bar selector (20kg Olympic / 15kg / 10kg)
            Row(
              children: [
                Text(
                  '${s.barWeight}:',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 10),
                ...[20.0, 15.0, 10.0].map((bw) {
                  final sel = _barWeight == bw;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('${bw.toInt()} kg'),
                      selected: sel,
                      selectedColor: AppColors.crimson.withValues(alpha: 0.25),
                      onSelected: (_) {
                        setState(() {
                          _barWeight = bw;
                          if (_targetWeight < bw) _targetWeight = bw;
                        });
                        ref.read(settingsProvider.notifier).update(
                              ref
                                  .read(settingsProvider)
                                  .copyWith(barbellWeightKg: bw),
                            );
                      },
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 14),

            // Weight input & +/- quick adjusters
            Row(
              children: [
                _QuickDeltaButton(
                  label: '-10',
                  onTap: () => _setTarget(_targetWeight - 10),
                ),
                const SizedBox(width: 6),
                _QuickDeltaButton(
                  label: '-2.5',
                  onTap: () => _setTarget(_targetWeight - 2.5),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    textAlign: TextAlign.center,
                    style: kTabularStyle.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      suffixText: 'kg',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    onChanged: (v) {
                      final parsed =
                          double.tryParse(v.replaceAll(',', '.'));
                      if (parsed != null && parsed >= _barWeight && parsed <= 400) {
                        setState(() => _targetWeight = parsed);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                _QuickDeltaButton(
                  label: '+2.5',
                  onTap: () => _setTarget(_targetWeight + 2.5),
                ),
                const SizedBox(width: 6),
                _QuickDeltaButton(
                  label: '+10',
                  onTap: () => _setTarget(_targetWeight + 10),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Visual Barbell Diagram
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
              accentColor: AppColors.crimson,
              child: Column(
                children: [
                  SizedBox(
                    height: 112,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Left collar & sleeve
                        Container(
                          width: 24,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppColors.textMuted,
                            borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(4),
                            ),
                          ),
                        ),
                        // Left plates (outer -> inner)
                        ...result.platesPerSide.reversed.map(
                          (p) => _PlateBarBlock(
                            weightKg: p,
                            color: _plateColor(p),
                            height: _plateHeight(p),
                          ),
                        ),
                        // Bar center shaft
                        Expanded(
                          child: Container(
                            height: 10,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xFF8B95A8),
                                  Color(0xFFD5DCE8),
                                  Color(0xFF8B95A8),
                                ],
                              ),
                            ),
                            child: Text(
                              '${_barWeight.toInt()} kg',
                              style: const TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                        // Right plates (inner -> outer)
                        ...result.platesPerSide.map(
                          (p) => _PlateBarBlock(
                            weightKg: p,
                            color: _plateColor(p),
                            height: _plateHeight(p),
                          ),
                        ),
                        Container(
                          width: 24,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppColors.textMuted,
                            borderRadius: const BorderRadius.horizontal(
                              right: Radius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${isTr ? 'Toplam Yüklenen' : 'Total Loaded'}: ${_formatWeight(result.achievedWeightKg)} kg (${_formatWeight(result.perSideWeightKg)} kg / ${isTr ? 'taraf' : 'side'})',
                    style: kTabularStyle.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  if (result.remainderKg > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      isTr
                          ? 'Not: En yakın standart plaka kombinasyonu (${_formatWeight(result.remainderKg)} kg fark).'
                          : 'Closest standard plate match (${_formatWeight(result.remainderKg)} kg diff).',
                      style: const TextStyle(
                        color: AppColors.amber,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Per-side breakdown chips
            Text(
              s.perSide,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            if (counts.isEmpty)
              Text(
                s.emptyBarOnly,
                style: const TextStyle(color: AppColors.textMuted),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: counts.entries.map((e) {
                  final col = _plateColor(e.key);
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: col.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: col.withValues(alpha: 0.6)),
                    ),
                    child: Text(
                      '${e.value}× ${_formatWeight(e.key)} kg',
                      style: kTabularStyle.copyWith(
                        color: e.key == 5 ? AppColors.textPrimary : col,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlateBarBlock extends StatelessWidget {
  const _PlateBarBlock({
    required this.weightKg,
    required this.color,
    required this.height,
  });

  final double weightKg;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final width = weightKg >= 20 ? 15.0 : (weightKg >= 10 ? 12.0 : 9.0);
    return Container(
      width: width,
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3.5),
        border: Border.all(color: Colors.black38, width: 0.8),
      ),
    );
  }
}

class _QuickDeltaButton extends StatelessWidget {
  const _QuickDeltaButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Text(
          label,
          style: kTabularStyle.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }
}
