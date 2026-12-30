import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/attachment_picker_section.dart';
import '../data/law_model.dart';
import 'law_form_screen.dart';
import 'laws_provider.dart';

/// Detail view for a single legislation article or imported PDF law code.
class LawDetailScreen extends StatelessWidget {
  const LawDetailScreen({super.key, required this.lawId});

  final int lawId;

  Future<void> _confirmDelete(
    BuildContext context,
    LegalArticle article,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف القانون'),
        content: Text(
          'هل أنت متأكد من حذف "${article.lawName}" (${article.articleNumber}) وجميع مرفقاته؟',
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
      await context.read<LawsProvider>().deleteLaw(article);
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LawsProvider>();
    final article = provider.allLaws.where((l) => l.id == lawId).firstOrNull;

    if (article == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفاصيل القانون')),
        body: const Center(child: Text('النص القانوني غير موجود.')),
      );
    }

    final theme = Theme.of(context);
    const teal = Color(0xFF0D9488);

    return Scaffold(
      appBar: AppBar(
        title: Text(article.articleNumber),
        actions: [
          if (article.articleText.trim().isNotEmpty)
            IconButton(
              tooltip: 'نسخ نص المادة',
              onPressed: () async {
                final text =
                    '${article.lawName} - ${article.articleNumber}\n${article.articleText}';
                await Clipboard.setData(ClipboardData(text: text));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم نسخ نص المادة')),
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
                builder: (_) => LawFormScreen(existingArticle: article),
              ),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'حذف',
            onPressed: () => _confirmDelete(context, article),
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
                          color: teal.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          article.articleNumber,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: teal,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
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
                          article.category,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    article.lawName,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (article.attachments.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'ملفات PDF والمرفقات (${article.attachments.length})',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            ...article.attachments.map(
              (att) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AttachmentTile(attachment: att),
              ),
            ),
          ],
          if (article.articleText.trim().isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('نص المادة', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Container(
                decoration: const BoxDecoration(
                  border: Border(right: BorderSide(color: teal, width: 4)),
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
                padding: const EdgeInsets.all(16),
                child: SelectableText(
                  article.articleText,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
          ],
          if (article.personalNotes.trim().isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('الشرح والملاحظات الشخصية', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SelectableText(
                  article.personalNotes,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            ),
          ],
          if (article.tags.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('الوسوم', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: article.tags
                  .map((tag) => Chip(label: Text('#$tag')))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
