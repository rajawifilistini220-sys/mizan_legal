import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/app_colors.dart';
import '../database/attachment_model.dart';
import '../services/attachment_service.dart';
import '../utils/date_utils.dart';

/// Manages picking, previewing, opening, and removing PDF & image attachments.
class AttachmentPickerSection extends StatelessWidget {
  const AttachmentPickerSection({
    super.key,
    required this.attachments,
    required this.ownerType,
    required this.ownerId,
    required this.onChanged,
  });

  final List<AttachmentModel> attachments;
  final String ownerType;
  final int ownerId;
  final ValueChanged<List<AttachmentModel>> onChanged;

  Future<void> _pickPdf(BuildContext context) async {
    try {
      final added = await AttachmentService.instance.pickPdfFiles(
        ownerType: ownerType,
        ownerId: ownerId,
      );
      if (added.isNotEmpty) {
        onChanged([...attachments, ...added]);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر إرفاق ملف PDF: $e')),
        );
      }
    }
  }

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    try {
      final added = await AttachmentService.instance.pickImage(
        ownerType: ownerType,
        ownerId: ownerId,
        source: source,
      );
      if (added != null) {
        onChanged([...attachments, added]);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر إرفاق الصورة: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('المرفقات (PDF / صور)', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => _pickPdf(context),
              icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
              label: const Text('إرفاق PDF'),
            ),
            OutlinedButton.icon(
              onPressed: () => _pickImage(context, ImageSource.gallery),
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              label: const Text('من المعرض'),
            ),
            OutlinedButton.icon(
              onPressed: () => _pickImage(context, ImageSource.camera),
              icon: const Icon(Icons.camera_alt_outlined, size: 18),
              label: const Text('تصوير مستند'),
            ),
          ],
        ),
        if (attachments.isNotEmpty) ...[
          const SizedBox(height: 12),
          ...attachments.map(
            (att) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AttachmentTile(
                attachment: att,
                onDelete: () {
                  AttachmentService.instance.deleteLocalFile(att.filePath);
                  onChanged(
                    attachments
                        .where((item) => item.filePath != att.filePath)
                        .toList(),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Reusable card tile for displaying and opening an attachment in detail/form screens.
class AttachmentTile extends StatelessWidget {
  const AttachmentTile({
    super.key,
    required this.attachment,
    this.onDelete,
  });

  final AttachmentModel attachment;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sizeText = LegalDateUtils.formatFileSize(attachment.sizeBytes);
    final fileExists = File(attachment.filePath).existsSync();

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final res = await AttachmentService.instance.openAttachment(attachment);
          if (res.type.name != 'done' && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('تعذر فتح الملف: ${res.message}')),
            );
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Row(
            children: [
              if (attachment.isImage && fileExists)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(attachment.filePath),
                    width: 42,
                    height: 42,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _buildIconBox(theme),
                  ),
                )
              else
                _buildIconBox(theme),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attachment.fileName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      [
                        attachment.isPdf ? 'مستند PDF' : 'صورة',
                        if (sizeText.isNotEmpty) sizeText,
                      ].join(' • '),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (onDelete != null)
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'إزالة المرفق',
                  icon: Icon(
                    Icons.close_rounded,
                    color: theme.colorScheme.error,
                    size: 20,
                  ),
                )
              else
                Icon(
                  Icons.open_in_new_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconBox(ThemeData theme) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: attachment.isPdf
            ? AppColors.danger.withValues(alpha: 0.1)
            : AppColors.gold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        attachment.isPdf ? Icons.picture_as_pdf_rounded : Icons.image_outlined,
        color: attachment.isPdf ? AppColors.danger : AppColors.gold,
        size: 22,
      ),
    );
  }
}
