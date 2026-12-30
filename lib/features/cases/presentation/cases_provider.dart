import 'package:flutter/foundation.dart';

import '../../../core/services/attachment_service.dart';
import '../../../core/services/notification_service.dart';
import '../data/case_model.dart';
import '../data/case_repository.dart';

class CasesProvider extends ChangeNotifier {
  CasesProvider({CaseRepository? repository})
      : _repository = repository ?? CaseRepository();

  final CaseRepository _repository;

  List<LegalCase> _cases = [];
  bool _isLoading = false;
  String? _statusFilter; // null = all
  String? _folderFilter; // null = all
  int _reminderLeadHours = 24;

  List<LegalCase> get allCases => List.unmodifiable(_cases);
  bool get isLoading => _isLoading;
  String? get statusFilter => _statusFilter;
  String? get folderFilter => _folderFilter;

  int get ongoingCount => _cases.where((c) => c.status == 'جارية').length;
  int get postponedCount => _cases.where((c) => c.status == 'مؤجلة').length;
  int get ruledCount => _cases.where((c) => c.status == 'محكومة').length;

  List<LegalCase> get filteredCases {
    return _cases.where((c) {
      if (_statusFilter != null && c.status != _statusFilter) return false;
      if (_folderFilter != null && c.folder != _folderFilter) return false;
      return true;
    }).toList();
  }

  void setReminderLeadHours(int hours) {
    _reminderLeadHours = hours;
  }

  void setStatusFilter(String? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setFolderFilter(String? folder) {
    _folderFilter = folder;
    notifyListeners();
  }

  Future<void> loadCases() async {
    _isLoading = true;
    notifyListeners();
    try {
      _cases = await _repository.getAll();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<LegalCase> addCase(LegalCase legalCase) async {
    final newId = await _repository.insert(legalCase);
    final saved = (await _repository.getById(newId)) ??
        legalCase.copyWith(id: newId);
    await NotificationService.instance.scheduleCaseReminder(
      saved,
      leadHours: _reminderLeadHours,
    );
    await loadCases();
    return saved;
  }

  Future<void> updateCase(LegalCase legalCase) async {
    await _repository.update(legalCase);
    await NotificationService.instance.scheduleCaseReminder(
      legalCase,
      leadHours: _reminderLeadHours,
    );
    await loadCases();
  }

  Future<void> deleteCase(LegalCase legalCase) async {
    final id = legalCase.id;
    if (id == null) return;
    await NotificationService.instance.cancelCaseReminder(id);
    for (final att in legalCase.attachments) {
      await AttachmentService.instance.deleteLocalFile(att.filePath);
    }
    await _repository.delete(id);
    await loadCases();
  }

  Future<void> rescheduleReminders(int leadHours) async {
    _reminderLeadHours = leadHours;
    await NotificationService.instance.rescheduleAll(
      _cases,
      leadHours: leadHours,
    );
  }

  /// Fast local search across number, parties, court, type, folder, tags, notes.
  List<LegalCase> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return _cases.where((c) {
      return c.caseNumber.toLowerCase().contains(q) ||
          c.clientParties.toLowerCase().contains(q) ||
          c.court.toLowerCase().contains(q) ||
          c.caseType.toLowerCase().contains(q) ||
          (c.folder?.toLowerCase().contains(q) ?? false) ||
          c.notes.toLowerCase().contains(q) ||
          c.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }
}
