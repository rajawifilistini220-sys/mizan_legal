import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

/// Semantic status pill for legal cases (جارية / مؤجلة / محكومة).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (Color fg, Color bg, IconData icon) = switch (status) {
      AppStrings.statusOngoing => (
          isDark ? const Color(0xFF5EEAD4) : const Color(0xFF0F766E),
          isDark
              ? AppColors.statusOngoingBgDark
              : AppColors.statusOngoingBgLight,
          Icons.timelapse_rounded,
        ),
      AppStrings.statusPostponed => (
          isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
          isDark
              ? AppColors.statusPostponedBgDark
              : AppColors.statusPostponedBgLight,
          Icons.event_repeat_rounded,
        ),
      AppStrings.statusRuled => (
          isDark ? const Color(0xFFA5B4FC) : const Color(0xFF4338CA),
          isDark ? AppColors.statusRuledBgDark : AppColors.statusRuledBgLight,
          Icons.gavel_rounded,
        ),
      _ => (
          Theme.of(context).colorScheme.onSurfaceVariant,
          Theme.of(context).colorScheme.surfaceContainerHighest,
          Icons.label_outline_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: fg),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
