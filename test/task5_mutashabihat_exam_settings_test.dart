import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rafiq_al_sard/core/app_design.dart';
import 'package:rafiq_al_sard/database/migrations.dart';
import 'package:rafiq_al_sard/models/ayah.dart';
import 'package:rafiq_al_sard/models/mistake.dart';
import 'package:rafiq_al_sard/models/session.dart';
import 'package:rafiq_al_sard/providers/exam_provider.dart';
import 'package:rafiq_al_sard/providers/mistakes_provider.dart';
import 'package:rafiq_al_sard/providers/mutashabih_provider.dart';
import 'package:rafiq_al_sard/repositories/backup_service.dart';
import 'package:rafiq_al_sard/repositories/mistake_repository.dart';
import 'package:rafiq_al_sard/repositories/mutashabih_repository.dart';
import 'package:rafiq_al_sard/repositories/note_repository.dart';
import 'package:rafiq_al_sard/repositories/quran_repository.dart';
import 'package:rafiq_al_sard/repositories/session_repository.dart';
import 'package:rafiq_al_sard/repositories/settings_repository.dart';
import 'package:rafiq_al_sard/screens/exam/exam_result_screen.dart';
import 'package:rafiq_al_sard/screens/exam/exam_screen.dart';
import 'package:rafiq_al_sard/screens/exam/exam_setup_screen.dart';
import 'package:rafiq_al_sard/screens/mutashabihat/add_mutashabih_screen.dart';
import 'package:rafiq_al_sard/screens/mutashabihat/mutashabih_detail_screen.dart';
import 'package:rafiq_al_sard/screens/mutashabihat/mutashabih_exam_screen.dart';
import 'package:rafiq_al_sard/screens/mutashabihat/mutashabih_result_screen.dart';
import 'package:rafiq_al_sard/screens/mutashabihat/mutashabihat_screen.dart';
import 'package:rafiq_al_sard/screens/settings/settings_screen.dart';
import 'package:rafiq_al_sard/utils/quran_helpers.dart';
import 'package:rafiq_al_sard/widgets/search_dropdown.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeQuranRepository implements QuranRepository {
  final List<Ayah> ayat;

  _FakeQuranRepository(this.ayat);

  @override
  void clearCache() {}

  @override
  Future<List<Map<String, dynamic>>> getAllSurahs() async {
    final seen = <int, String>{};
    for (final a in ayat) {
      seen[a.sora] = a.soraName;
    }
    return seen.entries
        .map((e) => {'sora': e.key, 'sora_name': e.value})
        .toList();
  }

  @override
  Future<Ayah?> getAyah(int id) async {
    for (final a in ayat) {
      if (a.id == id) return a;
    }
    return null;
  }

  @override
  Future<List<int>> getAyatOfSora(int sora) async {
    return ayat.where((a) => a.sora == sora).map((a) => a.ayaNo).toList();
  }

  @override
  Future<List<Ayah>> getAyatOfSoraFull(int sora) async {
    return ayat.where((a) => a.sora == sora).toList();
  }

  @override
  Ayah? getCachedAyah(int id) {
    for (final a in ayat) {
      if (a.id == id) return a;
    }
    return null;
  }

  @override
  List<Ayah>? getCachedPage(int page) => null;

  @override
  Future<int?> getJozzStartPage(int jozz) async => null;

  @override
  Future<List<Ayah>> getPage(int page) async {
    return ayat.where((a) => a.page == page).toList();
  }

  @override
  Future<int?> getPageOfAyah(int sora, int ayahNo) async => null;

  @override
  Future<List<Map<String, dynamic>>> getSurahStartPages() async => [];
}

class _FakeSettingsRepository implements SettingsRepository {
  final Map<String, String> store = {};

  @override
  Future<String> getString(String key, String defaultValue) async =>
      store[key] ?? defaultValue;

  @override
  Future<void> setString(String key, String value) async {
    store[key] = value;
  }

  @override
  Future<int> getLastPage() async =>
      int.tryParse(store[SettingsRepository.keyLastPage] ?? '1') ?? 1;

  @override
  Future<void> saveLastPage(int page) =>
      setString(SettingsRepository.keyLastPage, page.toString());

  @override
  Future<int> getLastAyahId() async =>
      int.tryParse(store[SettingsRepository.keyLastAyahId] ?? '1') ?? 1;

  @override
  Future<void> saveLastAyahId(int ayahId) =>
      setString(SettingsRepository.keyLastAyahId, ayahId.toString());

  @override
  Future<int> getKhatmaNumber() async =>
      int.tryParse(store[SettingsRepository.keyKhatmaNumber] ?? '1') ?? 1;

  @override
  Future<void> incrementKhatma() async {
    final current = await getKhatmaNumber();
    await setString(SettingsRepository.keyKhatmaNumber, (current + 1).toString());
  }

  @override
  Future<String> getMushafTheme() =>
      getString(SettingsRepository.keyMushafTheme, 'parchment');

  @override
  Future<void> setMushafTheme(String theme) =>
      setString(SettingsRepository.keyMushafTheme, theme);

  @override
  Future<MushafThemeMode> getMushafThemeMode() async =>
      MushafThemeMode.fromKey(await getMushafTheme());

  @override
  Future<void> setMushafThemeMode(MushafThemeMode mode) =>
      setMushafTheme(mode.storageKey);

  @override
  Future<double> getMushafFontSize() async =>
      double.tryParse(store[SettingsRepository.keyMushafFontSize] ?? '24.0') ??
      24.0;

  @override
  Future<void> setMushafFontSize(double size) =>
      setString(SettingsRepository.keyMushafFontSize, size.toString());

  @override
  Future<String> getSessionViewMode() =>
      getString(SettingsRepository.keySessionViewMode, 'mushaf');

  @override
  Future<void> setSessionViewMode(String mode) =>
      setString(SettingsRepository.keySessionViewMode, mode);
}

class _FakeMistakeRepository implements MistakeRepository {
  bool cleared = false;

  @override
  Future<void> addExamMistake(int ayahId) async {}

  @override
  Future<void> addRecitationMistake(int ayahId) async {}

  @override
  Future<void> clearAllMistakes() async {
    cleared = true;
  }

  @override
  Future<void> decrementRecitationMistake(int ayahId) async {}

  @override
  Future<void> deleteMistake(int ayahId) async {}

  @override
  Future<List<Mistake>> getAllMistakes() async => [];

  @override
  Future<Mistake?> getMistake(int ayahId) async => null;

  @override
  Future<List<MistakeWithAyah>> getMistakesWithAyah() async => [];

  @override
  Future<int> getTotalMistakesCount() async => 0;

  @override
  Future<bool> hasMistake(int ayahId) async => false;
}

class _FakeMutashabihRepository implements MutashabihRepository {
  bool cleared = false;

  @override
  Future<void> addAyahToGroup({
    required int groupId,
    required int ayahId,
  }) async {}

  @override
  Future<void> clearAllGroups() async {
    cleared = true;
  }

  @override
  Future<int> createGroup({String? note, String? title}) async => 1;

  @override
  Future<void> deleteGroup(int groupId) async {}

  @override
  Future<Map<int, List<Ayah>>> getAllGroupAyatMap() async => {};

  @override
  Future<List<Map<String, dynamic>>> getAllGroups() async => [];

  @override
  Future<List<int>> getGroupAyat(int groupId) async => [];

  @override
  Future<List<Ayah>> getGroupAyatFull(int groupId) async => [];

  @override
  Future<void> updateGroup({
    required int groupId,
    String? title,
    String? note,
    required List<int> ayahIds,
  }) async {}
}

class _FakeBackupService implements BackupService {
  final String savedPath;

  _FakeBackupService(this.savedPath);

  @override
  Future<Map<String, dynamic>> buildBackupPayload() async => {};

  @override
  Future<String> exportJsonBackup() async => savedPath;
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    sqfliteFfiInit();
  });

  Future<Database> createInMemoryDb() async {
    return databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: Migrations.version,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE quran (
              id INTEGER PRIMARY KEY,
              jozz INTEGER NOT NULL,
              sora INTEGER NOT NULL,
              sora_name TEXT NOT NULL,
              page INTEGER NOT NULL,
              line_start INTEGER NOT NULL,
              line_end INTEGER NOT NULL,
              aya_no INTEGER NOT NULL,
              aya_text TEXT NOT NULL
            )
          ''');
          await Migrations.createTables(db);

          final rows = [
            {
              'id': 1,
              'jozz': 1,
              'sora': 2,
              'sora_name': 'البَقَرَة',
              'page': 2,
              'line_start': 1,
              'line_end': 1,
              'aya_no': 1,
              'aya_text': 'الم\u00A0١',
            },
            {
              'id': 2,
              'jozz': 1,
              'sora': 2,
              'sora_name': 'البَقَرَة',
              'page': 2,
              'line_start': 2,
              'line_end': 2,
              'aya_no': 2,
              'aya_text': 'ذَٰلِكَ ٱلۡكِتَٰبُ لَا رَيۡبَۛ فِيهِ\u00A0٢',
            },
            {
              'id': 3,
              'jozz': 1,
              'sora': 2,
              'sora_name': 'البَقَرَة',
              'page': 2,
              'line_start': 3,
              'line_end': 3,
              'aya_no': 3,
              'aya_text': 'ٱلَّذِينَ يُؤۡمِنُونَ بِٱلۡغَيۡبِ\u00A0٣',
            },
            {
              'id': 4,
              'jozz': 1,
              'sora': 2,
              'sora_name': 'البَقَرَة',
              'page': 2,
              'line_start': 4,
              'line_end': 5,
              'aya_no': 4,
              'aya_text': 'وَٱلَّذِينَ يُؤۡمِنُونَ بِمَآ أُنزِلَ إِلَيۡكَ\u00A0٤',
            },
            {
              'id': 5,
              'jozz': 3,
              'sora': 3,
              'sora_name': 'آل عِمۡرَان',
              'page': 50,
              'line_start': 1,
              'line_end': 1,
              'aya_no': 1,
              'aya_text': 'الم\u00A0١',
            },
            {
              'id': 6,
              'jozz': 3,
              'sora': 3,
              'sora_name': 'آل عِمۡرَان',
              'page': 50,
              'line_start': 2,
              'line_end': 2,
              'aya_no': 2,
              'aya_text': 'ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ ٱلۡحَيُّ ٱلۡقَيُّومُ\u00A0٢',
            },
            {
              'id': 7,
              'jozz': 3,
              'sora': 3,
              'sora_name': 'آل عِمۡرَان',
              'page': 50,
              'line_start': 3,
              'line_end': 4,
              'aya_no': 3,
              'aya_text': 'نَزَّلَ عَلَيۡكَ ٱلۡكِتَٰبَ بِٱلۡحَقِّ\u00A0٣',
            },
          ];
          for (final row in rows) {
            await db.insert('quran', row);
          }
        },
      ),
    );
  }

  const baqara1 = Ayah(
    id: 1,
    jozz: 1,
    sora: 2,
    soraName: 'البَقَرَة',
    page: 2,
    lineStart: 1,
    lineEnd: 1,
    ayaNo: 1,
    ayaText: 'الم\u00A0١',
  );
  const imran1 = Ayah(
    id: 5,
    jozz: 3,
    sora: 3,
    soraName: 'آل عِمۡرَان',
    page: 50,
    lineStart: 1,
    lineEnd: 1,
    ayaNo: 1,
    ayaText: 'الم\u00A0١',
  );

  group('Task 5 — Helpers & MutashabihRepository (SQLite)', () {
    test('QuranHelpers.firstWords truncates without revealing whole verse', () {
      expect(
        QuranHelpers.firstWords(
          'ذَٰلِكَ ٱلۡكِتَٰبُ لَا رَيۡبَۛ فِيهِ\u00A0٢',
          count: 2,
        ),
        'ذَٰلِكَ ٱلۡكِتَٰبُ ...',
      );
      expect(
        QuranHelpers.firstWords('الم\u00A0١', count: 3),
        'الم',
      );
      expect(
        QuranHelpers.firstWords('وَٱلَّذِينَ يُؤۡمِنُونَ', count: 3),
        'وَٱلَّذِينَ ...',
      );
    });

    test('MutashabihRepository supports create, map JOIN, update, and clear',
        () async {
      final db = await createInMemoryDb();
      addTearDown(db.close);
      final repo = MutashabihRepository(database: db);

      final groupId = await repo.createGroup(
        title: 'الم في أوائل السور',
        note: 'جاءت في البقرة وآل عمران',
      );
      await repo.addAyahToGroup(groupId: groupId, ayahId: 1);
      await repo.addAyahToGroup(groupId: groupId, ayahId: 5);

      final groups = await repo.getAllGroups();
      expect(groups.length, 1);
      expect(groups.first['title'], 'الم في أوائل السور');
      expect(groups.first['note'], 'جاءت في البقرة وآل عمران');

      final map = await repo.getAllGroupAyatMap();
      expect(map[groupId]?.length, 2);
      expect(map[groupId]?.first.sora, 2);
      expect(map[groupId]?.last.sora, 3);

      await repo.updateGroup(
        groupId: groupId,
        title: 'مجموعة محدثة',
        note: 'ضابط محدث',
        ayahIds: [2, 6, 7],
      );
      final updatedGroups = await repo.getAllGroups();
      expect(updatedGroups.first['title'], 'مجموعة محدثة');
      expect(updatedGroups.first['note'], 'ضابط محدث');
      expect(await repo.getGroupAyat(groupId), [2, 6, 7]);

      await repo.clearAllGroups();
      expect(await repo.getAllGroups(), isEmpty);
      expect(await repo.getAllGroupAyatMap(), isEmpty);
    });
  });

  group('Task 5 — Mutashabihat Screens & Exam', () {
    final sampleGroup = MutashabihGroupData(
      id: 1,
      title: 'أوائل السور بـ الم',
      note: 'اربط بين البقرة وآل عمران',
      ayahIds: const [1, 5],
      ayat: const [baqara1, imran1],
    );

    final untitledGroup = MutashabihGroupData(
      id: 7,
      ayahIds: const [1, 5],
      ayat: const [baqara1, imran1],
    );

    testWidgets(
      'AddMutashabihScreen uses growable stepper (2..20), caches ayahs, supports note & edit mode',
      (tester) async {
        final fakeQuran = _FakeQuranRepository([baqara1, imran1]);
        final fakeMutashabih = _FakeMutashabihRepository();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              mutashabihatProvider.overrideWith(
                (_) => MutashabihatNotifier(
                  repository: fakeMutashabih,
                  quranRepository: fakeQuran,
                  initialState: const MutashabihatState(groups: []),
                ),
              ),
            ],
            child: MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: AddMutashabihScreen(quranRepository: fakeQuran),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('إضافة متشابهة'), findsOneWidget);
        expect(find.text('الرابط أو الضابط (اختياري)'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);

        // Increase slot count (would throw UnsupportedError with List.filled!)
        await tester.tap(find.byIcon(Icons.add_rounded));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('3'), findsOneWidget);

        // Decrease back to 2
        await tester.tap(find.byIcon(Icons.remove_rounded));
        await tester.pumpAndSettle();
        expect(find.text('2'), findsOneWidget);

        // Open edit mode and verify title, note, and selected ayah stay displayed
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              mutashabihatProvider.overrideWith(
                (_) => MutashabihatNotifier(
                  repository: fakeMutashabih,
                  quranRepository: fakeQuran,
                  initialState: MutashabihatState(groups: [sampleGroup]),
                ),
              ),
            ],
            child: MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: AddMutashabihScreen(
                  existingGroup: sampleGroup,
                  quranRepository: fakeQuran,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('تعديل المتشابهة'), findsOneWidget);
        expect(find.text('حفظ التعديلات'), findsOneWidget);
        expect(find.text('أوائل السور بـ الم'), findsOneWidget);
        expect(find.text('اربط بين البقرة وآل عمران'), findsOneWidget);
        expect(find.text('1 ۝ الم'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('الموضع 2'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('1 ۝ الم'), findsAtLeastNWidgets(1));
        expect(find.byType(FutureBuilder<dynamic>), findsNothing);
      },
    );

    testWidgets(
      'MutashabihatScreen displays title/fallback, golden note card, and surah chips',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              mutashabihatProvider.overrideWith(
                (_) => MutashabihatNotifier(
                  initialState: MutashabihatState(
                    groups: [sampleGroup, untitledGroup],
                    isLoading: false,
                  ),
                ),
              ),
            ],
            child: const MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: Scaffold(
                  body: MutashabihatScreen(embedded: true, autoLoad: false),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppBar), findsNothing);
        expect(find.text('أوائل السور بـ الم'), findsOneWidget);
        expect(find.text('مجموعة 7'), findsOneWidget);
        expect(find.text('الضابط: اربط بين البقرة وآل عمران'), findsOneWidget);
        expect(find.text('البَقَرَة • 1'), findsNWidgets(2));
        expect(find.text('آل عِمۡرَان • 1'), findsNWidgets(2));
      },
    );

    testWidgets(
      'MutashabihDetailScreen renders note tip card, surah name, real ayaNo, page, and AmiriQuran',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              mutashabihatProvider.overrideWith(
                (_) => MutashabihatNotifier(
                  initialState: MutashabihatState(
                    groups: [sampleGroup],
                    isLoading: false,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: MutashabihDetailScreen(group: sampleGroup),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('أوائل السور بـ الم'), findsOneWidget);
        expect(find.text('الضابط / الرابط'), findsOneWidget);
        expect(find.text('اربط بين البقرة وآل عمران'), findsOneWidget);
        expect(find.text('سورة البَقَرَة'), findsOneWidget);
        expect(find.text('سورة آل عِمۡرَان'), findsOneWidget);
        expect(find.text('آية 1'), findsNWidgets(2));
        expect(find.text('صفحة 2'), findsOneWidget);
        expect(find.text('صفحة 50'), findsOneWidget);

        final quranText = tester.widget<Text>(
          find.textContaining('الم\u00A0﴿١﴾').first,
        );
        expect(quranText.style?.fontFamily, contains('AmiriQuran'));
      },
    );

    test(
      'MutashabihatNotifier.submitAnswer scores multiset and stays on current question for feedback',
      () async {
        final notifier = MutashabihatNotifier(
          initialState: MutashabihatState(groups: [sampleGroup]),
          random: Random(1),
        );
        notifier.startExam();

        await notifier.submitAnswer([2, 4]);
        expect(notifier.state.examActive, isTrue);
        expect(notifier.state.currentExamIndex, 0);
        expect(notifier.state.examItems.first.submitted, isTrue);
        expect(notifier.state.examItems.first.slotResults, [true, false]);
        expect(notifier.state.examItems.first.missedSoras, [3]);
        expect(notifier.state.totalCorrectAnswers, 1);
        expect(notifier.state.totalSlots, 2);

        notifier.nextExamQuestion();
        expect(notifier.state.examFinished, isTrue);
      },
    );

    testWidgets(
      'MutashabihExamScreen uses SearchDropdown and shows immediate feedback before advancing',
      (tester) async {
        final fakeQuran = _FakeQuranRepository([baqara1, imran1]);
        final notifier = MutashabihatNotifier(
          quranRepository: fakeQuran,
          initialState: MutashabihatState(groups: [sampleGroup]),
          random: Random(1),
        );
        notifier.startExam();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [mutashabihatProvider.overrideWith((_) => notifier)],
            child: MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: MutashabihExamScreen(quranRepository: fakeQuran),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byType(SearchDropdown<Map<String, dynamic>>),
          findsNWidgets(2),
        );
        expect(find.byType(FutureBuilder<dynamic>), findsNothing);

        await tester.tap(find.text('تسليم'));
        await tester.pumpAndSettle();

        expect(find.text('خطأ'), findsNWidgets(2));
        expect(find.text('الإجابة الصحيحة للمواضع:'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('الضابط: اربط بين البقرة وآل عمران'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('الضابط: اربط بين البقرة وآل عمران'), findsOneWidget);
        expect(find.text('عرض النتيجة'), findsOneWidget);

        await tester.tap(find.text('عرض النتيجة'));
        await tester.pumpAndSettle();

        expect(find.byType(MutashabihResultScreen), findsOneWidget);
        expect(
          find.textContaining('أحسنت! واصل المراجعة لتثبيت الحفظ'),
          findsOneWidget,
        );
        expect(find.textContaining('تعبان'), findsNothing);
      },
    );
  });

  group('Task 5 — Smart Error Exam Engine & Screens', () {
    test(
      'ExamNotifier isolates context to same surah and respects easy, medium, hard & maxQuestions',
      () async {
        final db = await createInMemoryDb();
        addTearDown(db.close);
        final quranRepo = QuranRepository.withDatabase(db);
        final mistakeRepo = MistakeRepository(database: db);

        // Surah 3 Ayah 1 (id 5) — right after Surah 2 Ayah 4 (id 4)!
        await mistakeRepo.addRecitationMistake(5);

        final notifier = ExamNotifier(
          mistakeRepository: mistakeRepo,
          quranRepository: quranRepo,
          random: Random(0),
        );

        await notifier.startExam(Difficulty.easy);
        expect(notifier.state.questions.length, 1);
        expect(notifier.state.questions.first.contextAyat, isEmpty);

        // Surah 2 Ayah 4 (id 4) across difficulties
        await mistakeRepo.clearAllMistakes();
        await mistakeRepo.addRecitationMistake(4);

        await notifier.startExam(Difficulty.easy);
        expect(
          notifier.state.questions.first.contextAyat.map((a) => a.id).toList(),
          [1, 2, 3],
        );

        await notifier.startExam(Difficulty.medium);
        expect(
          notifier.state.questions.first.contextAyat.map((a) => a.id).toList(),
          [3], // immediately preceding ayah, NOT first (1)!
        );

        await notifier.startExam(Difficulty.hard);
        expect(notifier.state.questions.first.contextAyat, isEmpty);

        // Respect maxQuestions
        await mistakeRepo.addRecitationMistake(2);
        await mistakeRepo.addRecitationMistake(3);
        await mistakeRepo.addRecitationMistake(6);
        await notifier.startExam(Difficulty.easy, maxQuestions: 2);
        expect(notifier.state.questions.length, 2);

        await notifier.startExam(Difficulty.easy, maxQuestions: 0);
        expect(notifier.state.questions.length, 4);
      },
    );

    testWidgets(
      'ExamSetupScreen shows live count, difficulty & count selectors',
      (tester) async {
        const mistake = MistakeWithAyah(
          ayahId: 4,
          recitationCount: 1,
          examCount: 0,
          soraName: 'البَقَرَة',
          ayaNo: 4,
          ayaText: 'وَٱلَّذِينَ يُؤۡمِنُونَ بِمَآ أُنزِلَ إِلَيۡكَ\u00A0٤',
          page: 2,
          jozz: 1,
          sora: 2,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              mistakesProvider.overrideWith(
                (_) => MistakesNotifier(
                  initialState: const MistakesState(
                    mistakes: [mistake],
                    isLoading: false,
                  ),
                ),
              ),
            ],
            child: const MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: ExamSetupScreen(autoLoad: false),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('المواضع المتاحة للاختبار: 1 آية'), findsOneWidget);
        expect(find.text('سهل'), findsOneWidget);
        expect(find.text('متوسط'), findsOneWidget);
        expect(find.text('صعب'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('الكل'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('5'), findsOneWidget);
        expect(find.text('10'), findsOneWidget);
        expect(find.text('15'), findsOneWidget);
        expect(find.text('الكل'), findsOneWidget);
      },
    );

    testWidgets(
      'ExamScreen shows all context ayahs chronologically, hint toggle, animated reveal & encouraging result',
      (tester) async {
        const ctx1 = Ayah(
          id: 2,
          jozz: 1,
          sora: 2,
          soraName: 'البَقَرَة',
          page: 2,
          lineStart: 2,
          lineEnd: 2,
          ayaNo: 2,
          ayaText: 'ذَٰلِكَ ٱلۡكِتَٰبُ لَا رَيۡبَۛ فِيهِ\u00A0٢',
        );
        const ctx2 = Ayah(
          id: 3,
          jozz: 1,
          sora: 2,
          soraName: 'البَقَرَة',
          page: 2,
          lineStart: 3,
          lineEnd: 3,
          ayaNo: 3,
          ayaText: 'ٱلَّذِينَ يُؤۡمِنُونَ بِٱلۡغَيۡبِ\u00A0٣',
        );
        const target = Ayah(
          id: 4,
          jozz: 1,
          sora: 2,
          soraName: 'البَقَرَة',
          page: 2,
          lineStart: 4,
          lineEnd: 5,
          ayaNo: 4,
          ayaText: 'وَٱلَّذِينَ يُؤۡمِنُونَ بِمَآ أُنزِلَ إِلَيۡكَ\u00A0٤',
        );

        final notifier = ExamNotifier(
          initialState: const ExamState(
            isActive: true,
            questions: [
              ExamQuestion(
                targetAyah: target,
                contextAyat: [ctx1, ctx2],
                difficulty: Difficulty.easy,
              ),
            ],
            currentIndex: 0,
            correctCount: 0,
            wrongCount: 0,
            difficulty: Difficulty.easy,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [examProvider.overrideWith((_) => notifier)],
            child: const MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: ExamScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('ذَٰلِكَ ٱلۡكِتَٰبُ'), findsOneWidget);
        expect(
          find.textContaining('ٱلَّذِينَ يُؤۡمِنُونَ بِٱلۡغَيۡبِ'),
          findsOneWidget,
        );
        expect(find.text('إظهار تلميح'), findsOneWidget);

        await tester.tap(find.text('إظهار تلميح'));
        await tester.pumpAndSettle();
        expect(find.text('وَٱلَّذِينَ يُؤۡمِنُونَ ...'), findsOneWidget);

        await tester.tap(find.text('أجبت صح'));
        await tester.pumpAndSettle();
        expect(find.textContaining('أُنزِلَ إِلَيۡكَ'), findsOneWidget);

        await tester.tap(find.text('عرض النتيجة'));
        await tester.pumpAndSettle();
        expect(find.byType(ExamResultScreen), findsOneWidget);
        expect(find.textContaining('ما شاء الله'), findsOneWidget);
        expect(find.textContaining('تعبان'), findsNothing);
      },
    );
  });

  group('Task 5 — BackupService & Functional SettingsScreen', () {
    test('BackupService exports clean JSON containing user tables', () async {
      final db = await createInMemoryDb();
      addTearDown(db.close);

      final sessionRepo = SessionRepository(database: db);
      await sessionRepo.createSession(
        Session(
          startedAt: DateTime(2026, 12, 30, 10, 0),
          endedAt: DateTime(2026, 12, 30, 10, 20),
          startPage: 1,
          endPage: 5,
          endSora: 2,
          endAyah: 4,
          durationSeconds: 1200,
          pagesCount: 5,
          jozzCount: 0.25,
          minutesPerJozz: 80,
          mistakesCount: 1,
        ),
      );
      await MistakeRepository(database: db).addRecitationMistake(4);
      await NoteRepository(database: db).saveNote(ayahId: 4, content: 'ملاحظة');
      final gid = await MutashabihRepository(database: db)
          .createGroup(title: 'تجربة', note: 'ضابط');
      await MutashabihRepository(database: db)
          .addAyahToGroup(groupId: gid, ayahId: 1);

      final tempDir = await Directory.systemTemp.createTemp('rafiq_backup_test');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final service = BackupService(
        database: db,
        directoryProvider: () async => tempDir,
      );
      final savedPath = await service.exportJsonBackup();
      final file = File(savedPath);
      expect(await file.exists(), isTrue);

      final decoded =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      expect(decoded['app'], 'rafiq_al_sard');
      final data = decoded['data'] as Map<String, dynamic>;
      expect((data['sessions'] as List).length, 1);
      expect((data['mistakes'] as List).length, 1);
      expect((data['notes'] as List).length, 1);
      expect((data['mutashabihat_groups'] as List).length, 1);
      expect((data['mutashabihat_items'] as List).length, 1);
      expect((data['settings'] as List).isNotEmpty, isTrue);
    });

    testWidgets(
      'SettingsScreen syncs preferences, clears mistakes/mutashabihat, exports backup & fits 320x640',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final fakeSettings = _FakeSettingsRepository();
        final fakeMistakes = _FakeMistakeRepository();
        final fakeMutashabih = _FakeMutashabihRepository();
        final fakeBackup = _FakeBackupService(
          'C:/backups/rafiq_al_sard_backup_20261230_120000.json',
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              mistakesProvider.overrideWith(
                (_) => MistakesNotifier(
                  repository: fakeMistakes,
                  initialState: const MistakesState(
                    mistakes: [],
                    isLoading: false,
                  ),
                ),
              ),
              mutashabihatProvider.overrideWith(
                (_) => MutashabihatNotifier(
                  repository: fakeMutashabih,
                  initialState: const MutashabihatState(
                    groups: [],
                    isLoading: false,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: SettingsScreen(
                  settingsRepository: fakeSettings,
                  mistakeRepository: fakeMistakes,
                  mutashabihRepository: fakeMutashabih,
                  backupService: fakeBackup,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('تفضيلات القراءة'), findsOneWidget);

        await tester.tap(find.text('صفحة كاملة'));
        await tester.pumpAndSettle();
        expect(await fakeSettings.getSessionViewMode(), 'full_page');
        expect(
          find.textContaining('يُضبط حجم الخط تلقائياً'),
          findsOneWidget,
        );
        final disabledSlider = tester.widget<Slider>(find.byType(Slider));
        expect(disabledSlider.onChanged, isNull);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('مصحف مرن'));
        await tester.pumpAndSettle();
        expect(await fakeSettings.getSessionViewMode(), 'mushaf');
        final enabledSlider = tester.widget<Slider>(find.byType(Slider));
        expect(enabledSlider.onChanged, isNotNull);

        await tester.tap(find.text('بطاقات'));
        await tester.pumpAndSettle();
        expect(await fakeSettings.getSessionViewMode(), 'cards');

        await tester.tap(find.text('ليلي'));
        await tester.pumpAndSettle();
        expect(await fakeSettings.getMushafThemeMode(), MushafThemeMode.night);

        await tester.scrollUntilVisible(
          find.text('تصدير نسخة احتياطية'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('تصدير نسخة احتياطية'));
        await tester.pumpAndSettle();
        expect(find.text('تم حفظ النسخة الاحتياطية'), findsOneWidget);
        expect(find.textContaining('rafiq_al_sard_backup_'), findsOneWidget);
        await tester.tap(find.text('حسناً'));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('إعادة ضبط جميع الأخطاء'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('إعادة ضبط جميع الأخطاء'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('تأكيد'));
        await tester.pumpAndSettle();
        expect(fakeMistakes.cleared, isTrue);
        expect(find.text('تم مسح جميع الأخطاء بنجاح'), findsOneWidget);

        ScaffoldMessenger.of(
          tester.element(find.byType(SettingsScreen)),
        ).clearSnackBars();
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('إعادة ضبط المتشابهات'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('إعادة ضبط المتشابهات'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('تأكيد'));
        await tester.pumpAndSettle();
        expect(fakeMutashabih.cleared, isTrue);
        expect(find.text('تم مسح جميع المتشابهات بنجاح'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('الإصدار 1.0.0'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('الإصدار 1.0.0'), findsOneWidget);
      },
    );
  });
}
