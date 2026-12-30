import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../features/cases/data/case_model.dart';

/// Schedules local hearing reminders entirely offline on Android and iOS.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const String _channelId = 'mizan_hearing_reminders';
  static const String _channelName = 'تذكيرات الجلسات';
  static const String _channelDesc =
      'تنبيهات محلية قبل موعد الجلسات القضائية القادمة';

  Future<void> initialize() async {
    if (_initialized) return;
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      _initialized = true;
      return;
    }

    try {
      tz_data.initializeTimeZones();

      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      await _plugin.initialize(
        settings: const InitializationSettings(
          android: androidSettings,
          iOS: darwinSettings,
        ),
      );

      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.requestNotificationsPermission();

      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init skipped: $e');
    }
  }

  /// Schedules (or cancels) a reminder before a case's next hearing date.
  Future<void> scheduleCaseReminder(
    LegalCase legalCase, {
    int leadHours = 24,
  }) async {
    final caseId = legalCase.id;
    if (caseId == null) return;

    if (!_initialized) {
      await initialize();
    }
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;

    // Always cancel any existing reminder for this case first.
    await cancelCaseReminder(caseId);

    final hearingDate = legalCase.nextHearingDate;
    if (!legalCase.reminderEnabled ||
        hearingDate == null ||
        legalCase.status == 'محكومة') {
      return;
    }

    // Default hearing time to 09:00 AM if date-only was stored.
    final effectiveHearing =
        (hearingDate.hour == 0 && hearingDate.minute == 0)
            ? DateTime(
                hearingDate.year,
                hearingDate.month,
                hearingDate.day,
                9,
                0,
              )
            : hearingDate;

    final scheduled = effectiveHearing.subtract(Duration(hours: leadHours));
    final now = DateTime.now();
    if (!scheduled.isAfter(now)) {
      return;
    }

    try {
      final tzScheduled = tz.TZDateTime.from(scheduled.toUtc(), tz.UTC);
      final leadLabel = leadHours >= 24
          ? (leadHours == 24
              ? 'غداً'
              : 'خلال ${(leadHours / 24).round()} أيام')
          : 'خلال $leadHours ساعة';

      await _plugin.zonedSchedule(
        id: _notificationIdForCase(caseId),
        scheduledDate: tzScheduled,
        title: 'تذكير بجلسة قضائية ($leadLabel)',
        body:
            'القضية رقم ${legalCase.caseNumber} - ${legalCase.clientParties} (${legalCase.court})',
        payload: 'case:$caseId',
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDesc,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Failed to schedule reminder for case $caseId: $e');
    }
  }

  Future<void> cancelCaseReminder(int caseId) async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;
    try {
      await _plugin.cancel(id: _notificationIdForCase(caseId));
    } catch (e) {
      debugPrint('Failed to cancel reminder for case $caseId: $e');
    }
  }

  Future<void> rescheduleAll(
    List<LegalCase> cases, {
    required int leadHours,
  }) async {
    for (final c in cases) {
      await scheduleCaseReminder(c, leadHours: leadHours);
    }
  }

  int _notificationIdForCase(int caseId) => 10000 + caseId;
}
