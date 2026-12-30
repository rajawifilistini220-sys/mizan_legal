import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/attachment_service.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../settings/presentation/settings_provider.dart';
import '../data/law_model.dart';
import 'law_detail_screen.dart';
import 'law_form_screen.dart';
import 'laws_provider.dart';

/// Main tab storing legislation articles and imported PDF law codes.
class LawsScreen extends StatelessWidget {
  const LawsScreen({super.key});

  Future<void> _importPdfLaw(BuildContext context) async {
    try {
      final picked = await AttachmentService.instance.pickPdfFiles(
        ownerType: 'law',
        ownerId: 0,
      );
      if (picked.isEmpty || !context.mounted) return;
      final defaultTitle = p.basenameWithoutExtension(picked.first.fileName);
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LawFormScreen(
            initialLawName: defaultTitle,
            initialAttachments: picked,
          ),
        ),
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر استيراد ملف PDF: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lawsProvider = context.watch<LawsProvider>();
    final settings = context.watch<SettingsProvider>();
    final laws = lawsProvider.filteredLaws;
    final categories = settings.lawCategories;
    final theme = Theme.of(context);
    const teal = Color(0xFF0D9488);

    if (lawsProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: lawsProvider.loadLaws,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Row(
                children: [
                  FilterChip(
                    label: Text('الكل (${lawsProvider.allLaws.length})'),
                    selected: lawsProvider.categoryFilter == null,
                    onSelected: (_) => lawsProvider.setCategoryFilter(null),
                  ),
                  const SizedBox(width: 8),
                  ...categories.map(
                    (cat) => Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: FilterChip(
                        label: Text(cat),
                        selected: lawsProvider.categoryFilter == cat,
                        onSelected: (selected) {
                          lawsProvider.setCategoryFilter(selected ? cat : null);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Prominent one-tap PDF import bar for moving laws from phone into app
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Material(
                color: teal.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _importPdfLaw(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: teal.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.picture_as_pdf_rounded,
                            color: AppColors.danger,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'نقل / استيراد قانون PDF من الهاتف',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: teal,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'حفظ نسخة محلية من ملف PDF داخل التطبيق والعمل بدون إنترنت',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.upload_file_rounded,
                          color: teal,
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (laws.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: Icons.menu_book_rounded,
                title: lawsProvider.allLaws.isEmpty
                    ? 'لا توجد قوانين أو ملفات PDF بعد'
                    : 'لا توجد مواد ضمن هذا التصنيف',
                subtitle: lawsProvider.allLaws.isEmpty
                    ? 'انقل ملفات PDF للقوانين من هاتفك أو احفظ النصوص القانونية مع شروحاتك الخاصة.'
                    : 'جرّب تصنيفاً آخر أو أعرض جميع النصوص.',
                actionLabel:
                    lawsProvider.allLaws.isEmpty ? 'إضافة قانون' : null,
                onAction: lawsProvider.allLaws.isEmpty
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LawFormScreen(),
                          ),
                        )
                    : null,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
              sliver: SliverList.separated(
                itemCount: laws.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _LawCard(
                  article: laws[index],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LawDetailScreen(lawId: laws[index].id!),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LawCard extends StatelessWidget {
  const _LawCard({required this.article, required this.onTap});

  final LegalArticle article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const teal = Color(0xFF0D9488);
    final hasPdf = article.attachments.isNotEmpty;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: teal.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      article.articleNumber,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: teal,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      article.category,
                      style: theme.textTheme.labelMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (hasPdf)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.picture_as_pdf_rounded,
                            size: 13.5,
                            color: AppColors.danger,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${article.attachments.length}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.danger,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                article.lawName,
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              if (article.articleText.trim().isNotEmpty)
                Text(
                  article.articleText,
                  style: theme.textTheme.bodyMedium,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                )
              else if (hasPdf)
                Row(
                  children: [
                    const Icon(
                      Icons.insert_drive_file_outlined,
                      size: 15,
                      color: AppColors.danger,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        article.attachments.first.fileName,
                        style: theme.textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              if (article.personalNotes.trim().isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondaryContainer
                        .withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.sticky_note_2_outlined,
                        size: 16,
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          article.personalNotes,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (article.tags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: article.tags
                      .take(4)
                      .map(
                        (tag) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '#$tag',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
