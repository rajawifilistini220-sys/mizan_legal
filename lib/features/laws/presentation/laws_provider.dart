import 'package:flutter/foundation.dart';

import '../../../core/services/attachment_service.dart';
import '../data/law_model.dart';
import '../data/law_repository.dart';

class LawsProvider extends ChangeNotifier {
  LawsProvider({LawRepository? repository})
      : _repository = repository ?? LawRepository();

  final LawRepository _repository;

  List<LegalArticle> _laws = [];
  bool _isLoading = false;
  String? _categoryFilter;

  List<LegalArticle> get allLaws => List.unmodifiable(_laws);
  bool get isLoading => _isLoading;
  String? get categoryFilter => _categoryFilter;

  List<LegalArticle> get filteredLaws {
    if (_categoryFilter == null) return _laws;
    return _laws.where((l) => l.category == _categoryFilter).toList();
  }

  void setCategoryFilter(String? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  Future<void> loadLaws() async {
    _isLoading = true;
    notifyListeners();
    try {
      _laws = await _repository.getAll();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addLaw(LegalArticle article) async {
    await _repository.insert(article);
    await loadLaws();
  }

  Future<void> updateLaw(LegalArticle article) async {
    await _repository.update(article);
    await loadLaws();
  }

  Future<void> deleteLaw(LegalArticle article) async {
    final id = article.id;
    if (id == null) return;
    for (final att in article.attachments) {
      await AttachmentService.instance.deleteLocalFile(att.filePath);
    }
    await _repository.delete(id);
    await loadLaws();
  }

  List<LegalArticle> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return _laws.where((l) {
      return l.lawName.toLowerCase().contains(q) ||
          l.articleNumber.toLowerCase().contains(q) ||
          l.articleText.toLowerCase().contains(q) ||
          l.personalNotes.toLowerCase().contains(q) ||
          l.category.toLowerCase().contains(q) ||
          l.tags.any((t) => t.toLowerCase().contains(q)) ||
          l.attachments.any((a) => a.fileName.toLowerCase().contains(q));
    }).toList();
  }
}
