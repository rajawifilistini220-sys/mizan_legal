import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/status_badge.dart';
import '../../settings/presentation/settings_provider.dart';
import '../data/case_model.dart';
import 'case_detail_screen.dart';
import 'case_form_screen.dart';
import 'cases_provider.dart';

/// Main tab displaying legal cases with summary KPIs, status/folder filters, and cards.
class CasesScreen extends StatelessWidget {
  const CasesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final casesProvider = context.watch<CasesProvider>();
    final settings = context.watch<SettingsProvider>();
    final cases = casesProvider.filteredCases;
    final folders = settings.caseFolders;

    if (casesProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: casesProvider.loadCases,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _CasesStatsRow(
                ongoing: casesProvider.ongoingCount,
                postponed: casesProvider.postponedCount,
                ruled: casesProvider.ruledCount,
                selectedStatus: casesProvider.statusFilter,
                onSelectStatus: (status) {
                  casesProvider.setStatusFilter(
                    casesProvider.statusFilter == status ? null : status,
                  );
                },
              ),
            ),
          ),
          // Status & folder filter chips
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('الكل'),
                    selected: casesProvider.statusFilter == null &&
                        casesProvider.folderFilter == null,
                    onSelected: (_) {
                      casesProvider.setStatusFilter(null);
                      casesProvider.setFolderFilter(null);
                    },
                  ),
                  const SizedBox(width: 8),
                  ...AppStrings.caseStatuses.map(
                    (status) => Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: FilterChip(
                        label: Text(status),
                        selected: casesProvider.statusFilter == status,
                        onSelected: (selected) {
                          casesProvider.setStatusFilter(
                            selected ? status : null,
                          );
                        },
                      ),
                    ),
                  ),
                  if (folders.isNotEmpty) ...[
                    Container(
                      width: 1,
                      height: 22,
                      margin: const EdgeInsetsDirectional.only(end: 8),
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    ...folders.map(
                      (folder) => Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: FilterChip(
                          avatar: const Icon(Icons.folder_outlined, size: 16),
                          label: Text(folder),
                          selected: casesProvider.folderFilter == folder,
                          onSelected: (selected) {
                            casesProvider.setFolderFilter(
                              selected ? folder : null,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (cases.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateView(
                icon: Icons.folder_open_rounded,
                title: casesProvider.allCases.isEmpty
                    ? 'لا توجد قضايا مسجلة بعد'
                    : 'لا توجد قضايا مطابقة للتصفية',
                subtitle: casesProvider.allCases.isEmpty
                    ? 'ابدأ بإضافة أول قضية لتتبع جلساتها ومرفقاتها محلياً وبخصوصية تامة.'
                    : 'جرّب إزالة عامل التصفية لعرض جميع القضايا.',
                actionLabel:
                    casesProvider.allCases.isEmpty ? 'إضافة قضية جديدة' : null,
                onAction: casesProvider.allCases.isEmpty
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CaseFormScreen(),
                          ),
                        )
                    : null,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
              sliver: SliverList.separated(
                itemCount: cases.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) => _CaseCard(
                  legalCase: cases[index],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CaseDetailScreen(caseId: cases[index].id!),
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

class _CasesStatsRow extends StatelessWidget {
  const _CasesStatsRow({
    required this.ongoing,
    required this.postponed,
    required this.ruled,
    required this.selectedStatus,
    required this.onSelectStatus,
  });

  final int ongoing;
  final int postponed;
  final int ruled;
  final String? selectedStatus;
  final ValueChanged<String> onSelectStatus;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: AppStrings.statusOngoing,
            count: ongoing,
            accent: AppColors.statusOngoing,
            selected: selectedStatus == AppStrings.statusOngoing,
            onTap: () => onSelectStatus(AppStrings.statusOngoing),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: AppStrings.statusPostponed,
            count: postponed,
            accent: AppColors.statusPostponed,
            selected: selectedStatus == AppStrings.statusPostponed,
            onTap: () => onSelectStatus(AppStrings.statusPostponed),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: AppStrings.statusRuled,
            count: ruled,
            accent: AppColors.statusRuled,
            selected: selectedStatus == AppStrings.statusRuled,
            onTap: () => onSelectStatus(AppStrings.statusRuled),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.count,
    required this.accent,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected
          ? accent.withValues(alpha: 0.14)
          : theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? accent : theme.colorScheme.outline,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count',
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: accent,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: theme.textTheme.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CaseCard extends StatelessWidget {
  const _CaseCard({required this.legalCase, required this.onTap});

  final LegalCase legalCase;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSoon = LegalDateUtils.isHearingSoon(legalCase.nextHearingDate) &&
        legalCase.status != AppStrings.statusRuled;
    final countdown =
        LegalDateUtils.hearingCountdownLabel(legalCase.nextHearingDate);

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
                      color: theme.colorScheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      legalCase.caseNumber,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (legalCase.caseType.isNotEmpty)
                    Flexible(
                      child: Text(
                        legalCase.caseType,
                        style: theme.textTheme.labelMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  const Spacer(),
                  StatusBadge(status: legalCase.status),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                legalCase.clientParties,
                style: theme.textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Icons.account_balance_outlined,
                    size: 15,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      legalCase.court,
                      style: theme.textTheme.bodyMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (legalCase.nextHearingDate != null ||
                  legalCase.attachments.isNotEmpty ||
                  legalCase.folder != null) ...[
                const SizedBox(height: 10),
                const Divider(),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (legalCase.nextHearingDate != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSoon
                                ? Icons.notifications_active_outlined
                                : Icons.calendar_today_outlined,
                            size: 15,
                            color: isSoon
                                ? AppColors.gold
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${LegalDateUtils.formatShortDate(legalCase.nextHearingDate)}${countdown.isNotEmpty ? ' • $countdown' : ''}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: isSoon ? AppColors.gold : null,
                              fontWeight:
                                  isSoon ? FontWeight.w700 : FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    if (legalCase.folder != null &&
                        legalCase.folder!.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.folder_outlined,
                            size: 15,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            legalCase.folder!,
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                    if (legalCase.attachments.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.attach_file_rounded,
                            size: 15,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${legalCase.attachments.length}',
                            style: theme.textTheme.labelMedium,
                          ),
                        ],
                      ),
                  ],
                ),
              ],
              if (legalCase.tags.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: legalCase.tags
                      .take(4)
                      .map(
                        (tag) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondaryContainer
                                .withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '#$tag',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSecondaryContainer,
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
