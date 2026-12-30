import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_strings.dart';
import '../data/category_model.dart';
import '../data/category_repository.dart';

/// Persists theme mode, hearing reminder lead time, and custom categories/folders.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider({CategoryRepository? categoryRepository})
      : _categoryRepository = categoryRepository ?? CategoryRepository();

  static const _themeKey = 'theme_mode';
  static const _leadHoursKey = 'reminder_lead_hours';

  final CategoryRepository _categoryRepository;

  ThemeMode _themeMode = ThemeMode.light;
  int _reminderLeadHours = 24;
  List<CustomCategory> _customCategories = [];

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  int get reminderLeadHours => _reminderLeadHours;
  List<CustomCategory> get customCategories =>
      List.unmodifiable(_customCategories);

  List<String> get caseTypes => _mergeUnique(
        AppStrings.defaultCaseTypes,
        _customCategories.where((c) => c.scope == 'case').map((c) => c.name),
      );

  List<String> get decisionCategories => _mergeUnique(
        AppStrings.defaultDecisionCategories,
        _customCategories
            .where((c) => c.scope == 'decision')
            .map((c) => c.name),
      );

  List<String> get lawCategories => _mergeUnique(
        AppStrings.defaultLawCategories,
        _customCategories.where((c) => c.scope == 'law').map((c) => c.name),
      );

  List<String> get caseFolders => _customCategories
      .where((c) => c.scope == 'folder')
      .map((c) => c.name)
      .toList();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final rawTheme = prefs.getString(_themeKey);
    if (rawTheme == 'dark') {
      _themeMode = ThemeMode.dark;
    } else if (rawTheme == 'system') {
      _themeMode = ThemeMode.system;
    } else {
      _themeMode = ThemeMode.light;
    }

    _reminderLeadHours = prefs.getInt(_leadHoursKey) ?? 24;
    await loadCategories();
  }

  Future<void> loadCategories() async {
    _customCategories = await _categoryRepository.getAll();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final raw = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
    await prefs.setString(_themeKey, raw);
  }

  Future<void> toggleTheme() {
    return setThemeMode(isDarkMode ? ThemeMode.light : ThemeMode.dark);
  }

  Future<void> setReminderLeadHours(int hours) async {
    _reminderLeadHours = hours;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_leadHoursKey, hours);
  }

  Future<void> addCustomCategory({
    required String name,
    required String scope,
    String colorHex = '#1E293B',
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    await _categoryRepository.insert(
      CustomCategory(
        name: trimmed,
        scope: scope,
        colorHex: colorHex,
        createdAt: DateTime.now(),
      ),
    );
    await loadCategories();
  }

  Future<void> deleteCustomCategory(int id) async {
    await _categoryRepository.delete(id);
    await loadCategories();
  }

  List<String> _mergeUnique(List<String> base, Iterable<String> extra) {
    final seen = <String>{};
    final result = <String>[];
    for (final item in [...base, ...extra]) {
      final clean = item.trim();
      if (clean.isNotEmpty && seen.add(clean)) {
        result.add(clean);
      }
    }
    return result;
  }
}
