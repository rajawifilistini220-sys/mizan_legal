import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/pdf_export_service.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/attachment_picker_section.dart';
import '../../../core/widgets/status_badge.dart';
import '../data/case_model.dart';
import 'case_form_screen.dart';
import 'cases_provider.dart';

/// Full detail view for a single Case with PDF export, edit, and delete actions.
class CaseDetailScreen extends StatelessWidget {
  const CaseDetailScreen({super.key, required this.caseId});

  final int caseId;

  Future<void> _exportPdf(BuildContext context, LegalCase legalCase) async {
    try {
      await PdfExportService.instance.previewAndShareCase(legalCase);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تصدير ملف PDF: $e')),
        );
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, LegalCase legalCase) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف القضية'),
        content: Text(
          'هل أنت متأكد من حذف القضية رقم "${legalCase.caseNumber}" وجميع مرفقاتها؟ لا يمكن التراجع عن هذا الإجراء.',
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
      await context.read<CasesProvider>().deleteCase(legalCase);
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CasesProvider>();
    final legalCase =
        provider.allCases.where((c) => c.id == caseId).firstOrNull;

    if (legalCase == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفاصيل القضية')),
        body: const Center(child: Text('القضية غير موجودة.')),
      );
    }

    final theme = Theme.of(context);
    final countdown =
        LegalDateUtils.hearingCountdownLabel(legalCase.nextHearingDate);

    return Scaffold(
      appBar: AppBar(
        title: Text('قضية ${legalCase.caseNumber}'),
        actions: [
          IconButton(
            tooltip: 'تصدير ملخص PDF',
            onPressed: () => _exportPdf(context, legalCase),
            icon: const Icon(Icons.picture_as_pdf_outlined),
          ),
          IconButton(
            tooltip: 'تعديل',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CaseFormScreen(existingCase: legalCase),
              ),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'حذف',
            onPressed: () => _confirmDelete(context, legalCase),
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
          // Header Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusBadge(status: legalCase.status),
                      const SizedBox(width: 8),
                      if (legalCase.caseType.isNotEmpty)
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
                            legalCase.caseType,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    legalCase.clientParties,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _DetailRow(
                    icon: Icons.confirmation_number_outlined,
                    label: 'رقم القضية',
                    value: legalCase.caseNumber,
                  ),
                  _DetailRow(
                    icon: Icons.account_balance_outlined,
                    label: 'المحكمة',
                    value: legalCase.court,
                  ),
                  _DetailRow(
                    icon: Icons.event_outlined,
                    label: 'الجلسة القادمة',
                    value: legalCase.nextHearingDate == null
                        ? 'غير محددة'
                        : '${LegalDateUtils.formatDate(legalCase.nextHearingDate)}${countdown.isNotEmpty ? ' ($countdown)' : ''}',
                  ),
                  _DetailRow(
                    icon: Icons.notifications_active_outlined,
                    label: 'تذكير محلي',
                    value: legalCase.reminderEnabled ? 'مفعّل' : 'متوقف',
                  ),
                  if (legalCase.folder != null && legalCase.folder!.isNotEmpty)
                    _DetailRow(
                      icon: Icons.folder_outlined,
                      label: 'المجلد',
                      value: legalCase.folder!,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Export PDF prominent action
          FilledButton.tonalIcon(
            onPressed: () => _exportPdf(context, legalCase),
            icon: const Icon(Icons.picture_as_pdf_rounded),
            label: const Text('تصدير ومشاركة ملخص القضية (PDF)'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          if (legalCase.tags.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('الوسوم', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: legalCase.tags
                  .map((tag) => Chip(label: Text('#$tag')))
                  .toList(),
            ),
          ],
          const SizedBox(height: 18),
          Text('الملاحظات والإجراءات', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                legalCase.notes.trim().isEmpty
                    ? 'لا توجد ملاحظات مسجلة بعد. يمكنك إضافتها من زر التعديل.'
                    : legalCase.notes,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'المرفقات (${legalCase.attachments.length})',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (legalCase.attachments.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'لا توجد ملفات أو صور مرفقة بهذه القضية.',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            )
          else
            ...legalCase.attachments.map(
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          SizedBox(
            width: 100,
            child: Text(label, style: theme.textTheme.bodyMedium),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
