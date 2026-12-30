import 'package:intl/intl.dart';

/// Arabic date formatting and hearing countdown helpers.
abstract final class LegalDateUtils {
  static String formatDate(DateTime? date) {
    if (date == null) return 'غير محدد';
    try {
      return DateFormat('d MMMM y', 'ar').format(date);
    } catch (_) {
      return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
    }
  }

  static String formatShortDate(DateTime? date) {
    if (date == null) return 'غير محدد';
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
  }

  static String formatDateTime(DateTime? date) {
    if (date == null) return 'غير محدد';
    final hasTime = date.hour != 0 || date.minute != 0;
    final dateStr = formatDate(date);
    if (!hasTime) return dateStr;
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '$dateStr - $hh:$mm';
  }

  /// Returns a concise Arabic relative label for upcoming or past hearings.
  static String hearingCountdownLabel(DateTime? hearingDate) {
    if (hearingDate == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(hearingDate.year, hearingDate.month, hearingDate.day);
    final diff = target.difference(today).inDays;

    if (diff < 0) return 'مضت منذ ${diff.abs()} يوم';
    if (diff == 0) return 'اليوم';
    if (diff == 1) return 'غداً';
    if (diff == 2) return 'بعد يومين';
    if (diff <= 10) return 'بعد $diff أيام';
    return 'بعد $diff يوماً';
  }

  static bool isHearingSoon(DateTime? hearingDate) {
    if (hearingDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(hearingDate.year, hearingDate.month, hearingDate.day);
    final diff = target.difference(today).inDays;
    return diff >= 0 && diff <= 3;
  }

  static String formatFileSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '';
    if (bytes < 1024) return '$bytes بايت';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} ك.ب';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} م.ب';
  }
}
