import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/app_providers.dart';
import '../features/navigation/main_shell.dart';
import 'theme/app_theme.dart';

class KorkmazFitCenterApp extends ConsumerWidget {
  const KorkmazFitCenterApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Korkmaz Fit Center',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      locale: Locale(settings.languageCode),
      home: const MainShell(),
    );
  }
}
