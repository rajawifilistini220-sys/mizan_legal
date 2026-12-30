import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/database/database_helper.dart';
import 'core/services/notification_service.dart';
import 'features/cases/presentation/cases_provider.dart';
import 'features/decisions/presentation/decisions_provider.dart';
import 'features/laws/presentation/laws_provider.dart';
import 'features/settings/presentation/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Arabic date formatting and offline services.
  await initializeDateFormatting('ar');
  await DatabaseHelper.instance.seedIfEmpty();
  await NotificationService.instance.initialize();

  final settingsProvider = SettingsProvider();
  await settingsProvider.load();

  final casesProvider = CasesProvider()
    ..setReminderLeadHours(settingsProvider.reminderLeadHours);
  final decisionsProvider = DecisionsProvider();
  final lawsProvider = LawsProvider();

  await Future.wait([
    casesProvider.loadCases(),
    decisionsProvider.loadDecisions(),
    lawsProvider.loadLaws(),
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsProvider),
        ChangeNotifierProvider.value(value: casesProvider),
        ChangeNotifierProvider.value(value: decisionsProvider),
        ChangeNotifierProvider.value(value: lawsProvider),
      ],
      child: const MizanApp(),
    ),
  );
}
