import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/database/attachment_model.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/attachment_picker_section.dart';
import '../../../core/widgets/tag_chip_input.dart';
import '../../settings/presentation/settings_provider.dart';
import '../data/decision_model.dart';
import 'decisions_provider.dart';

/// Create / Edit form for court rulings and judicial precedents.
class DecisionFormScreen extends StatefulWidget {
  const DecisionFormScreen({super.key, this.existingDecision});

  final LegalDecision? existingDecision;

  @override
  State<DecisionFormScreen> createState() => _DecisionFormScreenState();
}

class _DecisionFormScreenState extends State<DecisionFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _numberCtrl;
  late final TextEditingController _courtCtrl;
  late final TextEditingController _principleCtrl;
  late final TextEditingController _notesCtrl;

  String? _category;
  DateTime? _decisionDate;
  late List<String> _tags;
  late List<AttachmentModel> _attachments;
  bool _isSaving = false;

  bool get _isEditing => widget.existingDecision != null;

  @override
  void initState() {
    super.initState();
    final d = widget.existingDecision;
    _titleCtrl = TextEditingController(text: d?.title ?? '');
    _numberCtrl = TextEditingController(text: d?.decisionNumber ?? '');
    _courtCtrl = TextEditingController(text: d?.issuingCourt ?? '');
    _principleCtrl = TextEditingController(text: d?.legalPrinciple ?? '');
    _notesCtrl = TextEditingController(text: d?.notes ?? '');
    _category = d?.category ?? AppStrings.defaultDecisionCategories.first;
    _decisionDate = d?.decisionDate;
    _tags = List<String>.from(d?.tags ?? const []);
    _attachments = List<AttachmentModel>.from(d?.attachments ?? const []);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _numberCtrl.dispose();
    _courtCtrl.dispose();
    _principleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _decisionDate ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
      locale: const Locale('ar'),
    );
    if (picked != null) {
      setState(() => _decisionDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final now = DateTime.now();
      final model = LegalDecision(
        id: widget.existingDecision?.id,
        title: _titleCtrl.text.trim(),
        decisionNumber: _numberCtrl.text.trim(),
        issuingCourt: _courtCtrl.text.trim(),
        decisionDate: _decisionDate,
        legalPrinciple: _principleCtrl.text.trim(),
        category: _category,
        tags: _tags,
        notes: _notesCtrl.text.trim(),
        attachments: _attachments,
        createdAt: widget.existingDecision?.createdAt ?? now,
        updatedAt: now,
      );

      final provider = context.read<DecisionsProvider>();
      if (_isEditing) {
        await provider.updateDecision(model);
      } else {
        await provider.addDecision(model);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing ? 'تم تحديث القرار بنجاح' : 'تمت أرشفة القرار بنجاح',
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
    final categories = settings.decisionCategories;
    if (_category != null && !categories.contains(_category)) {
      categories.add(_category!);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'تعديل القرار' : 'إضافة قرار / سابقة قضائية'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'عنوان القرار / الفكرة الرئيسية *',
                hintText: 'مثال: مسؤولية البائع عن العيوب الخفية',
                prefixIcon: Icon(Icons.title_rounded),
              ),
              validator: (v) => Validators.requiredField(v, 'عنوان القرار'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _numberCtrl,
              decoration: const InputDecoration(
                labelText: 'رقم القرار *',
                hintText: 'مثال: 1245/1',
                prefixIcon: Icon(Icons.tag_rounded),
              ),
              validator: (v) => Validators.requiredField(v, 'رقم القرار'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _courtCtrl,
              decoration: const InputDecoration(
                labelText: 'المحكمة المصدرة *',
                hintText: 'مثال: محكمة النقض - الغرفة المدنية',
                prefixIcon: Icon(Icons.account_balance_outlined),
              ),
              validator: (v) => Validators.requiredField(v, 'المحكمة المصدرة'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _category != null && categories.contains(_category)
                  ? _category
                  : categories.first,
              decoration: const InputDecoration(
                labelText: 'التصنيف',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) => setState(() => _category = val),
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.calendar_today_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: const Text('تاريخ صدور القرار'),
                subtitle: Text(
                  _decisionDate == null
                      ? 'غير محدد'
                      : LegalDateUtils.formatDate(_decisionDate),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_decisionDate != null)
                      IconButton(
                        tooltip: 'مسح',
                        onPressed: () => setState(() => _decisionDate = null),
                        icon: const Icon(Icons.clear_rounded, size: 20),
                      ),
                    FilledButton.tonal(
                      onPressed: _pickDate,
                      child: Text(_decisionDate == null ? 'تحديد' : 'تغيير'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _principleCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'المبدأ القانوني / الملخص *',
                hintText: 'اكتب القاعدة أو المبدأ الذي قررته المحكمة...',
                alignLabelWithHint: true,
              ),
              validator: (v) =>
                  Validators.requiredField(v, 'المبدأ القانوني أو الملخص'),
            ),
            const SizedBox(height: 18),
            TagChipInput(
              tags: _tags,
              onChanged: (tags) => setState(() => _tags = tags),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'ملاحظات شخصية (اختياري)',
                hintText: 'كيف يفيدك هذا القرار في قضاياك؟',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 18),
            AttachmentPickerSection(
              attachments: _attachments,
              ownerType: 'decision',
              ownerId: widget.existingDecision?.id ?? 0,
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
              label: Text(_isEditing ? 'حفظ التعديلات' : 'حفظ القرار'),
            ),
          ],
        ),
      ),
    );
  }
}
