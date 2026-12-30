/// User-defined custom category or folder for flexible legal organization.
class CustomCategory {
  final int? id;
  final String name;
  final String scope; // 'case' | 'decision' | 'law' | 'folder'
  final String colorHex;
  final DateTime createdAt;

  const CustomCategory({
    this.id,
    required this.name,
    required this.scope,
    this.colorHex = '#1E293B',
    required this.createdAt,
  });

  static String scopeLabel(String scope) {
    switch (scope) {
      case 'case':
        return 'نوع قضية';
      case 'decision':
        return 'تصنيف قرار';
      case 'law':
        return 'تصنيف قانون';
      case 'folder':
        return 'مجلد قضايا';
      default:
        return 'عام';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'scope': scope,
      'color_hex': colorHex,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory CustomCategory.fromMap(Map<String, dynamic> map) {
    return CustomCategory(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      scope: map['scope'] as String? ?? 'case',
      colorHex: map['color_hex'] as String? ?? '#1E293B',
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
