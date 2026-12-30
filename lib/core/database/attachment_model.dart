/// Shared file/image attachment model linked to a Case or Decision.
class AttachmentModel {
  final int? id;
  final String ownerType; // 'case' or 'decision'
  final int ownerId;
  final String fileName;
  final String filePath;
  final String fileType; // 'pdf' or 'image'
  final int? sizeBytes;
  final DateTime createdAt;

  const AttachmentModel({
    this.id,
    required this.ownerType,
    required this.ownerId,
    required this.fileName,
    required this.filePath,
    required this.fileType,
    this.sizeBytes,
    required this.createdAt,
  });

  bool get isPdf => fileType.toLowerCase() == 'pdf';
  bool get isImage => fileType.toLowerCase() == 'image';

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'owner_type': ownerType,
      'owner_id': ownerId,
      'file_name': fileName,
      'file_path': filePath,
      'file_type': fileType,
      'size_bytes': sizeBytes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AttachmentModel.fromMap(Map<String, dynamic> map) {
    return AttachmentModel(
      id: map['id'] as int?,
      ownerType: map['owner_type'] as String? ?? 'case',
      ownerId: map['owner_id'] as int? ?? 0,
      fileName: map['file_name'] as String? ?? '',
      filePath: map['file_path'] as String? ?? '',
      fileType: map['file_type'] as String? ?? 'pdf',
      sizeBytes: map['size_bytes'] as int?,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  AttachmentModel copyWith({
    int? id,
    String? ownerType,
    int? ownerId,
    String? fileName,
    String? filePath,
    String? fileType,
    int? sizeBytes,
    DateTime? createdAt,
  }) {
    return AttachmentModel(
      id: id ?? this.id,
      ownerType: ownerType ?? this.ownerType,
      ownerId: ownerId ?? this.ownerId,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      fileType: fileType ?? this.fileType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
