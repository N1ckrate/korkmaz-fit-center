import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../core/data/exercise_database.dart';
import '../../core/models/equipment_type.dart';
import '../../core/models/exercise.dart';
import '../../core/models/muscle_group.dart';
import '../../core/providers/app_providers.dart';
import '../anatomy/widgets/anatomy_map_widget.dart';
import 'exercise_detail_screen.dart';

class ExplorerScreen extends ConsumerStatefulWidget {
  const ExplorerScreen({super.key, this.initialMuscle});

  final MuscleGroup? initialMuscle;

  @override
  ConsumerState<ExplorerScreen> createState() => _ExplorerScreenState();
}

class _ExplorerScreenState extends ConsumerState<ExplorerScreen> {
  MuscleGroup? _selectedMuscle;
  EquipmentType? _selectedEquipment;
  String _searchQuery = '';
  bool _showAnatomyMap = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedMuscle = widget.initialMuscle;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleMuscle(MuscleGroup muscle) {
    setState(() {
      _selectedMuscle = _selectedMuscle == muscle ? null : muscle;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final isTr = s.isTr;

    final filtered = ExerciseDatabase.filter(
      muscle: _selectedMuscle,
      equipment: _selectedEquipment,
      query: _searchQuery,
    );

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.exerciseEncyclopedia,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${ExerciseDatabase.all.length} ${isTr ? 'hareket & ekipman • Çevrimdışı' : 'exercises & machines • Offline'}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          setState(() => _showAnatomyMap = !_showAnatomyMap),
                      tooltip: isTr ? 'Anatomi Haritası' : 'Anatomy Map',
                      icon: Icon(
                        _showAnatomyMap
                            ? Icons.accessibility_new_rounded
                            : Icons.accessibility_outlined,
                        color: _showAnatomyMap
                            ? AppColors.crimson
                            : AppColors.textSecondary,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        side: BorderSide(
                          color: _showAnatomyMap
                              ? AppColors.crimson.withValues(alpha: 0.45)
                              : AppColors.borderSubtle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: s.searchExercises,
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textMuted,
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                  ),
                ),
              ),
            ),

            // Interactive Dual-View Skeletal & Muscular Anatomy Map
            if (_showAnatomyMap)
              SliverToBoxAdapter(
                child: GlassCard(
                  margin: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                  padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
                  accentColor:
                      _selectedMuscle != null ? AppColors.crimson : null,
                  child: Column(
                    children: [
                      AnatomyMapWidget(
                        mode: AnatomyDisplayMode.interactiveFilter,
                        isTr: isTr,
                        selectedMuscle: _selectedMuscle,
                        onMuscleTap: _toggleMuscle,
                        height: 290,
                      ),
                      if (_selectedMuscle != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.crimson.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.crimson.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _selectedMuscle!.label(isTr),
                                    style: const TextStyle(
                                      color: AppColors.crimson,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _selectedMuscle = null),
                                    child: const Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: AppColors.crimson,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),

            // Quick muscle chips (accessible alongside diagram)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(s.all),
                        selected: _selectedMuscle == null,
                        selectedColor: AppColors.crimson.withValues(alpha: 0.25),
                        onSelected: (_) => setState(() => _selectedMuscle = null),
                      ),
                    ),
                    ...MuscleGroup.values.map((m) {
                      final isSel = _selectedMuscle == m;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(m.label(isTr)),
                          selected: isSel,
                          selectedColor:
                              AppColors.crimson.withValues(alpha: 0.28),
                          side: BorderSide(
                            color: isSel
                                ? AppColors.crimson
                                : AppColors.borderSubtle,
                          ),
                          onSelected: (_) => _toggleMuscle(m),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            // Equipment filter chips
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 8),
                child: SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(isTr ? 'Tüm Ekipmanlar' : 'All Equipment'),
                          selected: _selectedEquipment == null,
                          selectedColor: AppColors.amber.withValues(alpha: 0.22),
                          checkmarkColor: AppColors.amber,
                          onSelected: (_) =>
                              setState(() => _selectedEquipment = null),
                        ),
                      ),
                      ...EquipmentType.values.map((eq) {
                        final isSel = _selectedEquipment == eq;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            avatar: Icon(
                              eq.icon,
                              size: 15,
                              color: isSel
                                  ? AppColors.amber
                                  : AppColors.textSecondary,
                            ),
                            label: Text(eq.label(isTr)),
                            selected: isSel,
                            selectedColor:
                                AppColors.amber.withValues(alpha: 0.22),
                            checkmarkColor: AppColors.amber,
                            side: BorderSide(
                              color: isSel
                                  ? AppColors.amber
                                  : AppColors.borderSubtle,
                            ),
                            onSelected: (_) => setState(() {
                              _selectedEquipment = isSel ? null : eq;
                            }),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),

            // Result count bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${filtered.length} ${s.exercisesFound}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (_selectedMuscle != null ||
                        _selectedEquipment != null ||
                        _searchQuery.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          setState(() {
                            _selectedMuscle = null;
                            _selectedEquipment = null;
                            _searchQuery = '';
                          });
                        },
                        child: Text(
                          s.clear,
                          style: const TextStyle(
                            color: AppColors.crimson,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Exercise list
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverList.separated(
                itemCount: filtered.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final exercise = filtered[index];
                  return _ExerciseListCard(
                    exercise: exercise,
                    isTr: isTr,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ExerciseDetailScreen(exercise: exercise),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExerciseListCard extends StatelessWidget {
  const _ExerciseListCard({
    required this.exercise,
    required this.isTr,
    required this.onTap,
  });

  final Exercise exercise;
  final bool isTr;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final altsCount = ExerciseDatabase.getAlternatives(exercise).length;
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.crimson.withValues(alpha: 0.24),
                  AppColors.surfaceElevated,
                ],
              ),
              border: Border.all(
                color: AppColors.crimson.withValues(alpha: 0.35),
              ),
            ),
            child: Icon(
              exercise.equipment.icon,
              color: AppColors.crimson,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name(isTr),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _MiniTag(
                      label: exercise.equipment.label(isTr),
                      color: AppColors.textSecondary,
                      bg: AppColors.surfaceElevated,
                    ),
                    ...exercise.primaryMuscles.map(
                      (m) => _MiniTag(
                        label: m.label(isTr),
                        color: AppColors.crimson,
                        bg: AppColors.crimson.withValues(alpha: 0.14),
                      ),
                    ),
                    ...exercise.secondaryMuscles.take(1).map(
                      (m) => _MiniTag(
                        label: m.label(isTr),
                        color: AppColors.amber,
                        bg: AppColors.amber.withValues(alpha: 0.14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '${exercise.difficulty.label(isTr)} • $altsCount ${isTr ? 'alternatif' : 'alternatives'}',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textMuted,
          ),
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({
    required this.label,
    required this.color,
    required this.bg,
  });

  final String label;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
