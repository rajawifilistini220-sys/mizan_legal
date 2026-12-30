import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/status_badge.dart';
import '../cases/presentation/case_detail_screen.dart';
import '../cases/presentation/cases_provider.dart';
import '../decisions/presentation/decision_detail_screen.dart';
import '../decisions/presentation/decisions_provider.dart';
import '../laws/presentation/law_detail_screen.dart';
import '../laws/presentation/laws_provider.dart';

/// Fast offline global search across Cases, Decisions, and Laws by keyword, number, or tag.
class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';
  String _scope = 'all'; // all | cases | decisions | laws

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cases = context.watch<CasesProvider>().search(_query);
    final decisions = context.watch<DecisionsProvider>().search(_query);
    final laws = context.watch<LawsProvider>().search(_query);

    final showCases = _scope == 'all' || _scope == 'cases';
    final showDecisions = _scope == 'all' || _scope == 'decisions';
    final showLaws = _scope == 'all' || _scope == 'laws';

    final visibleCount = (showCases ? cases.length : 0) +
        (showDecisions ? decisions.length : 0) +
        (showLaws ? laws.length : 0);

    // Collect popular tags for quick one-tap filtering when empty.
    final quickTags = <String>{
      ...context
          .read<CasesProvider>()
          .allCases
          .expand((c) => c.tags)
          .take(5),
      ...context
          .read<DecisionsProvider>()
          .allDecisions
          .expand((d) => d.tags)
          .take(5),
      ...context
          .read<LawsProvider>()
          .allLaws
          .expand((l) => l.tags)
          .take(5),
    }.take(10).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsetsDirectional.only(end: 16),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'ابحث برقم، كلمة مفتاحية، أو وسم...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.clear_rounded, size: 20),
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (_query.trim().isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                children: [
                  FilterChip(
                    label: Text(
                      'الكل (${cases.length + decisions.length + laws.length})',
                    ),
                    selected: _scope == 'all',
                    onSelected: (_) => setState(() => _scope = 'all'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: Text('القضايا (${cases.length})'),
                    selected: _scope == 'cases',
                    onSelected: (_) => setState(() => _scope = 'cases'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: Text('القرارات (${decisions.length})'),
                    selected: _scope == 'decisions',
                    onSelected: (_) => setState(() => _scope = 'decisions'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: Text('القوانين (${laws.length})'),
                    selected: _scope == 'laws',
                    onSelected: (_) => setState(() => _scope = 'laws'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _query.trim().isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const EmptyStateView(
                        icon: Icons.manage_search_rounded,
                        title: 'بحث شامل وفوري بدون إنترنت',
                        subtitle:
                            'ابحث في أرقام القضايا، أسماء الأطراف، المحاكم، المبادئ القضائية، نصوص المواد، أو الوسوم.',
                      ),
                      if (quickTags.isNotEmpty) ...[
                        Text(
                          'وسوم مقترحة للبحث السريع',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: quickTags
                              .map(
                                (tag) => ActionChip(
                                  label: Text('#$tag'),
                                  onPressed: () {
                                    _controller.text = tag;
                                    setState(() => _query = tag);
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ],
                  )
                : visibleCount == 0
                    ? const EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: 'لا توجد نتائج مطابقة',
                        subtitle: 'جرّب كلمات مفتاحية أقصر أو رقماً أو وسماً آخر.',
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                        children: [
                          if (showCases && cases.isNotEmpty) ...[
                            _SectionHeader(
                              title: 'القضايا',
                              count: cases.length,
                              color: AppColors.navy,
                            ),
                            ...cases.map(
                              (c) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Card(
                                  child: ListTile(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            CaseDetailScreen(caseId: c.id!),
                                      ),
                                    ),
                                    leading: const Icon(
                                      Icons.folder_shared_outlined,
                                    ),
                                    title: Text(
                                      c.clientParties,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle:
                                        Text('${c.caseNumber} • ${c.court}'),
                                    trailing: StatusBadge(status: c.status),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          if (showDecisions && decisions.isNotEmpty) ...[
                            _SectionHeader(
                              title: 'القرارات والسوابق',
                              count: decisions.length,
                              color: AppColors.gold,
                            ),
                            ...decisions.map(
                              (d) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Card(
                                  child: ListTile(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => DecisionDetailScreen(
                                          decisionId: d.id!,
                                        ),
                                      ),
                                    ),
                                    leading: const Icon(Icons.gavel_rounded),
                                    title: Text(
                                      d.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      'قرار ${d.decisionNumber} • ${d.issuingCourt}',
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          if (showLaws && laws.isNotEmpty) ...[
                            _SectionHeader(
                              title: 'القوانين والمواد',
                              count: laws.length,
                              color: const Color(0xFF0D9488),
                            ),
                            ...laws.map(
                              (l) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Card(
                                  child: ListTile(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            LawDetailScreen(lawId: l.id!),
                                      ),
                                    ),
                                    leading: const Icon(Icons.menu_book_rounded),
                                    title: Text(
                                      '${l.lawName} - ${l.articleNumber}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      l.articleText,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
  });

  final String title;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final effective =
        (color == AppColors.navy && isDark) ? AppColors.goldLight : color;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: effective,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text('$title ($count)', style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}
