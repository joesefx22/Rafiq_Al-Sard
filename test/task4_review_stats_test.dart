import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rafiq_al_sard/database/migrations.dart';
import 'package:rafiq_al_sard/models/ayah.dart';
import 'package:rafiq_al_sard/models/mistake.dart';
import 'package:rafiq_al_sard/models/note.dart';
import 'package:rafiq_al_sard/models/session.dart';
import 'package:rafiq_al_sard/providers/mistakes_provider.dart';
import 'package:rafiq_al_sard/providers/notes_provider.dart';
import 'package:rafiq_al_sard/repositories/mistake_repository.dart';
import 'package:rafiq_al_sard/repositories/note_repository.dart';
import 'package:rafiq_al_sard/repositories/session_repository.dart';
import 'package:rafiq_al_sard/screens/review/mistake_details_screen.dart';
import 'package:rafiq_al_sard/screens/review/review_screen.dart';
import 'package:rafiq_al_sard/screens/review/session_details_screen.dart';
import 'package:rafiq_al_sard/screens/stats/stats_screen.dart';
import 'package:rafiq_al_sard/utils/duration_formatter.dart';
import 'package:rafiq_al_sard/widgets/mistake_tile.dart';
import 'package:rafiq_al_sard/widgets/note_tile.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    sqfliteFfiInit();
  });

  Future<Database> createInMemoryDb() async {
    final db = await databaseFactoryFfi.openDatabase(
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
          await db.insert('quran', {
            'id': 262,
            'jozz': 3,
            'sora': 2,
            'sora_name': 'البَقَرَة',
            'page': 42,
            'line_start': 1,
            'line_end': 5,
            'aya_no': 255,
            'aya_text': 'ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ ٱلۡحَيُّ ٱلۡقَيُّومُ\u00A0٢٥٥',
          });
          await db.insert('quran', {
            'id': 500,
            'jozz': 4,
            'sora': 3,
            'sora_name': 'آل عِمۡرَان',
            'page': 65,
            'line_start': 2,
            'line_end': 4,
            'aya_no': 120,
            'aya_text': 'إِن تَمۡسَسۡكُمۡ حَسَنَةٞ تَسُؤۡهُمۡ\u00A0١٢٠',
          });
        },
      ),
    );
    return db;
  }

  group('Task 4 — SQLite JOIN Repositories & Mutations', () {
    test('MistakeRepository JOIN, decrement, delete, and clearAll', () async {
      final db = await createInMemoryDb();
      addTearDown(db.close);
      final repo = MistakeRepository(database: db);

      await repo.addRecitationMistake(262);
      await repo.addRecitationMistake(262);
      await repo.addExamMistake(262);
      await repo.addRecitationMistake(500);

      final joined = await repo.getMistakesWithAyah();
      expect(joined.length, 2);
      expect(joined.first.ayahId, 262);
      expect(joined.first.ayaNo, 255);
      expect(joined.first.soraName, 'البَقَرَة');
      expect(joined.first.page, 42);
      expect(joined.first.jozz, 3);
      expect(joined.first.recitationCount, 2);
      expect(joined.first.examCount, 1);
      expect(joined.first.totalErrors, 3);

      // Decrement keeps row when exam_count > 0
      await repo.decrementRecitationMistake(262);
      await repo.decrementRecitationMistake(262);
      final afterZeroRec = await repo.getMistake(262);
      expect(afterZeroRec, isNotNull);
      expect(afterZeroRec!.recitationCount, 0);
      expect(afterZeroRec.examCount, 1);

      // Decrement deletes row when both reach 0
      await repo.decrementRecitationMistake(500);
      expect(await repo.getMistake(500), isNull);

      // deleteMistake removes specific row
      await repo.deleteMistake(262);
      expect(await repo.getMistake(262), isNull);

      // clearAllMistakes empties table
      await repo.addRecitationMistake(262);
      await repo.addExamMistake(500);
      expect(await repo.getTotalMistakesCount(), 2);
      await repo.clearAllMistakes();
      expect(await repo.getTotalMistakesCount(), 0);
      expect(await repo.getMistakesWithAyah(), isEmpty);
    });

    test('NoteRepository getNotesWithAyah returns single JOIN data', () async {
      final db = await createInMemoryDb();
      addTearDown(db.close);
      final repo = NoteRepository(database: db);

      await repo.saveNote(ayahId: 262, content: 'ملاحظة على آية الكرسي');
      final joined = await repo.getNotesWithAyah();
      expect(joined.length, 1);
      expect(joined.first.ayahId, 262);
      expect(joined.first.ayaNo, 255);
      expect(joined.first.soraName, 'البَقَرَة');
      expect(joined.first.page, 42);
      expect(joined.first.jozz, 3);
      expect(joined.first.content, 'ملاحظة على آية الكرسي');
    });

    test('SessionRepository getSessionMistakeAyat & deleteSession cascade',
        () async {
      final db = await createInMemoryDb();
      addTearDown(db.close);
      final repo = SessionRepository(database: db);

      final sessionId = await repo.createSession(
        Session(
          startedAt: DateTime(2026, 12, 29, 9, 30),
          endedAt: DateTime(2026, 12, 29, 10, 0),
          startPage: 40,
          endPage: 65,
          endSora: 3,
          endAyah: 120,
          durationSeconds: 1800,
          pagesCount: 26,
          jozzCount: 1.3,
          minutesPerJozz: 23.1,
          mistakesCount: 2,
        ),
      );
      await repo.addMistakeToSession(sessionId: sessionId, ayahId: 262);
      await repo.addMistakeToSession(sessionId: sessionId, ayahId: 500);

      final mistakeAyat = await repo.getSessionMistakeAyat(sessionId);
      expect(mistakeAyat.length, 2);
      expect(mistakeAyat.first.ayaNo, 255);
      expect(mistakeAyat.last.ayaNo, 120);

      await repo.deleteSession(sessionId);
      expect(await repo.getAllSessions(), isEmpty);
      expect(await repo.getSessionMistakes(sessionId), isEmpty);
    });
  });

  group('Task 4 — Instant Tiles (Zero FutureBuilder)', () {
    testWidgets('MistakeTile renders synchronously with real ayaNo',
        (tester) async {
      const mistake = MistakeWithAyah(
        ayahId: 262,
        recitationCount: 2,
        examCount: 1,
        soraName: 'البَقَرَة',
        ayaNo: 255,
        ayaText: 'ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ\u00A0٢٥٥',
        page: 42,
        jozz: 3,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: MistakeTile(mistake: mistake, onTap: () {}),
            ),
          ),
        ),
      );

      expect(find.byType(FutureBuilder<dynamic>), findsNothing);
      expect(find.text('البَقَرَة • آية 255'), findsOneWidget);
      expect(find.text('262'), findsNothing);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('ص 42'), findsOneWidget);
    });

    testWidgets('NoteTile renders synchronously with real ayaNo and actions',
        (tester) async {
      final note = NoteWithAyah(
        ayahId: 262,
        content: 'انتبه للوقف',
        updatedAt: DateTime(2026, 12, 30),
        soraName: 'البَقَرَة',
        ayaNo: 255,
        ayaText: 'ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ\u00A0٢٥٥',
        page: 42,
        jozz: 3,
      );

      bool edited = false;
      bool deleted = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: NoteTile(
                note: note,
                onTap: () {},
                onEdit: () => edited = true,
                onDelete: () => deleted = true,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(FutureBuilder<dynamic>), findsNothing);
      expect(find.text('البَقَرَة • آية 255'), findsOneWidget);
      expect(find.textContaining('262'), findsNothing);
      expect(find.text('انتبه للوقف'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      expect(edited, isTrue);
      expect(deleted, isTrue);
    });
  });

  group('Task 4 — Review, MistakeDetails & SessionDetails Screens', () {
    final sampleMistakes = [
      const MistakeWithAyah(
        ayahId: 262,
        recitationCount: 2,
        examCount: 0,
        soraName: 'البَقَرَة',
        ayaNo: 255,
        ayaText: 'ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ\u00A0٢٥٥',
        page: 42,
        jozz: 3,
      ),
      const MistakeWithAyah(
        ayahId: 500,
        recitationCount: 0,
        examCount: 1,
        soraName: 'آل عِمۡرَان',
        ayaNo: 120,
        ayaText: 'إِن تَمۡسَسۡكُمۡ حَسَنَةٞ تَسُؤۡهُمۡ\u00A0١٢٠',
        page: 65,
        jozz: 4,
      ),
    ];

    final sampleNotes = [
      NoteWithAyah(
        ayahId: 262,
        content: 'رابط مع سورة آل عمران',
        updatedAt: DateTime(2026, 12, 30, 8, 15),
        soraName: 'البَقَرَة',
        ayaNo: 255,
        ayaText: 'ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ\u00A0٢٥٥',
        page: 42,
        jozz: 3,
      ),
    ];

    final sampleSession = Session(
      id: 1,
      startedAt: DateTime(2026, 12, 30, 14, 5),
      endedAt: DateTime(2026, 12, 30, 14, 35),
      startPage: 40,
      endPage: 65,
      endSora: 3,
      endAyah: 120,
      durationSeconds: 1800,
      pagesCount: 26,
      jozzCount: 1.3,
      minutesPerJozz: 23.1,
      mistakesCount: 1,
    );

    testWidgets(
      'ReviewScreen embedded has no AppBar, supports filters, search, CTA, notes & formatted sessions',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              mistakesProvider.overrideWith(
                (_) => MistakesNotifier(
                  initialState: MistakesState(
                    mistakes: sampleMistakes,
                    isLoading: false,
                  ),
                ),
              ),
              notesProvider.overrideWith(
                (_) => NotesNotifier(
                  initialState: NotesState(
                    notes: sampleNotes,
                    isLoading: false,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: Scaffold(
                  body: ReviewScreen(
                    embedded: true,
                    autoLoad: false,
                    sessionsLoader: () async => [sampleSession],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Embedded has no AppBar
        expect(find.byType(AppBar), findsNothing);
        expect(find.text('ابدأ اختبار الأخطاء'), findsOneWidget);
        expect(find.text('الكل'), findsOneWidget);
        expect(find.text('متكررة 2+'), findsOneWidget);
        expect(find.text('تسميع'), findsOneWidget);
        expect(find.text('اختبارات'), findsOneWidget);

        // Both mistakes visible initially
        expect(find.text('البَقَرَة • آية 255'), findsOneWidget);
        expect(find.text('آل عِمۡرَان • آية 120'), findsOneWidget);

        // Filter: متكررة 2+
        await tester.tap(find.text('متكررة 2+'));
        await tester.pumpAndSettle();
        expect(find.text('البَقَرَة • آية 255'), findsOneWidget);
        expect(find.text('آل عِمۡرَان • آية 120'), findsNothing);

        // Filter: اختبارات
        await tester.tap(find.text('اختبارات'));
        await tester.pumpAndSettle();
        expect(find.text('البَقَرَة • آية 255'), findsNothing);
        expect(find.text('آل عِمۡرَان • آية 120'), findsOneWidget);

        // Back to الكل + normalized search (without diacritics)
        await tester.tap(find.text('الكل'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'البقره');
        await tester.pumpAndSettle();
        expect(find.text('البَقَرَة • آية 255'), findsOneWidget);
        expect(find.text('آل عِمۡرَان • آية 120'), findsNothing);

        // Switch to Notes tab
        await tester.tap(find.text('الملاحظات'));
        await tester.pumpAndSettle();
        expect(find.text('رابط مع سورة آل عمران'), findsOneWidget);
        expect(find.text('البَقَرَة • آية 255'), findsOneWidget);

        // Switch to Sessions tab
        await tester.tap(find.text('الجلسات'));
        await tester.pumpAndSettle();
        expect(find.text('جلسة 1'), findsNothing);
        expect(
          find.text(DurationFormatter.formatDateTime(sampleSession.startedAt)),
          findsOneWidget,
        );
        expect(find.text('صفحة 40 → 65'), findsOneWidget);
        expect(find.text('00:30:00'), findsOneWidget);
        expect(find.text('1 خطأ'), findsOneWidget);
      },
    );

    testWidgets(
      'MistakeDetailsScreen shows real ayaNo, page/juz badges, open in mushaf & confirm dialogs',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              mistakesProvider.overrideWith(
                (_) => MistakesNotifier(
                  initialState: MistakesState(
                    mistakes: [sampleMistakes.first],
                    isLoading: false,
                  ),
                ),
              ),
              notesProvider.overrideWith(
                (_) => NotesNotifier(
                  initialState: NotesState(
                    notes: sampleNotes,
                    isLoading: false,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: MistakeDetailsScreen(mistake: sampleMistakes.first),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('البَقَرَة • آية 255'), findsOneWidget);
        expect(find.text('صفحة 42'), findsOneWidget);
        expect(find.text('الجزء 3'), findsOneWidget);
        expect(find.text('فتح في المصحف'), findsOneWidget);
        expect(find.text('رابط مع سورة آل عمران'), findsOneWidget);
        expect(find.text('تم الإتقان • إزالة من الأخطاء'), findsOneWidget);

        // Open resolve confirmation dialog
        await tester.ensureVisible(find.text('تم الإتقان • إزالة من الأخطاء'));
        await tester.tap(find.text('تم الإتقان • إزالة من الأخطاء'));
        await tester.pumpAndSettle();
        expect(find.text('تأكيد إتقان الآية'), findsOneWidget);
      },
    );

    testWidgets(
      'SessionDetailsScreen renders surah badge, real ayaNo and AmiriQuran text',
      (tester) async {
        const ayah = Ayah(
          id: 262,
          jozz: 3,
          sora: 2,
          soraName: 'البَقَرَة',
          page: 42,
          lineStart: 1,
          lineEnd: 5,
          ayaNo: 255,
          ayaText: 'ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ\u00A0٢٥٥',
        );

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: SessionDetailsScreen(
                  session: sampleSession,
                  mistakesLoader: (_) async => [ayah],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('سورة البَقَرَة'), findsOneWidget);
        expect(find.text('آية 255'), findsOneWidget);

        final quranFinder = find.textContaining('ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ');
        expect(quranFinder, findsOneWidget);
        final textWidget = tester.widget<Text>(quranFinder);
        expect(textWidget.style?.fontFamily, contains('AmiriQuran'));
      },
    );
  });

  group('Task 4 — StatsScreen Rich Upgrade', () {
    testWidgets(
      'renders Khatma overview, chart toggle, ranked surahs with tap callback, no AppBar & no overflow at 320x640',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        String? tappedSurah;
        final statsData = StatsData(
          totalSessions: 4,
          totalMistakes: 5,
          totalPagesRead: 100,
          totalStudySeconds: 5400,
          avgMinutesPerJozz: 22.5,
          errorRatePerPage: 0.05,
          surahMistakes: const [
            SurahMistakeStat(soraName: 'البَقَرَة', totalErrors: 3, ayatCount: 2),
            SurahMistakeStat(
              soraName: 'آل عِمۡرَان',
              totalErrors: 2,
              ayatCount: 1,
            ),
          ],
          recentSessions: [
            Session(
              id: 1,
              startedAt: DateTime(2026, 12, 24, 9, 0),
              endedAt: DateTime(2026, 12, 24, 9, 25),
              startPage: 1,
              endPage: 20,
              endSora: 2,
              endAyah: 141,
              durationSeconds: 1500,
              pagesCount: 20,
              jozzCount: 1.0,
              minutesPerJozz: 25.0,
              mistakesCount: 3,
            ),
            Session(
              id: 2,
              startedAt: DateTime(2026, 12, 27, 9, 0),
              endedAt: DateTime(2026, 12, 27, 9, 20),
              startPage: 21,
              endPage: 40,
              endSora: 2,
              endAyah: 252,
              durationSeconds: 1200,
              pagesCount: 20,
              jozzCount: 1.0,
              minutesPerJozz: 20.0,
              mistakesCount: 0,
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: Scaffold(
                  body: StatsScreen(
                    embedded: true,
                    initialData: statsData,
                    onSurahTap: (name) => tappedSurah = name,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(AppBar), findsNothing);
        expect(find.text('ملخص التقدم في الختمة'), findsOneWidget);
        expect(find.text('100'), findsOneWidget);
        expect(find.text('01:30:00'), findsOneWidget);
        expect(find.text('0.05'), findsOneWidget);
        expect(find.text('تطور الأداء في آخر الجلسات'), findsOneWidget);
        expect(find.text('السور الأكثر أخطاءً'), findsOneWidget);
        expect(find.text('#1'), findsOneWidget);
        expect(find.text('#2'), findsOneWidget);

        // Toggle chart metric
        await tester.tap(find.text('السرعة'));
        await tester.pumpAndSettle();
        expect(find.textContaining('متوسط الدقائق لكل جزء'), findsOneWidget);

        // Tap top surah triggers callback
        await tester.ensureVisible(find.text('البَقَرَة'));
        await tester.tap(find.text('البَقَرَة'));
        await tester.pumpAndSettle();
        expect(tappedSurah, 'البَقَرَة');
      },
    );
  });
}
