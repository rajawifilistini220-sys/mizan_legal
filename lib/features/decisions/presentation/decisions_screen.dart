import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../settings/presentation/settings_provider.dart';
import '../data/decision_model.dart';
import 'decision_detail_screen.dart';
import 'decision_form_screen.dart';
import 'decisions_provider.dart';

/// Main tab archiving court rulings and judicial precedents with category filters.
class DecisionsScreen extends StatelessWidget {
  const DecisionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final decisionsProvider = context.watch<DecisionsProvider>();
    final settings = context.watch<SettingsProvider>();
    final decisions = decisionsProvider.filteredDecisions;
    final categories = settings.decisionCategories;

    if (decisionsProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: decisionsProvider.loadDecisions,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Row(
                children: [
                  FilterChip(
                    label: Text('الكل (${decisionsProvider.allDecisions.length})'),
                    selected: decisionsProvider.categoryFilter == null,
                    onSelected: (_) => decisionsProvider.setCategoryFilter(null),
                  ),
                  const SizedBox(width: 8),
                  ...categories.map(
                    (cat) => Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: FilterChip(
                        label: Text(cat),
                        selected: decisionsProvider.categoryFilter == cat,
                        onSelected: (selected) {
                          decisionsProvider.setCategoryFilter(
                            selected ? cat : null,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (decisions.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: Icons.gavel_rounded,
                title: decisionsProvider.allDecisions.isEmpty
                    ? 'لا توجد قرارات مؤرشفة بعد'
                    : 'لا توجد قرارات ضمن هذا التصنيف',
                subtitle: decisionsProvider.allDecisions.isEmpty
                    ? 'أرشف الأحكام والمبادئ القضائية الهامة مع الوسوم والمرفقات لسرعة الرجوع إليها.'
                    : 'اختر تصنيفاً آخر أو أعرض جميع القرارات.',
                actionLabel: decisionsProvider.allDecisions.isEmpty
                    ? 'إضافة قرار جديد'
                    : null,
                onAction: decisionsProvider.allDecisions.isEmpty
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const DecisionFormScreen(),
                          ),
                        )
                    : null,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
              sliver: SliverList.separated(
                itemCount: decisions.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _DecisionCard(
                  decision: decisions[index],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DecisionDetailScreen(
                        decisionId: decisions[index].id!,
                      ),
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

class _DecisionCard extends StatelessWidget {
  const _DecisionCard({required this.decision, required this.onTap});

  final LegalDecision decision;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark ? AppColors.goldLight : AppColors.gold;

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
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'قرار ${decision.decisionNumber}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (decision.category != null &&
                      decision.category!.isNotEmpty)
                    Flexible(
                      child: Text(
                        decision.category!,
                        style: theme.textTheme.labelMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  const Spacer(),
                  if (decision.attachments.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.attach_file_rounded,
                          size: 15,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        Text(
                          '${decision.attachments.length}',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                decision.title,
                style: theme.textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                decision.legalPrinciple,
                style: theme.textTheme.bodyMedium,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.account_balance_outlined,
                    size: 14.5,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      decision.issuingCourt,
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (decision.decisionDate != null)
                    Text(
                      LegalDateUtils.formatShortDate(decision.decisionDate),
                      style: theme.textTheme.labelSmall,
                    ),
                ],
              ),
              if (decision.tags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: decision.tags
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
