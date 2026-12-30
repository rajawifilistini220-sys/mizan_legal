import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/database/attachment_model.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/attachment_picker_section.dart';
import '../../../core/widgets/tag_chip_input.dart';
import '../../settings/presentation/settings_provider.dart';
import '../data/case_model.dart';
import 'cases_provider.dart';

/// Create / Edit form for legal cases with attachments, tags, folders, and hearing reminders.
class CaseFormScreen extends StatefulWidget {
  const CaseFormScreen({super.key, this.existingCase});

  final LegalCase? existingCase;

  @override
  State<CaseFormScreen> createState() => _CaseFormScreenState();
}

class _CaseFormScreenState extends State<CaseFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _numberCtrl;
  late final TextEditingController _partiesCtrl;
  late final TextEditingController _courtCtrl;
  late final TextEditingController _notesCtrl;

  late String _caseType;
  late String _status;
  String? _folder;
  DateTime? _nextHearingDate;
  late bool _reminderEnabled;
  late List<String> _tags;
  late List<AttachmentModel> _attachments;
  bool _isSaving = false;

  bool get _isEditing => widget.existingCase != null;

  @override
  void initState() {
    super.initState();
    final c = widget.existingCase;
    _numberCtrl = TextEditingController(text: c?.caseNumber ?? '');
    _partiesCtrl = TextEditingController(text: c?.clientParties ?? '');
    _courtCtrl = TextEditingController(text: c?.court ?? '');
    _notesCtrl = TextEditingController(text: c?.notes ?? '');
    _caseType = c?.caseType ?? AppStrings.defaultCaseTypes.first;
    _status = c?.status ?? AppStrings.statusOngoing;
    _folder = c?.folder;
    _nextHearingDate = c?.nextHearingDate;
    _reminderEnabled = c?.reminderEnabled ?? true;
    _tags = List<String>.from(c?.tags ?? const []);
    _attachments = List<AttachmentModel>.from(c?.attachments ?? const []);
  }

  @override
  void dispose() {
    _numberCtrl.dispose();
    _partiesCtrl.dispose();
    _courtCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickHearingDate() async {
    final initial = _nextHearingDate ?? DateTime.now().add(const Duration(days: 7));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('ar'),
    );
    if (picked == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _nextHearingDate != null
          ? TimeOfDay.fromDateTime(_nextHearingDate!)
          : const TimeOfDay(hour: 9, minute: 0),
    );
    setState(() {
      _nextHearingDate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        time?.hour ?? 9,
        time?.minute ?? 0,
      );
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final now = DateTime.now();
      final model = LegalCase(
        id: widget.existingCase?.id,
        caseNumber: _numberCtrl.text.trim(),
        clientParties: _partiesCtrl.text.trim(),
        court: _courtCtrl.text.trim(),
        caseType: _caseType,
        nextHearingDate: _nextHearingDate,
        reminderEnabled: _reminderEnabled,
        status: _status,
        folder: _folder,
        tags: _tags,
        notes: _notesCtrl.text.trim(),
        attachments: _attachments,
        createdAt: widget.existingCase?.createdAt ?? now,
        updatedAt: now,
      );

      final provider = context.read<CasesProvider>();
      if (_isEditing) {
        await provider.updateCase(model);
      } else {
        await provider.addCase(model);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing ? 'تم تحديث بيانات القضية بنجاح' : 'تمت إضافة القضية بنجاح',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsProvider>();
    final caseTypes = settings.caseTypes;
    if (!caseTypes.contains(_caseType) && caseTypes.isNotEmpty) {
      caseTypes.add(_caseType);
    }
    final folders = settings.caseFolders;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل القضية' : 'إضافة قضية جديدة'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            TextFormField(
              controller: _numberCtrl,
              decoration: const InputDecoration(
                labelText: 'رقم القضية *',
                hintText: 'مثال: 142/2026/ت',
                prefixIcon: Icon(Icons.confirmation_number_outlined),
              ),
              validator: (v) => Validators.requiredField(v, 'رقم القضية'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _partiesCtrl,
              decoration: const InputDecoration(
                labelText: 'الموكل / الأطراف *',
                hintText: 'مثال: شركة الأفق ضد مؤسسة النور',
                prefixIcon: Icon(Icons.people_outline_rounded),
              ),
              validator: (v) => Validators.requiredField(v, 'اسم الموكل أو الأطراف'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _courtCtrl,
              decoration: const InputDecoration(
                labelText: 'المحكمة *',
                hintText: 'مثال: المحكمة التجارية',
                prefixIcon: Icon(Icons.account_balance_outlined),
              ),
              validator: (v) => Validators.requiredField(v, 'اسم المحكمة'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: caseTypes.contains(_caseType) ? _caseType : caseTypes.first,
              decoration: const InputDecoration(
                labelText: 'نوع القضية',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: caseTypes
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _caseType = val);
              },
            ),
            const SizedBox(height: 14),
            if (folders.isNotEmpty) ...[
              DropdownButtonFormField<String?>(
                initialValue: folders.contains(_folder) ? _folder : null,
                decoration: const InputDecoration(
                  labelText: 'المجلد (اختياري)',
                  prefixIcon: Icon(Icons.folder_outlined),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('بدون مجلد'),
                  ),
                  ...folders.map(
                    (f) => DropdownMenuItem<String?>(value: f, child: Text(f)),
                  ),
                ],
                onChanged: (val) => setState(() => _folder = val),
              ),
              const SizedBox(height: 14),
            ],
            // Status segmented chips
            Text('حالة القضية', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: AppStrings.caseStatuses
                  .map((s) => ButtonSegment(value: s, label: Text(s)))
                  .toList(),
              selected: {_status},
              onSelectionChanged: (set) => setState(() => _status = set.first),
            ),
            const SizedBox(height: 18),
            // Next hearing date + reminder
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.event_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'موعد الجلسة القادمة',
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                _nextHearingDate == null
                                    ? 'لم يتم تحديد موعد بعد'
                                    : LegalDateUtils.formatDateTime(
                                        _nextHearingDate,
                                      ),
                                style: theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        if (_nextHearingDate != null)
                          IconButton(
                            tooltip: 'مسح التاريخ',
                            onPressed: () =>
                                setState(() => _nextHearingDate = null),
                            icon: const Icon(Icons.clear_rounded, size: 20),
                          ),
                        FilledButton.tonal(
                          onPressed: _pickHearingDate,
                          child: Text(_nextHearingDate == null ? 'تحديد' : 'تغيير'),
                        ),
                      ],
                    ),
                    if (_nextHearingDate != null) ...[
                      const SizedBox(height: 8),
                      const Divider(),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('تفعيل تذكير محلي قبل الجلسة'),
                        subtitle: Text(
                          'التنبيه قبل ${settings.reminderLeadHours} ساعة (يمكن التعديل من الإعدادات)',
                          style: theme.textTheme.bodySmall,
                        ),
                        value: _reminderEnabled,
                        onChanged: (v) => setState(() => _reminderEnabled = v),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            TagChipInput(
              tags: _tags,
              onChanged: (tags) => setState(() => _tags = tags),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'ملاحظات حرة وإجراءات مطلوبة',
                hintText: 'سجّل خلاصة المذكرات، المطلوب للجلسة القادمة، أو أي تفاصيل...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 18),
            AttachmentPickerSection(
              attachments: _attachments,
              ownerType: 'case',
              ownerId: widget.existingCase?.id ?? 0,
              onChanged: (list) => setState(() => _attachments = list),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(_isEditing ? 'حفظ التعديلات' : 'حفظ القضية'),
            ),
          ],
        ),
      ),
    );
  }
}
