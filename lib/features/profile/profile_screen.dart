import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../core/models/user_profile.dart';
import '../../core/providers/app_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _ageCtrl;
  late TextEditingController _bfCtrl;

  @override
  void initState() {
    super.initState();
    final p = ref.read(profileProvider);
    _nameCtrl = TextEditingController(text: p.name);
    _heightCtrl = TextEditingController(text: p.heightCm.toStringAsFixed(0));
    _weightCtrl = TextEditingController(text: p.weightKg.toStringAsFixed(1));
    _ageCtrl = TextEditingController(text: p.age.toString());
    _bfCtrl = TextEditingController(
      text: p.bodyFatPercent != null ? p.bodyFatPercent!.toStringAsFixed(1) : '',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _ageCtrl.dispose();
    _bfCtrl.dispose();
    super.dispose();
  }

  void _syncNumericFields() {
    final p = ref.read(profileProvider);
    final h = double.tryParse(_heightCtrl.text.replaceAll(',', '.'));
    final w = double.tryParse(_weightCtrl.text.replaceAll(',', '.'));
    final a = int.tryParse(_ageCtrl.text);
    final bfRaw = _bfCtrl.text.trim();
    final bf = bfRaw.isEmpty ? null : double.tryParse(bfRaw.replaceAll(',', '.'));

    ref.read(profileProvider.notifier).update(
          p.copyWith(
            name: _nameCtrl.text.trim().isEmpty ? p.name : _nameCtrl.text.trim(),
            heightCm: h != null && h >= 100 && h <= 240 ? h : p.heightCm,
            weightKg: w != null && w >= 30 && w <= 250 ? w : p.weightKg,
            age: a != null && a >= 12 && a <= 99 ? a : p.age,
            bodyFatPercent: bf,
            clearBodyFat: bfRaw.isEmpty,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isTr = s.isTr;
    final profile = ref.watch(profileProvider);
    final settings = ref.watch(settingsProvider);
    final metrics = ref.watch(nutritionMetricsProvider);
    final rec = ref.watch(smartRecommendationProvider);

    final totalMacroKcal =
        (metrics.proteinGrams * 4) + (metrics.carbsGrams * 4) + (metrics.fatGrams * 9);
    final pPct = totalMacroKcal > 0 ? (metrics.proteinGrams * 4 / totalMacroKcal) : 0.3;
    final cPct = totalMacroKcal > 0 ? (metrics.carbsGrams * 4 / totalMacroKcal) : 0.45;
    final fPct = totalMacroKcal > 0 ? (metrics.fatGrams * 9 / totalMacroKcal) : 0.25;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 115),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.profileTitle,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                // Instant TR / EN Switch Pill
                InkWell(
                  onTap: () => ref.read(settingsProvider.notifier).toggleLanguage(),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceElevated,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.crimson.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      isTr ? 'TR / EN' : 'EN / TR',
                      style: const TextStyle(
                        color: AppColors.crimson,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // BMI / BMR / TDEE / Daily Calories & Macro Dashboard
            GlassCard(
              accentColor: AppColors.crimson,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.dailyTargets,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${metrics.calorieTarget.round()}',
                              style: kTabularStyle.copyWith(
                                color: AppColors.textPrimary,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'kcal / ${isTr ? 'gün' : 'day'} • ${profile.goal.label(isTr)}',
                              style: const TextStyle(
                                color: AppColors.crimson,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.charcoal,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'BMI ${metrics.bmi.toStringAsFixed(1)}',
                              style: kTabularStyle.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              metrics.bmiCategory(isTr),
                              style: const TextStyle(
                                color: AppColors.emerald,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // BMR & TDEE strip
                  Row(
                    children: [
                      Expanded(
                        child: _KpiTile(
                          label: 'BMR (Mifflin-St Jeor)',
                          value: '${metrics.bmr.round()} kcal',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _KpiTile(
                          label: 'TDEE',
                          value: '${metrics.tdee.round()} kcal',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Multi-segment macro bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 10,
                      child: Row(
                        children: [
                          Expanded(
                            flex: (pPct * 100).round().clamp(1, 100),
                            child: Container(color: AppColors.crimson),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            flex: (cPct * 100).round().clamp(1, 100),
                            child: Container(color: AppColors.amber),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            flex: (fPct * 100).round().clamp(1, 100),
                            child: Container(color: AppColors.cyan),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Macro breakdown boxes
                  Row(
                    children: [
                      Expanded(
                        child: _MacroBox(
                          label: s.protein,
                          grams: metrics.proteinGrams,
                          color: AppColors.crimson,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MacroBox(
                          label: s.carbs,
                          grams: metrics.carbsGrams,
                          color: AppColors.amber,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _MacroBox(
                          label: s.fats,
                          grams: metrics.fatGrams,
                          color: AppColors.cyan,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // SMART PERSONALIZED RECOMMENDATION ENGINE
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome_rounded,
                          color: AppColors.amber, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.smartRecommendations,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _RecHighlight(
                    label: isTr ? 'Önerilen Bölünme' : 'Suggested Split',
                    value: rec.suggestedSplit(isTr),
                    color: AppColors.crimson,
                  ),
                  const SizedBox(height: 8),
                  _RecHighlight(
                    label: isTr ? 'Haftalık Hacim' : 'Weekly Volume',
                    value: rec.weeklySetsRange(isTr),
                    color: AppColors.amber,
                  ),
                  const SizedBox(height: 8),
                  _RecHighlight(
                    label: isTr ? 'Tekrar & Yoğunluk' : 'Rep Range Focus',
                    value: rec.repRangeFocus(isTr),
                    color: AppColors.emerald,
                  ),
                  const Divider(height: 22),
                  Text(
                    s.trainingPlanTips,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...rec.trainingTips(isTr).map((t) => _BulletLine(text: t)),
                  const SizedBox(height: 12),
                  Text(
                    s.nutritionTips,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...rec.nutritionTips(isTr).map((t) => _BulletLine(text: t)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Personal Metrics Editor Form
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.athleteMetrics,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(labelText: s.nameLabel),
                    onChanged: (_) => _syncNumericFields(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _heightCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: s.heightLabel),
                          onChanged: (_) => _syncNumericFields(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _weightCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(labelText: s.weightLabel),
                          onChanged: (_) => _syncNumericFields(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ageCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: s.ageLabel),
                          onChanged: (_) => _syncNumericFields(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _bfCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration:
                              InputDecoration(labelText: s.bodyFatOptional),
                          onChanged: (_) => _syncNumericFields(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Sex
                  Text(
                    s.sexLabel,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: BiologicalSex.values.map((sex) {
                      final sel = profile.sex == sex;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: sex == BiologicalSex.male ? 8 : 0,
                          ),
                          child: ChoiceChip(
                            label: Center(child: Text(sex.label(isTr))),
                            selected: sel,
                            selectedColor:
                                AppColors.crimson.withValues(alpha: 0.25),
                            onSelected: (_) => ref
                                .read(profileProvider.notifier)
                                .update(profile.copyWith(sex: sex)),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Goal
                  Text(
                    s.goalLabel,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: FitnessGoal.values.map((g) {
                      return ChoiceChip(
                        label: Text(g.label(isTr)),
                        selected: profile.goal == g,
                        selectedColor:
                            AppColors.crimson.withValues(alpha: 0.25),
                        onSelected: (_) => ref
                            .read(profileProvider.notifier)
                            .update(profile.copyWith(goal: g)),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Experience
                  Text(
                    s.experienceLabel,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ExperienceLevel.values.map((lvl) {
                      return ChoiceChip(
                        label: Text(lvl.label(isTr)),
                        selected: profile.experience == lvl,
                        selectedColor: AppColors.amber.withValues(alpha: 0.25),
                        onSelected: (_) => ref
                            .read(profileProvider.notifier)
                            .update(profile.copyWith(experience: lvl)),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Training Frequency Slider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.frequencyLabel,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${profile.trainingDaysPerWeek} ${isTr ? 'gün / hafta' : 'days / week'}',
                        style: kTabularStyle.copyWith(
                          color: AppColors.crimson,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: profile.trainingDaysPerWeek.toDouble(),
                    min: 1,
                    max: 7,
                    divisions: 6,
                    activeColor: AppColors.crimson,
                    onChanged: (v) => ref
                        .read(profileProvider.notifier)
                        .update(profile.copyWith(trainingDaysPerWeek: v.round())),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Settings & Offline JSON Backup Export/Import
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.settingsAndBackup,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.language_rounded,
                        color: AppColors.crimson),
                    title: Text(s.language),
                    subtitle: Text(isTr ? 'Türkçe (Varsayılan)' : 'English'),
                    trailing: Switch(
                      value: !isTr,
                      activeThumbColor: AppColors.crimson,
                      onChanged: (_) =>
                          ref.read(settingsProvider.notifier).toggleLanguage(),
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.vibration_rounded,
                        color: AppColors.amber),
                    title: Text(s.hapticFeedback),
                    value: settings.hapticsEnabled,
                    activeThumbColor: AppColors.crimson,
                    onChanged: (v) => ref.read(settingsProvider.notifier).update(
                          settings.copyWith(
                            hapticsEnabled: v,
                            soundEnabled: v,
                          ),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '${s.defaultRestTime}:',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 8),
                      ...[60, 90, 120, 150].map((sec) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text('${sec}s'),
                            selected: settings.defaultRestSeconds == sec,
                            selectedColor:
                                AppColors.crimson.withValues(alpha: 0.25),
                            onSelected: (_) => ref
                                .read(settingsProvider.notifier)
                                .update(
                                  settings.copyWith(defaultRestSeconds: sec),
                                ),
                          ),
                        );
                      }),
                    ],
                  ),
                  const Divider(height: 24),

                  // JSON Export & Import Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _exportBackup(context),
                          icon: const Icon(Icons.upload_file_rounded, size: 18),
                          label: Text(
                            s.exportJsonBackup,
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _importBackupDialog(context),
                          icon:
                              const Icon(Icons.download_rounded, size: 18),
                          label: Text(
                            s.importJsonBackup,
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await seedSampleData(ref);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(s.demoLoaded)),
                          );
                        }
                      },
                      icon: const Icon(Icons.science_rounded,
                          color: AppColors.amber, size: 18),
                      label: Text(s.loadDemoData),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportBackup(BuildContext context) async {
    final s = ref.read(stringsProvider);
    final json = ref.read(storageServiceProvider).exportBackupJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.backupCopied)),
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.exportJsonBackup),
        content: SizedBox(
          width: double.maxFinite,
          height: 260,
          child: SingleChildScrollView(
            child: SelectableText(
              json,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.close),
          ),
        ],
      ),
    );
  }

  Future<void> _importBackupDialog(BuildContext context) async {
    final s = ref.read(stringsProvider);
    final ctrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.importJsonBackup),
        content: TextField(
          controller: ctrl,
          maxLines: 8,
          decoration: InputDecoration(
            hintText: s.isTr
                ? 'Dışa aktarılan Korkmaz Fit Center JSON yedeğini buraya yapıştırın...'
                : 'Paste your exported Korkmaz Fit Center JSON backup here...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await ref
                    .read(storageServiceProvider)
                    .importBackupJson(ctrl.text);
                ref.read(settingsProvider.notifier).refresh();
                ref.read(profileProvider.notifier).refresh();
                ref.read(programsProvider.notifier).refresh();
                ref.read(workoutLogsProvider.notifier).refresh();
                ref.read(measurementsProvider.notifier).refresh();
                ref.read(supplementsListProvider.notifier).refresh();
                ref.read(dailyHabitProvider.notifier).refresh(
                      ref.read(nutritionMetricsProvider).recommendedWaterMl,
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.backupImported)),
                  );
                }
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.invalidBackup)),
                  );
                }
              }
            },
            child: Text(s.save),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.charcoal,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: kTabularStyle.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroBox extends StatelessWidget {
  const _MacroBox({
    required this.label,
    required this.grams,
    required this.color,
  });

  final String label;
  final int grams;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Text(
            '${grams}g',
            style: kTabularStyle.copyWith(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecHighlight extends StatelessWidget {
  const _RecHighlight({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _BulletLine extends StatelessWidget {
  const _BulletLine({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 5),
            child: Icon(Icons.circle, size: 6, color: AppColors.crimson),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.8,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
