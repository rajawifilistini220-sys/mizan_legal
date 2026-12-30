import 'package:flutter/material.dart';

/// Interactive tag editor allowing users to add and remove custom tags.
class TagChipInput extends StatefulWidget {
  const TagChipInput({
    super.key,
    required this.tags,
    required this.onChanged,
    this.label = 'الوسوم (Tags)',
    this.hint = 'أضف وسماً واضغط إدخال أو زر +',
  });

  final List<String> tags;
  final ValueChanged<List<String>> onChanged;
  final String label;
  final String hint;

  @override
  State<TagChipInput> createState() => _TagChipInputState();
}

class _TagChipInputState extends State<TagChipInput> {
  final TextEditingController _controller = TextEditingController();

  void _addTag() {
    final raw = _controller.text.trim().replaceFirst('#', '').trim();
    if (raw.isEmpty) return;
    if (!widget.tags.contains(raw)) {
      widget.onChanged([...widget.tags, raw]);
    }
    _controller.clear();
  }

  void _removeTag(String tag) {
    widget.onChanged(widget.tags.where((t) => t != tag).toList());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _addTag(),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  prefixIcon: const Icon(Icons.tag_rounded, size: 20),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              onPressed: _addTag,
              tooltip: 'إضافة وسم',
              icon: const Icon(Icons.add_rounded),
              style: IconButton.styleFrom(
                minimumSize: const Size(48, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        if (widget.tags.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.tags
                .map(
                  (tag) => InputChip(
                    label: Text('#$tag'),
                    onDeleted: () => _removeTag(tag),
                    deleteIconColor: theme.colorScheme.onSurfaceVariant,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}
