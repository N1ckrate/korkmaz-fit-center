import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_theme.dart';
import '../../core/providers/app_providers.dart';
import '../analytics/analytics_screen.dart';
import '../explorer/explorer_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import '../programs/programs_screen.dart';
import '../workout/active_workout_provider.dart';
import '../workout/active_workout_screen.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  static const _screens = <Widget>[
    HomeScreen(),
    ExplorerScreen(),
    ProgramsScreen(),
    AnalyticsScreen(),
    ProfileScreen(),
  ];

  String _formatSecs(int total) {
    final m = total ~/ 60;
    final s = total % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navigationIndexProvider);
    final s = ref.watch(stringsProvider);
    final activeWorkout = ref.watch(activeWorkoutProvider);

    final navItems = <({IconData icon, IconData activeIcon, String label})>[
      (
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard_rounded,
        label: s.navHome,
      ),
      (
        icon: Icons.accessibility_new_outlined,
        activeIcon: Icons.accessibility_new_rounded,
        label: s.navExplorer,
      ),
      (
        icon: Icons.calendar_month_outlined,
        activeIcon: Icons.calendar_month_rounded,
        label: s.navPrograms,
      ),
      (
        icon: Icons.insights_outlined,
        activeIcon: Icons.insights_rounded,
        label: s.navAnalytics,
      ),
      (
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: s.navProfile,
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          IndexedStack(
            index: currentIndex,
            children: _screens,
          ),

          // Floating Active Workout Resume Pill
          if (activeWorkout != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 84,
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ActiveWorkoutScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.emerald.withValues(alpha: 0.92),
                        const Color(0xFF1F9D42),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.emerald.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.bolt_rounded,
                          color: Colors.black, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${activeWorkout.dayName} • ${_formatSecs(activeWorkout.elapsedSeconds)}${activeWorkout.isRestRunning ? ' • ${s.rest}: ${activeWorkout.restRemainingSeconds}s' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: kTabularStyle.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const Icon(Icons.open_in_full_rounded,
                          color: Colors.black, size: 17),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.charcoal.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.45),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: List.generate(navItems.length, (i) {
                    final item = navItems[i];
                    final selected = i == currentIndex;
                    return Expanded(
                      child: InkWell(
                        onTap: () => ref
                            .read(navigationIndexProvider.notifier)
                            .state = i,
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              selected ? item.activeIcon : item.icon,
                              size: 22,
                              color: selected
                                  ? AppColors.crimson
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: selected
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: selected
                                    ? AppColors.crimson
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
