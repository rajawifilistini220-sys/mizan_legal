import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_legal/core/constants/app_strings.dart';
import 'package:mizan_legal/core/database/attachment_model.dart';
import 'package:mizan_legal/core/database/database_helper.dart';
import 'package:mizan_legal/core/services/backup_service.dart';
import 'package:mizan_legal/features/cases/data/case_model.dart';
import 'package:mizan_legal/features/cases/data/case_repository.dart';
import 'package:mizan_legal/features/decisions/data/decision_model.dart';
import 'package:mizan_legal/features/decisions/data/decision_repository.dart';
import 'package:mizan_legal/features/laws/data/law_model.dart';
import 'package:mizan_legal/features/laws/data/law_repository.dart';
import 'package:mizan_legal/features/settings/data/category_model.dart';
import 'package:mizan_legal/features/settings/data/category_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late Database db;
  late CaseRepository caseRepo;
  late DecisionRepository decisionRepo;
  late LawRepository lawRepo;
  late CategoryRepository categoryRepo;

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: DatabaseHelper.createSchema,
      ),
    );
    await DatabaseHelper.instance.setTestDatabase(db);
    caseRepo = CaseRepository();
    decisionRepo = DecisionRepository();
    lawRepo = LawRepository();
    categoryRepo = CategoryRepository();
  });

  tearDown(() async {
    await db.close();
  });

  test('Full CRUD for Cases including attachments and tags', () async {
    final now = DateTime.now();
    final insertedId = await caseRepo.insert(
      LegalCase(
        caseNumber: '99/2026/م',
        clientParties: 'موكل تجريبي ضد خصم',
        court: 'المحكمة الابتدائية',
        caseType: 'مدني',
        nextHearingDate: now.add(const Duration(days: 5)),
        status: AppStrings.statusOngoing,
        folder: 'ملفات هامة',
        tags: const ['تعويض', 'عقد'],
        notes: 'مذكرة افتتاحية جاهزة',
        attachments: [
          AttachmentModel(
            ownerType: 'case',
            ownerId: 0,
            fileName: 'claim.pdf',
            filePath: '/tmp/claim.pdf',
            fileType: 'pdf',
            sizeBytes: 2048,
            createdAt: now,
          ),
        ],
        createdAt: now,
        updatedAt: now,
      ),
    );

    final loaded = await caseRepo.getById(insertedId);
    expect(loaded, isNotNull);
    expect(loaded!.caseNumber, '99/2026/م');
    expect(loaded.tags, ['تعويض', 'عقد']);
    expect(loaded.attachments.length, 1);
    expect(loaded.attachments.first.fileName, 'claim.pdf');

    await caseRepo.update(
      loaded.copyWith(status: AppStrings.statusPostponed, notes: 'مؤجلة للخبرة'),
    );
    final updated = await caseRepo.getById(insertedId);
    expect(updated!.status, AppStrings.statusPostponed);
    expect(updated.notes, 'مؤجلة للخبرة');

    await caseRepo.delete(insertedId);
    expect(await caseRepo.getById(insertedId), isNull);
    expect(await caseRepo.getAll(), isEmpty);
  });

  test('Full CRUD for Decisions and Laws and Custom Categories', () async {
    final now = DateTime.now();

    final dId = await decisionRepo.insert(
      LegalDecision(
        title: 'مبدأ قانوني تجريبي',
        decisionNumber: '44/2',
        issuingCourt: 'محكمة النقض',
        legalPrinciple: 'العقد شريعة المتعاقدين.',
        category: 'قضاء مدني',
        tags: const ['عقد'],
        createdAt: now,
        updatedAt: now,
      ),
    );
    final decisions = await decisionRepo.getAll();
    expect(decisions.length, 1);
    expect(decisions.first.id, dId);

    final lId = await lawRepo.insert(
      LegalArticle(
        lawName: 'قانون الالتزامات',
        articleNumber: 'ملف PDF',
        articleText: '',
        personalNotes: 'نسخة كاملة بصيغة PDF',
        category: 'القانون المدني',
        tags: const ['التزامات', 'PDF'],
        attachments: [
          AttachmentModel(
            ownerType: 'law',
            ownerId: 0,
            fileName: 'obligations_code.pdf',
            filePath: '/tmp/obligations_code.pdf',
            fileType: 'pdf',
            sizeBytes: 4096,
            createdAt: now,
          ),
        ],
        createdAt: now,
        updatedAt: now,
      ),
    );
    final laws = await lawRepo.getAll();
    expect(laws.length, 1);
    expect(laws.first.id, lId);
    expect(laws.first.attachments.length, 1);
    expect(laws.first.attachments.first.fileName, 'obligations_code.pdf');

    await categoryRepo.insert(
      CustomCategory(name: 'قضايا التأمين', scope: 'case', createdAt: now),
    );
    final cats = await categoryRepo.getAll();
    expect(cats.length, 1);
    expect(cats.first.name, 'قضايا التأمين');
  });

  test('Seed data + JSON Backup export/import roundtrip', () async {
    await DatabaseHelper.instance.seedIfEmpty();
    final initialCases = await caseRepo.getAll();
    final initialDecisions = await decisionRepo.getAll();
    final initialLaws = await lawRepo.getAll();
    expect(initialCases.length, 3);
    expect(initialDecisions.length, 2);
    expect(initialLaws.length, 3);

    final backupJson = await BackupService.instance.buildBackupJson();
    final decoded = jsonDecode(backupJson) as Map<String, dynamic>;
    expect(decoded['app'], 'mizan_legal');

    // Wipe and restore
    await db.delete('cases');
    await db.delete('decisions');
    await db.delete('laws');
    expect(await caseRepo.getAll(), isEmpty);

    final result = await BackupService.instance.importFromJsonString(
      backupJson,
      replaceExisting: true,
    );
    expect(result.casesCount, 3);
    expect(result.decisionsCount, 2);
    expect(result.lawsCount, 3);

    expect((await caseRepo.getAll()).length, 3);
    expect((await decisionRepo.getAll()).length, 2);
    expect((await lawRepo.getAll()).length, 3);
  });

  test('Rejects invalid JSON backup payload', () async {
    expect(
      () => BackupService.instance.importFromJsonString('{"app":"other"}'),
      throwsFormatException,
    );
  });
}
