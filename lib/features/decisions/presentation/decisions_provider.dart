import 'package:flutter/foundation.dart';

import '../../../core/services/attachment_service.dart';
import '../data/decision_model.dart';
import '../data/decision_repository.dart';

class DecisionsProvider extends ChangeNotifier {
  DecisionsProvider({DecisionRepository? repository})
      : _repository = repository ?? DecisionRepository();

  final DecisionRepository _repository;

  List<LegalDecision> _decisions = [];
  bool _isLoading = false;
  String? _categoryFilter;

  List<LegalDecision> get allDecisions => List.unmodifiable(_decisions);
  bool get isLoading => _isLoading;
  String? get categoryFilter => _categoryFilter;

  List<LegalDecision> get filteredDecisions {
    if (_categoryFilter == null) return _decisions;
    return _decisions.where((d) => d.category == _categoryFilter).toList();
  }

  void setCategoryFilter(String? category) {
    _categoryFilter = category;
    notifyListeners();
  }

  Future<void> loadDecisions() async {
    _isLoading = true;
    notifyListeners();
    try {
      _decisions = await _repository.getAll();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addDecision(LegalDecision decision) async {
    await _repository.insert(decision);
    await loadDecisions();
  }

  Future<void> updateDecision(LegalDecision decision) async {
    await _repository.update(decision);
    await loadDecisions();
  }

  Future<void> deleteDecision(LegalDecision decision) async {
    final id = decision.id;
    if (id == null) return;
    for (final att in decision.attachments) {
      await AttachmentService.instance.deleteLocalFile(att.filePath);
    }
    await _repository.delete(id);
    await loadDecisions();
  }

  List<LegalDecision> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return _decisions.where((d) {
      return d.title.toLowerCase().contains(q) ||
          d.decisionNumber.toLowerCase().contains(q) ||
          d.issuingCourt.toLowerCase().contains(q) ||
          d.legalPrinciple.toLowerCase().contains(q) ||
          (d.category?.toLowerCase().contains(q) ?? false) ||
          d.notes.toLowerCase().contains(q) ||
          d.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }
}
