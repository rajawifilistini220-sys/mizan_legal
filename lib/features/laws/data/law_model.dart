import 'dart:convert';

import '../../../core/database/attachment_model.dart';

/// Legislation / law article entity stored locally in SQLite.
class LegalArticle {
  final int? id;
  final String lawName;
  final String articleNumber;
  final String articleText;
  final String personalNotes;
  final String category;
  final List<String> tags;
  final List<AttachmentModel> attachments;
  final DateTime createdAt;
  final DateTime updatedAt;

  const LegalArticle({
    this.id,
    required this.lawName,
    required this.articleNumber,
    required this.articleText,
    this.personalNotes = '',
    required this.category,
    this.tags = const [],
    this.attachments = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'law_name': lawName,
      'article_number': articleNumber,
      'article_text': articleText,
      'personal_notes': personalNotes,
      'category': category,
      'tags': jsonEncode(tags),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory LegalArticle.fromMap(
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

    return LegalArticle(
      id: map['id'] as int?,
      lawName: map['law_name'] as String? ?? '',
      articleNumber: map['article_number'] as String? ?? '',
      articleText: map['article_text'] as String? ?? '',
      personalNotes: map['personal_notes'] as String? ?? '',
      category: map['category'] as String? ?? '',
      tags: parsedTags,
      attachments: attachments,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  LegalArticle copyWith({
    int? id,
    String? lawName,
    String? articleNumber,
    String? articleText,
    String? personalNotes,
    String? category,
    List<String>? tags,
    List<AttachmentModel>? attachments,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LegalArticle(
      id: id ?? this.id,
      lawName: lawName ?? this.lawName,
      articleNumber: articleNumber ?? this.articleNumber,
      articleText: articleText ?? this.articleText,
      personalNotes: personalNotes ?? this.personalNotes,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
