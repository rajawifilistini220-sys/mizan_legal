import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/attachment_picker_section.dart';
import '../data/decision_model.dart';
import 'decision_form_screen.dart';
import 'decisions_provider.dart';

/// Detail view for an archived court decision/precedent with copy, edit, and delete.
class DecisionDetailScreen extends StatelessWidget {
  const DecisionDetailScreen({super.key, required this.decisionId});

  final int decisionId;

  Future<void> _confirmDelete(
    BuildContext context,
    LegalDecision decision,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف القرار'),
        content: Text(
          'هل أنت متأكد من حذف القرار رقم "${decision.decisionNumber}" وجميع مرفقاته؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<DecisionsProvider>().deleteDecision(decision);
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DecisionsProvider>();
    final decision =
        provider.allDecisions.where((d) => d.id == decisionId).firstOrNull;

    if (decision == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفاصيل القرار')),
        body: const Center(child: Text('القرار غير موجود.')),
      );
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark ? AppColors.goldLight : AppColors.gold;

    return Scaffold(
      appBar: AppBar(
        title: Text('قرار ${decision.decisionNumber}'),
        actions: [
          IconButton(
            tooltip: 'نسخ المبدأ القانوني',
            onPressed: () async {
              final text =
                  '${decision.title}\nقرار رقم ${decision.decisionNumber} - ${decision.issuingCourt}\n${decision.legalPrinciple}';
              await Clipboard.setData(ClipboardData(text: text));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تم نسخ المبدأ القانوني')),
                );
              }
            },
            icon: const Icon(Icons.copy_rounded),
          ),
          IconButton(
            tooltip: 'تعديل',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DecisionFormScreen(existingDecision: decision),
              ),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'حذف',
            onPressed: () => _confirmDelete(context, decision),
            icon: Icon(
              Icons.delete_outline_rounded,
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'قرار ${decision.decisionNumber}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (decision.category != null &&
                          decision.category!.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            decision.category!,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    decision.title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.account_balance_outlined,
                        size: 17,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          decision.issuingCourt,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  if (decision.decisionDate != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 17,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          LegalDateUtils.formatDate(decision.decisionDate),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text('المبدأ القانوني / الملخص', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(color: accent, width: 4),
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                decision.legalPrinciple,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ),
          if (decision.tags.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('الوسوم', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: decision.tags
                  .map((tag) => Chip(label: Text('#$tag')))
                  .toList(),
            ),
          ],
          if (decision.notes.trim().isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('ملاحظات شخصية', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(decision.notes, style: theme.textTheme.bodyLarge),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            'المرفقات (${decision.attachments.length})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (decision.attachments.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'لا توجد مستندات مرفقة بهذا القرار.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            )
          else
            ...decision.attachments.map(
              (att) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AttachmentTile(attachment: att),
              ),
            ),
        ],
      ),
    );
  }
}
