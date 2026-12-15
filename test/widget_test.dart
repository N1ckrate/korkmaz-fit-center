import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:korkmaz_fit_center/app/app.dart';
import 'package:korkmaz_fit_center/core/data/exercise_database.dart';
import 'package:korkmaz_fit_center/core/providers/app_providers.dart';
import 'package:korkmaz_fit_center/core/storage/hive_storage_service.dart';
import 'package:korkmaz_fit_center/features/explorer/exercise_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Korkmaz Fit Center boots in Turkish and navigates core tabs',
      (WidgetTester tester) async {
    final storage = MemoryStorageService();
    await storage.init();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
        ],
        child: const KorkmazFitCenterApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Home dashboard defaults to Turkish
    expect(find.text('KORKMAZ FIT CENTER'), findsOneWidget);
    expect(find.text('Kas Toparlanma Haritası (24–72s)'), findsOneWidget);

    // Navigate to Explorer tab
    await tester.tap(find.text('Hareketler'));
    await tester.pumpAndSettle();
    expect(find.text('Hareket & Ekipman Ansiklopedisi'), findsOneWidget);

    // Navigate to Profile tab & toggle language to English
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Kişisel Profil & Makrolar'), findsOneWidget);

    await tester.tap(find.text('TR / EN'));
    await tester.pumpAndSettle();
    expect(find.text('Personal Profile & Macros'), findsOneWidget);

    // Navigate to Programs tab (now in English)
    await tester.tap(find.text('Programs'));
    await tester.pumpAndSettle();
    expect(find.text('Programs & Calendar'), findsOneWidget);

    // Open Barbell Plate Calculator from Home
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.calculate_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Olympic Barbell Plate Calculator'), findsOneWidget);
  });

  testWidgets(
      'Exercise Detail shows anatomy, form cues, and smart alternative swap',
      (WidgetTester tester) async {
    final storage = MemoryStorageService();
    await storage.init();
    final bench = ExerciseDatabase.getById('bb_bench_press')!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageServiceProvider.overrideWithValue(storage),
        ],
        child: MaterialApp(
          theme: ThemeData.dark(),
          home: ExerciseDetailScreen(exercise: bench),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Barbell Bench Press'), findsOneWidget);
    expect(find.text('Doğru Form İpuçları'), findsOneWidget);

    // Scroll down to verify Alternative Exercises carousel renders
    await tester.drag(find.byType(ListView).first, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('Benzer / Alternatif Hareketler'), findsOneWidget);
    expect(find.text('Dumbbell Bench Press'), findsOneWidget);
  });
}
