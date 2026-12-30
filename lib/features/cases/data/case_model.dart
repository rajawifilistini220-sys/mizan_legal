import 'dart:convert';

import '../../../core/constants/app_strings.dart';
import '../../../core/database/attachment_model.dart';

/// Legal case entity stored locally in SQLite.
class LegalCase {
  final int? id;
  final String caseNumber;
  final String clientParties;
  final String court;
  final String caseType;
  final DateTime? nextHearingDate;
  final bool reminderEnabled;
  final String status; // جارية | مؤجلة | محكومة
  final String? folder;
  final List<String> tags;
  final String notes;
  final List<AttachmentModel> attachments;
  final DateTime createdAt;
  final DateTime updatedAt;

  const LegalCase({
    this.id,
    required this.caseNumber,
    required this.clientParties,
    required this.court,
    required this.caseType,
    this.nextHearingDate,
    this.reminderEnabled = true,
    this.status = AppStrings.statusOngoing,
    this.folder,
    this.tags = const [],
    this.notes = '',
    this.attachments = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'case_number': caseNumber,
      'client_parties': clientParties,
      'court': court,
      'case_type': caseType,
      'next_hearing_date': nextHearingDate?.toIso8601String(),
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'status': status,
      'folder': folder,
      'tags': jsonEncode(tags),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory LegalCase.fromMap(
    Map<String, dynamic> map, {
    List<AttachmentModel> attachments = const [],
  }) {
    List<String> parsedTags = [];
    final rawTags = map['tags'] as String?;
    if (rawTags != null && rawTags.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawTags);
        if (decoded is List) {
          parsedTags = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {}
    }

    final rawHearing = map['next_hearing_date'] as String?;
    return LegalCase(
      id: map['id'] as int?,
      caseNumber: map['case_number'] as String? ?? '',
      clientParties: map['client_parties'] as String? ?? '',
      court: map['court'] as String? ?? '',
      caseType: map['case_type'] as String? ?? '',
      nextHearingDate:
          rawHearing != null && rawHearing.isNotEmpty
              ? DateTime.tryParse(rawHearing)
              : null,
      reminderEnabled: (map['reminder_enabled'] as int? ?? 1) == 1,
      status: map['status'] as String? ?? AppStrings.statusOngoing,
      folder: map['folder'] as String?,
      tags: parsedTags,
      notes: map['notes'] as String? ?? '',
      attachments: attachments,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  LegalCase copyWith({
    int? id,
    String? caseNumber,
    String? clientParties,
    String? court,
    String? caseType,
    DateTime? nextHearingDate,
    bool clearHearingDate = false,
    bool? reminderEnabled,
    String? status,
    String? folder,
    bool clearFolder = false,
    List<String>? tags,
    String? notes,
    List<AttachmentModel>? attachments,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LegalCase(
      id: id ?? this.id,
      caseNumber: caseNumber ?? this.caseNumber,
      clientParties: clientParties ?? this.clientParties,
      court: court ?? this.court,
      caseType: caseType ?? this.caseType,
      nextHearingDate:
          clearHearingDate ? null : (nextHearingDate ?? this.nextHearingDate),
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      status: status ?? this.status,
      folder: clearFolder ? null : (folder ?? this.folder),
      tags: tags ?? this.tags,
      notes: notes ?? this.notes,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
