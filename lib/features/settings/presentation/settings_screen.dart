import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/backup_service.dart';
import '../../cases/presentation/cases_provider.dart';
import '../../decisions/presentation/decisions_provider.dart';
import '../../laws/presentation/laws_provider.dart';
import '../data/category_model.dart';
import 'settings_provider.dart';

/// Settings & Structure screen: Theme, Reminders, Custom Categories/Folders, JSON Backup/Restore.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busyBackup = false;

  Future<void> _exportBackup() async {
    setState(() => _busyBackup = true);
    try {
      await BackupService.instance.exportAndShareBackup();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إنشاء ملف النسخة الاحتياطية (JSON)')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تصدير النسخة الاحتياطية: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _importBackup() async {
    final replace = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('استيراد نسخة احتياطية'),
        content: const Text(
          'سيتم استيراد جميع القضايا والقرارات والقوانين والتصنيفات من ملف JSON. هل ترغب باستبدال البيانات الحالية أم دمجها؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('دمج'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('استبدال'),
          ),
        ],
      ),
    );
    if (replace == null || !mounted) return;

    setState(() => _busyBackup = true);
    try {
      final result = await BackupService.instance.pickAndImportBackup(
        replaceExisting: replace,
      );
      if (result == null || !mounted) return;

      await Future.wait([
        context.read<CasesProvider>().loadCases(),
        context.read<DecisionsProvider>().loadDecisions(),
        context.read<LawsProvider>().loadLaws(),
        context.read<SettingsProvider>().loadCategories(),
      ]);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تمت الاستعادة بنجاح (${result.casesCount} قضايا، ${result.decisionsCount} قرارات، ${result.lawsCount} مواد قانونية)',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر استيراد الملف: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busyBackup = false);
    }
  }

  Future<void> _showAddCategoryDialog() async {
    final nameCtrl = TextEditingController();
    String selectedScope = 'folder';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('إضافة تصنيف أو مجلد مخصص'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'الاسم',
                  hintText: 'مثال: قضايا التأمين / مجلد 2027',
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: selectedScope,
                decoration: const InputDecoration(labelText: 'القسم'),
                items: const [
                  DropdownMenuItem(value: 'folder', child: Text('مجلد قضايا')),
                  DropdownMenuItem(value: 'case', child: Text('نوع قضية')),
                  DropdownMenuItem(value: 'decision', child: Text('تصنيف قرار')),
                  DropdownMenuItem(value: 'law', child: Text('تصنيف قانون')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setDialogState(() => selectedScope = val);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && nameCtrl.text.trim().isNotEmpty && mounted) {
      await context.read<SettingsProvider>().addCustomCategory(
            name: nameCtrl.text.trim(),
            scope: selectedScope,
          );
    }
    nameCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsProvider>();
    final casesCount = context.watch<CasesProvider>().allCases.length;
    final decisionsCount =
        context.watch<DecisionsProvider>().allDecisions.length;
    final lawsCount = context.watch<LawsProvider>().allLaws.length;

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات والتنظيم')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          // Appearance
          Text('المظهر', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('وضع العرض', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_outlined),
                          label: Text('فاتح'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_outlined),
                          label: Text('داكن'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_outlined),
                          label: Text('تلقائي'),
                        ),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (set) {
                        settings.setThemeMode(set.first);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Hearing Reminders
          Text('تذكيرات الجلسات المحلية', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'موعد التنبيه قبل الجلسة',
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          'يعمل محلياً بدون إنترنت',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  DropdownButton<int>(
                    value: settings.reminderLeadHours,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 2, child: Text('ساعتان')),
                      DropdownMenuItem(value: 6, child: Text('6 ساعات')),
                      DropdownMenuItem(value: 12, child: Text('12 ساعة')),
                      DropdownMenuItem(value: 24, child: Text('يوم واحد')),
                      DropdownMenuItem(value: 48, child: Text('يومان')),
                    ],
                    onChanged: (hours) async {
                      if (hours == null) return;
                      await settings.setReminderLeadHours(hours);
                      if (context.mounted) {
                        await context
                            .read<CasesProvider>()
                            .rescheduleReminders(hours);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Custom Categories & Folders
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('التصنيفات والمجلدات المخصصة',
                  style: theme.textTheme.titleMedium),
              TextButton.icon(
                onPressed: _showAddCategoryDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('إضافة'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Card(
            child: settings.customCategories.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'لم تضف تصنيفات أو مجلدات مخصصة بعد. استخدم زر "إضافة" لتنظيم ملفاتك بالطريقة التي تناسبك.',
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0;
                          i < settings.customCategories.length;
                          i++) ...[
                        if (i > 0) const Divider(),
                        ListTile(
                          leading: Icon(
                            settings.customCategories[i].scope == 'folder'
                                ? Icons.folder_outlined
                                : Icons.label_outline_rounded,
                            color: AppColors.gold,
                          ),
                          title: Text(settings.customCategories[i].name),
                          subtitle: Text(
                            CustomCategory.scopeLabel(
                              settings.customCategories[i].scope,
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: 'حذف',
                            onPressed: () {
                              final id = settings.customCategories[i].id;
                              if (id != null) {
                                settings.deleteCustomCategory(id);
                              }
                            },
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: theme.colorScheme.error,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
          const SizedBox(height: 20),

          // Local Backup & Restore
          Text('النسخ الاحتياطي المحلي (JSON)',
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    Icons.upload_file_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text('تصدير نسخة احتياطية'),
                  subtitle: Text(
                    'يشمل $casesCount قضايا، $decisionsCount قرارات، $lawsCount مواد قانونية',
                  ),
                  trailing: _busyBackup
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: _busyBackup ? null : _exportBackup,
                ),
                const Divider(),
                ListTile(
                  leading: Icon(
                    Icons.download_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  title: const Text('استيراد نسخة احتياطية'),
                  subtitle: const Text('استعادة أو دمج من ملف JSON محلي'),
                  trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  onTap: _busyBackup ? null : _importBackup,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Privacy card
          Card(
            color: theme.colorScheme.primary.withValues(alpha: 0.06),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'خصوصية تامة 100% دون سحابة',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'جميع القضايا، الموكلين، القرارات، القوانين، والمرفقات محفوظة محلياً فقط داخل جهازك باستخدام SQLite ولا تغادر الهاتف أبداً.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
