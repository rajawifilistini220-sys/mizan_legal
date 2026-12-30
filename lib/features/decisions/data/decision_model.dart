import 'dart:convert';

import '../../../core/database/attachment_model.dart';

/// Court ruling / judicial precedent entity stored locally in SQLite.
class LegalDecision {
  final int? id;
  final String title;
  final String decisionNumber;
  final String issuingCourt;
  final DateTime? decisionDate;
  final String legalPrinciple;
  final String? category;
  final List<String> tags;
  final String notes;
  final List<AttachmentModel> attachments;
  final DateTime createdAt;
  final DateTime updatedAt;

  const LegalDecision({
    this.id,
    required this.title,
    required this.decisionNumber,
    required this.issuingCourt,
    this.decisionDate,
    required this.legalPrinciple,
    this.category,
    this.tags = const [],
    this.notes = '',
    this.attachments = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'decision_number': decisionNumber,
      'issuing_court': issuingCourt,
      'decision_date': decisionDate?.toIso8601String(),
      'legal_principle': legalPrinciple,
      'category': category,
      'tags': jsonEncode(tags),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory LegalDecision.fromMap(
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

    final rawDate = map['decision_date'] as String?;
    return LegalDecision(
      id: map['id'] as int?,
      title: map['title'] as String? ?? '',
      decisionNumber: map['decision_number'] as String? ?? '',
      issuingCourt: map['issuing_court'] as String? ?? '',
      decisionDate:
          rawDate != null && rawDate.isNotEmpty
              ? DateTime.tryParse(rawDate)
              : null,
      legalPrinciple: map['legal_principle'] as String? ?? '',
      category: map['category'] as String?,
      tags: parsedTags,
      notes: map['notes'] as String? ?? '',
      attachments: attachments,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  LegalDecision copyWith({
    int? id,
    String? title,
    String? decisionNumber,
    String? issuingCourt,
    DateTime? decisionDate,
    bool clearDecisionDate = false,
    String? legalPrinciple,
    String? category,
    bool clearCategory = false,
    List<String>? tags,
    String? notes,
    List<AttachmentModel>? attachments,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LegalDecision(
      id: id ?? this.id,
      title: title ?? this.title,
      decisionNumber: decisionNumber ?? this.decisionNumber,
      issuingCourt: issuingCourt ?? this.issuingCourt,
      decisionDate:
          clearDecisionDate ? null : (decisionDate ?? this.decisionDate),
      legalPrinciple: legalPrinciple ?? this.legalPrinciple,
      category: clearCategory ? null : (category ?? this.category),
      tags: tags ?? this.tags,
      notes: notes ?? this.notes,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
