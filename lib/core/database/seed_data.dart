import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../constants/app_strings.dart';

/// Optional realistic Arabic starter data so users immediately see the app's value.
abstract final class SeedData {
  static Future<void> insertInitialData(Database db) async {
    final now = DateTime.now();

    // Starter custom folders & categories
    final categories = [
      {
        'name': 'ملفات كبرى',
        'scope': 'folder',
        'color_hex': '#D97706',
        'created_at': now.toIso8601String(),
      },
      {
        'name': 'استشارات شركات',
        'scope': 'folder',
        'color_hex': '#1E293B',
        'created_at': now.toIso8601String(),
      },
    ];
    for (final cat in categories) {
      await db.insert(
        'custom_categories',
        cat,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    // Starter Cases
    final cases = [
      {
        'case_number': '142/2026/ت',
        'client_parties': 'شركة الأفق للتجارة ضد مؤسسة النور',
        'court': 'المحكمة التجارية',
        'case_type': 'تجاري',
        'next_hearing_date': now.add(const Duration(days: 2)).toIso8601String(),
        'reminder_enabled': 1,
        'status': AppStrings.statusOngoing,
        'folder': 'ملفات كبرى',
        'tags': jsonEncode(['عقد توريد', 'تعويض', 'مستعجل']),
        'notes':
            'تقديم مذكرة جوابية مرفقة بكشف الفواتير المصادق عليها وإشعار التوصل قبل موعد الجلسة.',
        'created_at': now.subtract(const Duration(days: 15)).toIso8601String(),
        'updated_at': now.toIso8601String(),
      },
      {
        'case_number': '88/2026/ع',
        'client_parties': 'أحمد بنعلي ضد شركة البناء الحديث',
        'court': 'المحكمة الابتدائية - الغرفة العقارية',
        'case_type': 'عقاري',
        'next_hearing_date': now.add(const Duration(days: 9)).toIso8601String(),
        'reminder_enabled': 1,
        'status': AppStrings.statusPostponed,
        'folder': 'ملفات كبرى',
        'tags': jsonEncode(['خبرة عقارية', 'تسليم']),
        'notes': 'تم تأجيل الملف لانتظار إيداع تقرير الخبير الهندسي المنتدب.',
        'created_at': now.subtract(const Duration(days: 30)).toIso8601String(),
        'updated_at': now.subtract(const Duration(days: 3)).toIso8601String(),
      },
      {
        'case_number': '305/2025/م',
        'client_parties': 'سلمى المنصوري ضد ورثة العبدي',
        'court': 'محكمة الاستئناف',
        'case_type': 'مدني',
        'next_hearing_date': null,
        'reminder_enabled': 0,
        'status': AppStrings.statusRuled,
        'folder': null,
        'tags': jsonEncode(['إلغاء بيع', 'حكم نهائي']),
        'notes': 'صدر حكم بتأييد الحكم الابتدائي مع تحميل الخاسر الصائر.',
        'created_at': now.subtract(const Duration(days: 90)).toIso8601String(),
        'updated_at': now.subtract(const Duration(days: 12)).toIso8601String(),
      },
    ];

    for (final c in cases) {
      await db.insert('cases', c);
    }

    // Starter Decisions / Precedents
    final decisions = [
      {
        'title': 'مسؤولية البائع عن العيوب الخفية في العقار',
        'decision_number': '1245/1',
        'issuing_court': 'محكمة النقض - الغرفة المدنية',
        'decision_date': DateTime(2025, 6, 18).toIso8601String(),
        'legal_principle':
            'لا يعفى البائع من ضمان العيب الخفي متى ثبت علمه به وقت البيع، ويبطل كل شرط يقضي بالإعفاء من الضمان في حالة التدليس أو الإخفاء العمدي.',
        'category': 'قضاء مدني',
        'tags': jsonEncode(['عيب خفي', 'ضمان', 'بيع عقار']),
        'notes': 'مبدأ مهم يستشهد به في منازعات التسليم والمطابقة العقارية.',
        'created_at': now.subtract(const Duration(days: 20)).toIso8601String(),
        'updated_at': now.subtract(const Duration(days: 20)).toIso8601String(),
      },
      {
        'title': 'إثبات الدين التجاري بالفواتير الموقعة',
        'decision_number': '512/2',
        'issuing_court': 'محكمة النقض - الغرفة التجارية',
        'decision_date': DateTime(2024, 11, 4).toIso8601String(),
        'legal_principle':
            'الفواتير المقبولة صراحة أو ضمناً والمقرونة بأوراق التسليم تشكل حجة كافية لإثبات المديونية في المادة التجارية ما لم يثبت الطرف الآخر العكس.',
        'category': 'قضاء تجاري',
        'tags': jsonEncode(['إثبات', 'فواتير', 'مديونية']),
        'notes': 'يدعم موقف الموكل في القضية التجارية رقم 142/2026/ت.',
        'created_at': now.subtract(const Duration(days: 10)).toIso8601String(),
        'updated_at': now.subtract(const Duration(days: 10)).toIso8601String(),
      },
    ];

    for (final d in decisions) {
      await db.insert('decisions', d);
    }

    // Starter Laws / Codes
    final laws = [
      {
        'law_name': 'قانون الالتزامات والعقود',
        'article_number': 'المادة 230',
        'article_text':
            'الالتزامات التعاقدية المنشأة على وجه صحيح تقوم مقام القانون بالنسبة إلى منشئيها، ولا يجوز إلغاؤها إلا برضاهما معاً أو في الحالات المنصوص عليها في القانون.',
        'personal_notes':
            'قاعدة العقد شريعة المتعاقدين. يراعى دائماً ربطها بالاستثناءات القانونية كالقوة القاهرة والتعسف في استعمال الحق.',
        'category': 'القانون المدني',
        'tags': jsonEncode(['العقد', 'القوة الملزمة', 'التزامات']),
        'created_at': now.subtract(const Duration(days: 40)).toIso8601String(),
        'updated_at': now.subtract(const Duration(days: 40)).toIso8601String(),
      },
      {
        'law_name': 'قانون المسطرة المدنية',
        'article_number': 'المادة 31',
        'article_text':
            'ترفع الدعوى إلى المحكمة الابتدائية إما بمقال مكتوب موقع عليه من طرف المدعي أو وكيله، أو بتصريح يدلي به المدعي شخصياً ويحرر به أحد أعوان كتابة الضبط محضراً يوقع عليه.',
        'personal_notes':
            'التأكد دائماً من البيانات الإلزامية للمقال الافتتاحي لتجنب عدم قبول الدعوى شكلاً.',
        'category': 'قانون المسطرة المدنية',
        'tags': jsonEncode(['رفع الدعوى', 'شكليات', 'مقال افتتاحي']),
        'created_at': now.subtract(const Duration(days: 25)).toIso8601String(),
        'updated_at': now.subtract(const Duration(days: 25)).toIso8601String(),
      },
      {
        'law_name': 'مدونة التجارة',
        'article_number': 'المادة 334',
        'article_text':
            'تخضع المادة التجارية لحرية الإثبات، غير أنه يتعين الإثبات بالكتابة إذا نص القانون أو الاتفاق على ذلك.',
        'personal_notes':
            'مبدأ جوهري في نزاعات التوريد والفواتير غير الموقعة بالقبول الكامل.',
        'category': 'القانون التجاري',
        'tags': jsonEncode(['حرية الإثبات', 'تجاري', 'كتابة']),
        'created_at': now.subtract(const Duration(days: 14)).toIso8601String(),
        'updated_at': now.subtract(const Duration(days: 14)).toIso8601String(),
      },
    ];

    for (final l in laws) {
      await db.insert('laws', l);
    }
  }
}
