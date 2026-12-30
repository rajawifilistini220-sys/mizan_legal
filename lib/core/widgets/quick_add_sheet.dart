import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Quick action choice returned by the global Floating Action Button sheet.
enum QuickAddOption { legalCase, decision, law }

/// Bottom sheet letting the user quickly add a Case, Decision, or Law from any tab.
Future<QuickAddOption?> showQuickAddSheet(BuildContext context) {
  return showModalBottomSheet<QuickAddOption>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      final theme = Theme.of(ctx);
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('إضافة سريعة', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'اختر نوع السجل الذي ترغب بإضافته إلى مكتبتك القانونية',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              _QuickAddTile(
                icon: Icons.folder_shared_outlined,
                color: AppColors.navy,
                title: 'قضية جديدة',
                subtitle: 'تتبع رقم القضية، الأطراف، المحكمة، وموعد الجلسة القادمة',
                onTap: () => Navigator.pop(ctx, QuickAddOption.legalCase),
              ),
              const SizedBox(height: 10),
              _QuickAddTile(
                icon: Icons.gavel_rounded,
                color: AppColors.gold,
                title: 'قرار أو سابقة قضائية',
                subtitle: 'أرشفة حكم مع المبدأ القانوني والوسوم والمرفقات',
                onTap: () => Navigator.pop(ctx, QuickAddOption.decision),
              ),
              const SizedBox(height: 10),
              _QuickAddTile(
                icon: Icons.menu_book_rounded,
                color: const Color(0xFF0D9488),
                title: 'مادة أو نص قانوني',
                subtitle: 'حفظ نص المادة مع شروحاتك وملاحظاتك الشخصية',
                onTap: () => Navigator.pop(ctx, QuickAddOption.law),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _QuickAddTile extends StatelessWidget {
  const _QuickAddTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final effectiveColor =
        (color == AppColors.navy && isDark) ? AppColors.goldLight : color;

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: effectiveColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: effectiveColor, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
