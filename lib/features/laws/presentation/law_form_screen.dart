import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/database/attachment_model.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/attachment_picker_section.dart';
import '../../../core/widgets/tag_chip_input.dart';
import '../../settings/presentation/settings_provider.dart';
import '../data/law_model.dart';
import 'laws_provider.dart';

/// Create / Edit form for legislation articles or imported PDF law codes.
class LawFormScreen extends StatefulWidget {
  const LawFormScreen({
    super.key,
    this.existingArticle,
    this.initialLawName,
    this.initialAttachments,
  });

  final LegalArticle? existingArticle;
  final String? initialLawName;
  final List<AttachmentModel>? initialAttachments;

  @override
  State<LawFormScreen> createState() => _LawFormScreenState();
}

class _LawFormScreenState extends State<LawFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _lawNameCtrl;
  late final TextEditingController _articleNumCtrl;
  late final TextEditingController _articleTextCtrl;
  late final TextEditingController _notesCtrl;

  late String _category;
  late List<String> _tags;
  late List<AttachmentModel> _attachments;
  bool _isSaving = false;

  bool get _isEditing => widget.existingArticle != null;

  @override
  void initState() {
    super.initState();
    final l = widget.existingArticle;
    _lawNameCtrl = TextEditingController(
      text: l?.lawName ?? widget.initialLawName ?? '',
    );
    _articleNumCtrl = TextEditingController(
      text: l?.articleNumber ??
          ((widget.initialAttachments?.isNotEmpty ?? false) ? 'ملف PDF' : ''),
    );
    _articleTextCtrl = TextEditingController(text: l?.articleText ?? '');
    _notesCtrl = TextEditingController(text: l?.personalNotes ?? '');
    _category = l?.category ?? AppStrings.defaultLawCategories.first;
    _tags = List<String>.from(l?.tags ?? const []);
    _attachments = List<AttachmentModel>.from(
      l?.attachments ?? widget.initialAttachments ?? const [],
    );
  }

  @override
  void dispose() {
    _lawNameCtrl.dispose();
    _articleNumCtrl.dispose();
    _articleTextCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final now = DateTime.now();
      final articleNum = _articleNumCtrl.text.trim().isEmpty &&
              _attachments.isNotEmpty
          ? 'ملف PDF'
          : _articleNumCtrl.text.trim();

      final model = LegalArticle(
        id: widget.existingArticle?.id,
        lawName: _lawNameCtrl.text.trim(),
        articleNumber: articleNum,
        articleText: _articleTextCtrl.text.trim(),
        personalNotes: _notesCtrl.text.trim(),
        category: _category,
        tags: _tags,
        attachments: _attachments,
        createdAt: widget.existingArticle?.createdAt ?? now,
        updatedAt: now,
      );

      final provider = context.read<LawsProvider>();
      if (_isEditing) {
        await provider.updateLaw(model);
      } else {
        await provider.addLaw(model);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'تم تحديث النص القانوني بنجاح'
                  : 'تم حفظ القانون بنجاح',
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
    final settings = context.watch<SettingsProvider>();
    final categories = settings.lawCategories;
    if (!categories.contains(_category)) {
      categories.add(_category);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? 'تعديل القانون'
              : (_attachments.isNotEmpty && _articleTextCtrl.text.isEmpty
                  ? 'حفظ قانون PDF'
                  : 'إضافة مادة أو قانون PDF'),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            TextFormField(
              controller: _lawNameCtrl,
              decoration: const InputDecoration(
                labelText: 'اسم القانون / المدونة *',
                hintText: 'مثال: قانون الالتزامات والعقود',
                prefixIcon: Icon(Icons.menu_book_outlined),
              ),
              validator: (v) =>
                  Validators.requiredField(v, 'اسم القانون أو المدونة'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _articleNumCtrl,
              decoration: InputDecoration(
                labelText: _attachments.isNotEmpty
                    ? 'رقم المادة أو وصف الملف (اختياري)'
                    : 'رقم المادة *',
                hintText: 'مثال: المادة 230 أو مدونة كاملة PDF',
                prefixIcon: const Icon(Icons.format_list_numbered_rtl_rounded),
              ),
              validator: (v) => _attachments.isNotEmpty
                  ? null
                  : Validators.requiredField(v, 'رقم المادة'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: categories.contains(_category)
                  ? _category
                  : categories.first,
              decoration: const InputDecoration(
                labelText: 'التصنيف',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _category = val);
              },
            ),
            const SizedBox(height: 18),
            AttachmentPickerSection(
              attachments: _attachments,
              ownerType: 'law',
              ownerId: widget.existingArticle?.id ?? 0,
              onChanged: (list) => setState(() => _attachments = list),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _articleTextCtrl,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: _attachments.isNotEmpty
                    ? 'نص المادة أو ملخص (اختياري مع وجود PDF)'
                    : 'نص المادة *',
                hintText:
                    'أدخل النص الرسمي للمادة القانونية أو اتركه فارغاً عند إرفاق ملف PDF...',
                alignLabelWithHint: true,
              ),
              validator: (v) => _attachments.isNotEmpty
                  ? null
                  : Validators.requiredField(v, 'نص المادة أو إرفاق ملف PDF'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'الشرح والملاحظات الشخصية (اختياري)',
                hintText: 'أضف تفسيرك العملي، الاستثناءات، أو ربطها بقضايا...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 18),
            TagChipInput(
              tags: _tags,
              onChanged: (tags) => setState(() => _tags = tags),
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
              label: Text(_isEditing ? 'حفظ التعديلات' : 'حفظ القانون'),
            ),
          ],
        ),
      ),
    );
  }
}
