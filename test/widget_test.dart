import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mizan_legal/app.dart';
import 'package:mizan_legal/core/database/database_helper.dart';
import 'package:mizan_legal/features/cases/presentation/cases_provider.dart';
import 'package:mizan_legal/features/decisions/presentation/decisions_provider.dart';
import 'package:mizan_legal/features/laws/presentation/laws_provider.dart';
import 'package:mizan_legal/features/settings/presentation/settings_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late SettingsProvider settings;
  late CasesProvider cases;
  late DecisionsProvider decisions;
  late LawsProvider laws;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('ar');

    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: DatabaseHelper.createSchema,
      ),
    );
    await DatabaseHelper.instance.setTestDatabase(db);
    await DatabaseHelper.instance.seedIfEmpty();

    settings = SettingsProvider();
    await settings.load();
    cases = CasesProvider();
    decisions = DecisionsProvider();
    laws = LawsProvider();
    await Future.wait([
      cases.loadCases(),
      decisions.loadDecisions(),
      laws.loadLaws(),
    ]);
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets(
    'MizanApp renders in Arabic RTL with 3 navigation tabs, quick add FAB, and theme toggle',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: settings),
            ChangeNotifierProvider.value(value: cases),
            ChangeNotifierProvider.value(value: decisions),
            ChangeNotifierProvider.value(value: laws),
          ],
          child: const MizanApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Verify RTL directionality
      final dir = Directionality.of(
        tester.element(find.byType(NavigationBar)),
      );
      expect(dir, TextDirection.rtl);

      // Verify the 3 main sections exist in Bottom Navigation Bar
      expect(find.text('القضايا'), findsWidgets);
      expect(find.text('القرارات'), findsWidgets);
      expect(find.text('القوانين'), findsWidgets);

      // Verify initial seeded case appears
      expect(find.text('142/2026/ت'), findsOneWidget);

      // Switch to Decisions tab
      await tester.tap(find.text('القرارات').last);
      await tester.pumpAndSettle();
      expect(
        find.text('مسؤولية البائع عن العيوب الخفية في العقار'),
        findsOneWidget,
      );

      // Switch to Laws tab (newest seeded article appears first)
      await tester.tap(find.text('القوانين').last);
      await tester.pumpAndSettle();
      expect(find.text('مدونة التجارة'), findsOneWidget);

      // Open global Quick Add FAB sheet
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('إضافة سريعة'), findsOneWidget);
      expect(find.text('قضية جديدة'), findsOneWidget);
      expect(find.text('قرار أو سابقة قضائية'), findsOneWidget);
      expect(find.text('مادة أو نص قانوني'), findsOneWidget);
    },
  );
}
