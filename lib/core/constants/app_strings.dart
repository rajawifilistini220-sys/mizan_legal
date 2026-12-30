/// Centralized Arabic labels and defaults for the Mizan legal organizer app.
abstract final class AppStrings {
  static const String appName = 'ميزان';
  static const String appSubtitle = 'المنظم القانوني الشخصي';

  // Navigation Tabs
  static const String tabCases = 'القضايا';
  static const String tabDecisions = 'القرارات';
  static const String tabLaws = 'القوانين';

  // Case Statuses
  static const String statusOngoing = 'جارية';
  static const String statusPostponed = 'مؤجلة';
  static const String statusRuled = 'محكومة';

  static const List<String> caseStatuses = [
    statusOngoing,
    statusPostponed,
    statusRuled,
  ];

  // Default Categories / Types
  static const List<String> defaultCaseTypes = [
    'مدني',
    'تجاري',
    'جنائي',
    'أسري / أحوال شخصية',
    'إداري',
    'عمالي',
    'عقاري',
    'تنفيذ',
  ];

  static const List<String> defaultDecisionCategories = [
    'قضاء مدني',
    'قضاء تجاري',
    'قضاء جنائي',
    'قضاء إداري',
    'قضاء أسري',
    'قضاء دستوري',
    'مبادئ عامة',
  ];

  static const List<String> defaultLawCategories = [
    'القانون المدني',
    'القانون التجاري',
    'قانون العقوبات / الجنائي',
    'قانون المسطرة المدنية',
    'قانون المسطرة الجنائية',
    'قانون الأسرة',
    'القانون الإداري',
    'قانون العمل',
    'الدستور',
  ];

  // Actions
  static const String addNew = 'إضافة جديد';
  static const String save = 'حفظ';
  static const String cancel = 'إلغاء';
  static const String delete = 'حذف';
  static const String edit = 'تعديل';
  static const String searchHint = 'ابحث في القضايا، القرارات، القوانين أو الوسوم...';
  static const String settings = 'الإعدادات والتنظيم';
}
