import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rafiq_al_sard/core/app_design.dart';
import 'package:rafiq_al_sard/models/ayah.dart';
import 'package:rafiq_al_sard/models/mistake.dart';
import 'package:rafiq_al_sard/models/note.dart';
import 'package:rafiq_al_sard/models/session.dart';
import 'package:rafiq_al_sard/providers/mistakes_provider.dart';
import 'package:rafiq_al_sard/providers/notes_provider.dart';
import 'package:rafiq_al_sard/providers/session_provider.dart';
import 'package:rafiq_al_sard/repositories/mistake_repository.dart';
import 'package:rafiq_al_sard/repositories/note_repository.dart';
import 'package:rafiq_al_sard/repositories/quran_repository.dart';
import 'package:rafiq_al_sard/repositories/settings_repository.dart';
import 'package:rafiq_al_sard/screens/session/session_screen.dart';
import 'package:rafiq_al_sard/screens/session/session_summary_screen.dart';
import 'package:rafiq_al_sard/utils/quran_helpers.dart';
import 'package:rafiq_al_sard/widgets/ayah_bottom_sheet.dart';
import 'package:rafiq_al_sard/widgets/ayah_card.dart';
import 'package:rafiq_al_sard/widgets/full_page_mushaf.dart';
import 'package:rafiq_al_sard/widgets/mushaf_page.dart';
import 'package:rafiq_al_sard/widgets/reader_settings_sheet.dart';
import 'package:rafiq_al_sard/widgets/surah_header_banner.dart';
import 'package:rafiq_al_sard/widgets/timer_widget.dart';

class _FakeQuranRepository implements QuranRepository {
  final Map<int, List<Ayah>> pages;

  _FakeQuranRepository(this.pages);

  @override
  void clearCache() {}

  @override
  Future<List<Map<String, dynamic>>> getAllSurahs() async => [];

  @override
  Future<Ayah?> getAyah(int id) async {
    for (final list in pages.values) {
      for (final a in list) {
        if (a.id == id) return a;
      }
    }
    return null;
  }

  @override
  Future<List<int>> getAyatOfSora(int sora) async => [];

  @override
  Future<List<Ayah>> getAyatOfSoraFull(int sora) async => [];

  @override
  Ayah? getCachedAyah(int id) {
    for (final list in pages.values) {
      for (final a in list) {
        if (a.id == id) return a;
      }
    }
    return null;
  }

  @override
  List<Ayah>? getCachedPage(int page) => pages[page];

  @override
  Future<int?> getJozzStartPage(int jozz) async => 1;

  @override
  Future<List<Ayah>> getPage(int page) async => pages[page] ?? const [];

  @override
  Future<int?> getPageOfAyah(int sora, int ayahNo) async => 1;

  @override
  Future<List<Map<String, dynamic>>> getSurahStartPages() async => [];
}

class _FakeSettingsRepository implements SettingsRepository {
  String viewMode;
  MushafThemeMode themeMode = MushafThemeMode.parchment;
  double fontSize = 24.0;

  _FakeSettingsRepository({
    this.viewMode = SettingsRepository.viewModeMushaf,
  });

  @override
  Future<String> getString(String key, String defaultValue) async =>
      defaultValue;

  @override
  Future<void> setString(String key, String value) async {}

  @override
  Future<int> getLastPage() async => 1;

  @override
  Future<void> saveLastPage(int page) async {}

  @override
  Future<int> getLastAyahId() async => 1;

  @override
  Future<void> saveLastAyahId(int ayahId) async {}

  @override
  Future<int> getKhatmaNumber() async => 1;

  @override
  Future<void> incrementKhatma() async {}

  @override
  Future<String> getMushafTheme() async => themeMode.storageKey;

  @override
  Future<void> setMushafTheme(String theme) async {
    themeMode = MushafThemeMode.fromKey(theme);
  }

  @override
  Future<MushafThemeMode> getMushafThemeMode() async => themeMode;

  @override
  Future<void> setMushafThemeMode(MushafThemeMode mode) async {
    themeMode = mode;
  }

  @override
  Future<double> getMushafFontSize() async => fontSize;

  @override
  Future<void> setMushafFontSize(double size) async {
    fontSize = size;
  }

  @override
  Future<String> getSessionViewMode() async =>
      SettingsRepository.normalizeSessionViewMode(viewMode);

  @override
  Future<void> setSessionViewMode(String mode) async {
    viewMode = SettingsRepository.normalizeSessionViewMode(mode);
  }
}

class _NoopMistakeRepository implements MistakeRepository {
  @override
  Future<void> addExamMistake(int ayahId) async {}

  @override
  Future<void> addRecitationMistake(int ayahId) async {}

  @override
  Future<void> clearAllMistakes() async {}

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

class _NoopNoteRepository implements NoteRepository {
  @override
  Future<void> deleteNote(int ayahId) async {}

  @override
  Future<List<Note>> getAllNotes() async => [];

  @override
  Future<Note?> getNote(int ayahId) async => null;

  @override
  Future<List<NoteWithAyah>> getNotesWithAyah() async => [];

  @override
  Future<void> saveNote({required int ayahId, required String content}) async {}
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('QuranHelpers', () {
    test('cleanAyahText strips trailing NBSP Arabic digits and keeps sajdah', () {
      expect(QuranHelpers.cleanAyahText('الٓمٓ\u00A0١'), 'الٓمٓ');
      expect(
        QuranHelpers.cleanAyahText('يَسۡجُدُونَۤ۩\u00A0٢٠٦'),
        'يَسۡجُدُونَۤ۩',
      );
      expect(
        QuranHelpers.cleanAyahText('وَقُلْ رَبِّ زِدْنِي عِلْمًا ﴿١١٤﴾'),
        'وَقُلْ رَبِّ زِدْنِي عِلْمًا ﴿١١٤﴾',
      );
    });

    test('normalizeArabicForSearch matches diacriticized surah names', () {
      expect(
        QuranHelpers.normalizeArabicForSearch('البَقَرَة')
            .contains(QuranHelpers.normalizeArabicForSearch('البقرة')),
        isTrue,
      );
      expect(
        QuranHelpers.normalizeArabicForSearch('الإخلَاص')
            .contains(QuranHelpers.normalizeArabicForSearch('الاخلاص')),
        isTrue,
      );
    });

    test('startsWithBasmalah detects Basmalah with Uthmani marks', () {
      expect(
        QuranHelpers.startsWithBasmalah(
          'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ\u00A0١',
        ),
        isTrue,
      );
      expect(QuranHelpers.startsWithBasmalah('الٓمٓ\u00A0١'), isFalse);
    });

    test('formatSurahTitle avoids duplicate prefix', () {
      expect(QuranHelpers.formatSurahTitle('البَقَرَة'), 'سورة البَقَرَة');
      expect(QuranHelpers.formatSurahTitle('سورة الكهف'), 'سورة الكهف');
    });
  });

  group('SessionNotifier', () {
    test('tracks elapsed time, pauses/resumes, supports undo, and resets', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(sessionProvider.notifier);
      notifier.start(page: 5);

      var state = container.read(sessionProvider);
      expect(state.isRunning, isTrue);
      expect(state.isPaused, isFalse);
      expect(state.currentPage, 5);
      expect(state.startPage, 5);
      expect(state.elapsedSeconds, 0);

      await Future<void>.delayed(const Duration(milliseconds: 1200));
      state = container.read(sessionProvider);
      expect(state.elapsedSeconds, greaterThanOrEqualTo(1));

      // Add & remove mistake for undo support
      expect(notifier.addMistake(42), isTrue);
      expect(notifier.addMistake(42), isFalse);
      expect(container.read(sessionProvider).mistakesCount, 1);
      expect(notifier.removeMistake(42), isTrue);
      expect(notifier.removeMistake(42), isFalse);
      expect(container.read(sessionProvider).mistakesCount, 0);

      // Pause freezes elapsed time
      notifier.togglePause();
      final pausedElapsed = container.read(sessionProvider).elapsedSeconds;
      expect(container.read(sessionProvider).isPaused, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(container.read(sessionProvider).elapsedSeconds, pausedElapsed);

      // Resume restarts ticking
      notifier.togglePause();
      expect(container.read(sessionProvider).isPaused, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      expect(
        container.read(sessionProvider).elapsedSeconds,
        greaterThan(pausedElapsed),
      );

      // Reset clears session
      notifier.reset();
      state = container.read(sessionProvider);
      expect(state.isRunning, isFalse);
      expect(state.isPaused, isFalse);
      expect(state.elapsedSeconds, 0);
      expect(state.mistakesCount, 0);
    });
  });

  group('TimerWidget', () {
    testWidgets('toggles pause/resume and displays paused badge', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(sessionProvider.notifier).start(page: 1);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(body: Center(child: TimerWidget())),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
      expect(find.text('متوقف'), findsNothing);

      await tester.tap(find.byType(TimerWidget));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
      expect(find.text('متوقف'), findsOneWidget);
      expect(container.read(sessionProvider).isPaused, isTrue);

      await tester.tap(find.byType(TimerWidget));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.pause_rounded), findsOneWidget);
      expect(find.text('متوقف'), findsNothing);
      expect(container.read(sessionProvider).isPaused, isFalse);

      // Stop periodic timer before widget test binding asserts no pending timers.
      container.read(sessionProvider.notifier).reset();
    });
  });

  group('MushafPage', () {
    const fatihaAyah1 = Ayah(
      id: 1,
      jozz: 1,
      sora: 1,
      soraName: 'الفَاتِحة',
      page: 1,
      lineStart: 1,
      lineEnd: 1,
      ayaNo: 1,
      ayaText: 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ\u00A0١',
    );
    const baqarahAyah1 = Ayah(
      id: 8,
      jozz: 1,
      sora: 2,
      soraName: 'البَقَرَة',
      page: 2,
      lineStart: 1,
      lineEnd: 1,
      ayaNo: 1,
      ayaText: 'الٓمٓ\u00A0١',
    );
    const tawbahAyah1 = Ayah(
      id: 1236,
      jozz: 10,
      sora: 9,
      soraName: 'التوبَة',
      page: 187,
      lineStart: 1,
      lineEnd: 1,
      ayaNo: 1,
      ayaText: 'بَرَآءَةٞ مِّنَ ٱللَّهِ وَرَسُولِهِۦٓ\u00A0١',
    );

    for (final mode in MushafThemeMode.values) {
      testWidgets('renders cleanly and keeps readable mistake ink on ${mode.name}',
          (tester) async {
        Ayah? tapped;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MushafPage(
                pageNumber: 2,
                pageAyat: const [baqarahAyah1],
                mistakeCounts: const {8: 1},
                hasNoteMap: const {8: true},
                themeMode: mode,
                fontSize: 24,
                onAyahTap: (a) => tapped = a,
              ),
            ),
          ),
        );

        expect(find.byType(SurahHeaderBanner), findsOneWidget);
        expect(find.text('سورة البَقَرَة'), findsAtLeastNWidgets(1));
        expect(find.text('الجزء ١'), findsOneWidget);
        expect(find.text('٢'), findsOneWidget);
        // Surah 2 shows Basmalah
        expect(find.text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'), findsOneWidget);

        // Verify parchment mistake ink is never white
        final richText = tester.widget<Text>(
          find.byWidgetPredicate((w) => w is Text && w.textSpan != null),
        );
        final rootSpan = richText.textSpan! as TextSpan;
        final firstLeaf = rootSpan.children!.first as TextSpan;
        if (mode == MushafThemeMode.parchment) {
          expect(firstLeaf.style?.color, isNot(Colors.white));
          expect(
            firstLeaf.style?.color,
            AppDesign.mushafParchment.singleMistakeText,
          );
        }

        // Trigger TapGestureRecognizer directly
        (firstLeaf.recognizer as TapGestureRecognizer).onTap?.call();
        expect(tapped?.id, 8);
      });
    }

    testWidgets('omits extra Basmalah on Surah 1 and Surah 9', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MushafPage(
              pageNumber: 1,
              pageAyat: const [fatihaAyah1],
              mistakeCounts: const {},
              hasNoteMap: const {},
              onAyahTap: (_) {},
            ),
          ),
        ),
      );
      final banner1 =
          tester.widget<SurahHeaderBanner>(find.byType(SurahHeaderBanner));
      expect(banner1.showBasmalah, isFalse);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MushafPage(
              pageNumber: 187,
              pageAyat: const [tawbahAyah1],
              mistakeCounts: const {},
              hasNoteMap: const {},
              onAyahTap: (_) {},
            ),
          ),
        ),
      );
      final banner9 =
          tester.widget<SurahHeaderBanner>(find.byType(SurahHeaderBanner));
      expect(banner9.showBasmalah, isFalse);
    });

    testWidgets('scroll area sits strictly above page-number footer badge',
        (tester) async {
      final manyAyat = List<Ayah>.generate(
        20,
        (i) => Ayah(
          id: 100 + i,
          jozz: 1,
          sora: 2,
          soraName: 'البَقَرَة',
          page: 7,
          lineStart: i + 1,
          lineEnd: i + 1,
          ayaNo: i + 1,
          ayaText:
              'إِنَّ ٱللَّهَ لَا يَسۡتَحۡيِۦٓ أَن يَضۡرِبَ مَثَلٗا مَّا بَعُوضَةٗ فَمَا فَوۡقَهَا\u00A0${i + 1}',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 640,
              child: MushafPage(
                pageNumber: 7,
                pageAyat: manyAyat,
                mistakeCounts: const {},
                hasNoteMap: const {},
                fontSize: 26,
                onAyahTap: (_) {},
              ),
            ),
          ),
        ),
      );

      final scrollRect =
          tester.getRect(find.byKey(const ValueKey('mushaf_page_scroll')));
      final footerRect =
          tester.getRect(find.byKey(const ValueKey('mushaf_page_footer')));
      expect(scrollRect.bottom, lessThanOrEqualTo(footerRect.top));
      expect(tester.takeException(), isNull);
    });
  });

  group('FullPageMushaf', () {
    testWidgets('renders short page centered with zero scrolling and ayah tap',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const p2Ayat = [
        Ayah(
          id: 8,
          jozz: 1,
          sora: 2,
          soraName: 'البَقَرَة',
          page: 2,
          lineStart: 1,
          lineEnd: 1,
          ayaNo: 1,
          ayaText: 'الٓمٓ\u00A0١',
        ),
        Ayah(
          id: 9,
          jozz: 1,
          sora: 2,
          soraName: 'البَقَرَة',
          page: 2,
          lineStart: 2,
          lineEnd: 2,
          ayaNo: 2,
          ayaText:
              'ذَٰلِكَ ٱلۡكِتَٰبُ لَا رَيۡبَۛ فِيهِۛ هُدٗى لِّلۡمُتَّقِينَ\u00A0٢',
        ),
      ];

      Ayah? tapped;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FullPageMushaf(
              pageNumber: 2,
              pageAyat: p2Ayat,
              mistakeCounts: const {},
              hasNoteMap: const {},
              onAyahTap: (a) => tapped = a,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(Scrollable), findsNothing);
      expect(find.byType(SurahHeaderBanner), findsOneWidget);
      expect(find.text('٢'), findsOneWidget);

      final richText = tester.widget<Text>(
        find.byWidgetPredicate((w) => w is Text && w.textSpan != null).first,
      );
      final rootSpan = richText.textSpan! as TextSpan;
      final firstLeaf = rootSpan.children!.first as TextSpan;
      (firstLeaf.recognizer as TapGestureRecognizer).onTap?.call();
      expect(tapped?.id, 8);
    });

    for (final mode in MushafThemeMode.values) {
      testWidgets(
          'fits standard 15-line page with zero overflow & readable mistakes on ${mode.name}',
          (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final normalAyat = List<Ayah>.generate(
          14,
          (i) => Ayah(
            id: 200 + i,
            jozz: 1,
            sora: 2,
            soraName: 'البَقَرَة',
            page: 10,
            lineStart: i + 1,
            lineEnd: i + 1,
            ayaNo: 60 + i,
            ayaText:
                'وَإِذِ ٱسۡتَسۡقَىٰ مُوسَىٰ لِقَوۡمِهِۦ فَقُلۡنَا ٱضۡرِب بِّعَصَاكَ ٱلۡحَجَرَ\u00A0${60 + i}',
          ),
        );

        final tappedIds = <int>[];
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: FullPageMushaf(
                pageNumber: 10,
                pageAyat: normalAyat,
                mistakeCounts: const {200: 1, 202: 2},
                hasNoteMap: const {201: true},
                themeMode: mode,
                onAyahTap: (a) => tappedIds.add(a.id),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(Scrollable), findsNothing);
        expect(
          find.byKey(const ValueKey('full_page_mushaf_footer')),
          findsOneWidget,
        );

        final richText = tester.widget<Text>(
          find.byWidgetPredicate((w) => w is Text && w.textSpan != null).first,
        );
        final children = (richText.textSpan! as TextSpan).children!;
        final firstLeaf = children.first as TextSpan;
        if (mode == MushafThemeMode.parchment) {
          expect(firstLeaf.style?.color, isNot(Colors.white));
          expect(
            firstLeaf.style?.color,
            AppDesign.mushafParchment.singleMistakeText,
          );
        }

        // Trigger first and last ayah recognizers
        (firstLeaf.recognizer as TapGestureRecognizer).onTap?.call();
        final lastTextSpan =
            children.lastWhere((s) => s is TextSpan) as TextSpan;
        (lastTextSpan.recognizer as TapGestureRecognizer).onTap?.call();
        expect(tappedIds, [200, 213]);
      });
    }

    testWidgets(
        'fits dense long-text page (p.282 density) without overflow or scrolling',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const denseLongText =
          'يَـٰٓأَيُّهَا ٱلَّذِينَ ءَامَنُوٓاْ إِذَا تَدَايَنتُم بِدَيۡنٍ إِلَىٰٓ أَجَلٖ مُّسَمّٗى فَٱكۡتُبُوهُۚ '
          'وَلۡيَكۡتُب بَّيۡنَكُمۡ كَاتِبُۢ بِٱلۡعَدۡلِۚ وَلَا يَأۡبَ كَاتِبٌ أَن يَكۡتُبَ كَمَا عَلَّمَهُ ٱللَّهُۚ '
          'فَلۡيَكۡتُبۡ وَلۡيُمۡلِلِ ٱلَّذِي عَلَيۡهِ ٱلۡحَقُّ وَلۡيَتَّقِ ٱللَّهَ رَبَّهُۥ وَلَا يَبۡخَسۡ مِنۡهُ شَيۡـٔٗاۚ '
          'فَإِن كَانَ ٱلَّذِي عَلَيۡهِ ٱلۡحَقُّ سَفِيهًا أَوۡ ضَعِيفًا أَوۡ لَا يَسۡتَطِيعُ أَن يُمِلَّ هُوَ فَلۡيُمۡلِلۡ وَلِيُّهُۥ بِٱلۡعَدۡلِۚ '
          'وَٱسۡتَشۡهِدُواْ شَهِيدَيۡنِ مِن رِّجَالِكُمۡۖ فَإِن لَّمۡ يَكُونَا رَجُلَيۡنِ فَرَجُلٞ وَٱمۡرَأَتَانِ مِمَّن تَرۡضَوۡنَ مِنَ ٱلشُّهَدَآءِ '
          'أَن تَضِلَّ إِحۡدَىٰهُمَا فَتُذَكِّرَ إِحۡدَىٰهُمَا ٱلۡأُخۡرَىٰۚ وَلَا يَأۡبَ ٱلشُّهَدَآءُ إِذَا مَا دُعُواْۚ '
          'وَلَا تَسۡـَٔمُوٓاْ أَن تَكۡتُبُوهُ صَغِيرًا أَوۡ كَبِيرًا إِلَىٰٓ أَجَلِهِۦۚ ذَٰلِكُمۡ أَقۡسَطُ عِندَ ٱللَّهِ وَأَقۡوَمُ لِلشَّهَٰدَةِ وَأَدۡنَىٰٓ أَلَّا تَرۡتَابُوٓاْ';

      const denseAyat = [
        Ayah(
          id: 289,
          jozz: 3,
          sora: 2,
          soraName: 'البَقَرَة',
          page: 48,
          lineStart: 1,
          lineEnd: 15,
          ayaNo: 282,
          ayaText: '$denseLongText\u00A0٢٨٢',
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FullPageMushaf(
              pageNumber: 48,
              pageAyat: denseAyat,
              mistakeCounts: const {289: 1},
              hasNoteMap: const {289: true},
              onAyahTap: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(Scrollable), findsNothing);
    });

    testWidgets(
        'fits 3-surah dense page (p.604) with 3 banners, zero overflow, and ayah taps',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const page604Ayat = [
        Ayah(
          id: 6222,
          jozz: 30,
          sora: 112,
          soraName: 'الإخلَاص',
          page: 604,
          lineStart: 2,
          lineEnd: 2,
          ayaNo: 1,
          ayaText: 'قُلۡ هُوَ ٱللَّهُ أَحَدٌ\u00A0١',
        ),
        Ayah(
          id: 6223,
          jozz: 30,
          sora: 112,
          soraName: 'الإخلَاص',
          page: 604,
          lineStart: 2,
          lineEnd: 3,
          ayaNo: 2,
          ayaText: 'ٱللَّهُ ٱلصَّمَدُ\u00A0٢',
        ),
        Ayah(
          id: 6224,
          jozz: 30,
          sora: 112,
          soraName: 'الإخلَاص',
          page: 604,
          lineStart: 3,
          lineEnd: 3,
          ayaNo: 3,
          ayaText: 'لَمۡ يَلِدۡ وَلَمۡ يُولَدۡ\u00A0٣',
        ),
        Ayah(
          id: 6225,
          jozz: 30,
          sora: 112,
          soraName: 'الإخلَاص',
          page: 604,
          lineStart: 3,
          lineEnd: 4,
          ayaNo: 4,
          ayaText: 'وَلَمۡ يَكُن لَّهُۥ كُفُوًا أَحَدُۢ\u00A0٤',
        ),
        Ayah(
          id: 6226,
          jozz: 30,
          sora: 113,
          soraName: 'الفَلَق',
          page: 604,
          lineStart: 6,
          lineEnd: 6,
          ayaNo: 1,
          ayaText: 'قُلۡ أَعُوذُ بِرَبِّ ٱلۡفَلَقِ\u00A0١',
        ),
        Ayah(
          id: 6227,
          jozz: 30,
          sora: 113,
          soraName: 'الفَلَق',
          page: 604,
          lineStart: 6,
          lineEnd: 7,
          ayaNo: 2,
          ayaText: 'مِن شَرِّ مَا خَلَقَ\u00A0٢',
        ),
        Ayah(
          id: 6228,
          jozz: 30,
          sora: 113,
          soraName: 'الفَلَق',
          page: 604,
          lineStart: 7,
          lineEnd: 7,
          ayaNo: 3,
          ayaText: 'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ\u00A0٣',
        ),
        Ayah(
          id: 6229,
          jozz: 30,
          sora: 113,
          soraName: 'الفَلَق',
          page: 604,
          lineStart: 8,
          lineEnd: 8,
          ayaNo: 4,
          ayaText: 'وَمِن شَرِّ ٱلنَّفَّـٰثَٰتِ فِي ٱلۡعُقَدِ\u00A0٤',
        ),
        Ayah(
          id: 6230,
          jozz: 30,
          sora: 113,
          soraName: 'الفَلَق',
          page: 604,
          lineStart: 8,
          lineEnd: 9,
          ayaNo: 5,
          ayaText: 'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ\u00A0٥',
        ),
        Ayah(
          id: 6231,
          jozz: 30,
          sora: 114,
          soraName: 'النَّاس',
          page: 604,
          lineStart: 11,
          lineEnd: 11,
          ayaNo: 1,
          ayaText: 'قُلۡ أَعُوذُ بِرَبِّ ٱلنَّاسِ\u00A0١',
        ),
        Ayah(
          id: 6232,
          jozz: 30,
          sora: 114,
          soraName: 'النَّاس',
          page: 604,
          lineStart: 11,
          lineEnd: 12,
          ayaNo: 2,
          ayaText: 'مَلِكِ ٱلنَّاسِ\u00A0٢',
        ),
        Ayah(
          id: 6233,
          jozz: 30,
          sora: 114,
          soraName: 'النَّاس',
          page: 604,
          lineStart: 12,
          lineEnd: 12,
          ayaNo: 3,
          ayaText: 'إِلَٰهِ ٱلنَّاسِ\u00A0٣',
        ),
        Ayah(
          id: 6234,
          jozz: 30,
          sora: 114,
          soraName: 'النَّاس',
          page: 604,
          lineStart: 13,
          lineEnd: 13,
          ayaNo: 4,
          ayaText: 'مِن شَرِّ ٱلۡوَسۡوَاسِ ٱلۡخَنَّاسِ\u00A0٤',
        ),
        Ayah(
          id: 6235,
          jozz: 30,
          sora: 114,
          soraName: 'النَّاس',
          page: 604,
          lineStart: 14,
          lineEnd: 14,
          ayaNo: 5,
          ayaText: 'ٱلَّذِي يُوَسۡوِسُ فِي صُدُورِ ٱلنَّاسِ\u00A0٥',
        ),
        Ayah(
          id: 6236,
          jozz: 30,
          sora: 114,
          soraName: 'النَّاس',
          page: 604,
          lineStart: 15,
          lineEnd: 15,
          ayaNo: 6,
          ayaText: 'مِنَ ٱلۡجِنَّةِ وَٱلنَّاسِ\u00A0٦',
        ),
      ];

      Ayah? tapped;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FullPageMushaf(
              pageNumber: 604,
              pageAyat: page604Ayat,
              mistakeCounts: const {},
              hasNoteMap: const {},
              onAyahTap: (a) => tapped = a,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(Scrollable), findsNothing);
      expect(find.byType(SurahHeaderBanner), findsNWidgets(3));
      expect(find.text('سورة الإخلَاص'), findsOneWidget);
      expect(find.text('سورة الفَلَق'), findsOneWidget);
      expect(find.text('سورة النَّاس'), findsOneWidget);

      final richTexts = tester.widgetList<Text>(
        find.byWidgetPredicate((w) => w is Text && w.textSpan != null),
      );
      final lastSpan =
          (richTexts.last.textSpan! as TextSpan).children!.first as TextSpan;
      (lastSpan.recognizer as TapGestureRecognizer).onTap?.call();
      expect(tapped?.sora, 114);
    });
  });

  group('ReaderSettingsSheet', () {
    testWidgets(
        'shows 3 modes and disables font slider only when full_page is selected',
        (tester) async {
      String selectedMode = SettingsRepository.viewModeMushaf;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ReaderSettingsSheet(
              viewMode: selectedMode,
              themeMode: MushafThemeMode.parchment,
              fontSize: 24,
              onViewModeChanged: (m) => selectedMode = m,
              onThemeChanged: (_) {},
              onFontSizeChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('صفحة كاملة'), findsOneWidget);
      expect(find.text('مصحف مرن'), findsOneWidget);
      expect(find.text('بطاقات'), findsOneWidget);
      expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNotNull);

      await tester.tap(find.text('صفحة كاملة'));
      await tester.pumpAndSettle();
      expect(selectedMode, 'full_page');
      expect(
        find.textContaining('يُضبط حجم الخط تلقائياً'),
        findsOneWidget,
      );
      expect(find.text('تلقائي'), findsOneWidget);
      expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);

      await tester.tap(find.text('بطاقات'));
      await tester.pumpAndSettle();
      expect(selectedMode, 'cards');
      expect(find.textContaining('يُضبط حجم الخط تلقائياً'), findsNothing);
      expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNotNull);
    });
  });

  group('AyahCardV2, AyahBottomSheet, SessionSummaryScreen & RTL PageView', () {
    testWidgets('AyahCardV2 shows badge, mistake pill, and note snippet',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AyahCardV2(
              ayahNumber: 255,
              text: 'ٱللَّهُ لَآ إِلَٰهَ إِلَّا هُوَ\u00A0٢٥٥',
              mistakeCount: 2,
              hasNote: true,
              noteSnippet: 'انتبه للوقف والابتداء هنا',
              themeMode: MushafThemeMode.parchment,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('٢٥٥'), findsOneWidget);
      expect(find.text('٢ أخطاء'), findsOneWidget);
      expect(find.text('انتبه للوقف والابتداء هنا'), findsOneWidget);
    });

    testWidgets('AyahBottomSheet displays breakdown and delete option when noted',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AyahBottomSheet(
              soraName: 'البَقَرَة',
              ayaNo: 2,
              ayaText: 'ذَٰلِكَ ٱلۡكِتَٰبُ لَا رَيۡبَۛ فِيهِۛ\u00A0٢',
              recitationMistakes: 2,
              examMistakes: 1,
              noteContent: 'ملاحظة للتثبيت',
              onRecordMistake: () {},
              onEditNote: () {},
              onDeleteNote: () {},
            ),
          ),
        ),
      );

      expect(find.text('سورة البَقَرَة • آية ٢'), findsOneWidget);
      expect(find.text('التسميع: '), findsOneWidget);
      expect(find.text('الاختبارات: '), findsOneWidget);
      expect(find.text('ملاحظة للتثبيت'), findsOneWidget);
      expect(find.text('تسجيل خطأ'), findsOneWidget);
      expect(find.text('تعديل الملاحظة'), findsOneWidget);
      expect(find.text('حذف الملاحظة'), findsOneWidget);
    });

    testWidgets('SessionSummaryScreen displays stats and home CTA',
        (tester) async {
      final session = Session(
        id: 1,
        startedAt: DateTime(2026, 1, 1, 10, 0),
        endedAt: DateTime(2026, 1, 1, 10, 20),
        startPage: 1,
        endPage: 20,
        endSora: 2,
        endAyah: 141,
        durationSeconds: 1200,
        pagesCount: 20,
        jozzCount: 1.0,
        minutesPerJozz: 20.0,
        mistakesCount: 0,
      );

      await tester.pumpWidget(
        MaterialApp(home: SessionSummaryScreen(session: session)),
      );
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('تقبّل الله منك!'), findsOneWidget);
      expect(find.text('جلسة متقنة بلا أخطاء'), findsOneWidget);
      expect(find.text('00:20:00'), findsOneWidget);
      expect(find.text('العودة للرئيسية'), findsOneWidget);
    });

    testWidgets(
        'RTL PageView (reverse: false) flips like an Arabic Mushaf: L->R advances, R->L returns',
        (tester) async {
      int pageIndex = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: PageView.builder(
                itemCount: 5,
                onPageChanged: (i) => pageIndex = i,
                itemBuilder: (_, i) => Center(child: Text('Page ${i + 1}')),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Page 1'), findsOneWidget);
      // Swipe finger left-to-right (positive dx) to advance to Page 2.
      await tester.drag(find.byType(PageView), const Offset(500, 0));
      await tester.pumpAndSettle();

      expect(pageIndex, 1);
      expect(find.text('Page 2'), findsOneWidget);

      // Swipe finger right-to-left (negative dx) to return to Page 1.
      await tester.drag(find.byType(PageView), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(pageIndex, 0);
      expect(find.text('Page 1'), findsOneWidget);
    });
  });

  group('SessionScreen', () {
    Map<int, List<Ayah>> buildSamplePages() {
      return {
        1: const [
          Ayah(
            id: 1,
            jozz: 1,
            sora: 1,
            soraName: 'الفَاتِحة',
            page: 1,
            lineStart: 1,
            lineEnd: 1,
            ayaNo: 1,
            ayaText: 'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ\u00A0١',
          ),
        ],
        2: const [
          Ayah(
            id: 8,
            jozz: 1,
            sora: 2,
            soraName: 'البَقَرَة',
            page: 2,
            lineStart: 1,
            lineEnd: 1,
            ayaNo: 1,
            ayaText: 'الٓمٓ\u00A0١',
          ),
        ],
        604: const [
          Ayah(
            id: 6236,
            jozz: 30,
            sora: 114,
            soraName: 'النَّاس',
            page: 604,
            lineStart: 15,
            lineEnd: 15,
            ayaNo: 6,
            ayaText: 'مِنَ ٱلۡجِنَّةِ وَٱلنَّاسِ\u00A0٦',
          ),
        ],
      };
    }

    Widget buildSessionApp({
      required ProviderContainer container,
      required int initialPage,
      required _FakeQuranRepository quranRepo,
      required _FakeSettingsRepository settingsRepo,
    }) {
      return UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          ),
          home: SessionScreen(
            initialPage: initialPage,
            quranRepository: quranRepo,
            settingsRepository: settingsRepo,
          ),
        ),
      );
    }

    ProviderContainer createContainer() {
      return ProviderContainer(
        overrides: [
          mistakesProvider.overrideWith(
            (_) => MistakesNotifier(
              repository: _NoopMistakeRepository(),
              initialState: const MistakesState(mistakes: [], isLoading: false),
            ),
          ),
          notesProvider.overrideWith(
            (_) => NotesNotifier(
              repository: _NoopNoteRepository(),
              initialState: const NotesState(notes: [], isLoading: false),
            ),
          ),
        ],
      );
    }

    testWidgets(
        'uses reverse: false RTL swipe and physical left/right bottom arrows',
        (tester) async {
      final container = createContainer();
      final quranRepo = _FakeQuranRepository(buildSamplePages());
      final settingsRepo = _FakeSettingsRepository(
        viewMode: SettingsRepository.viewModeMushaf,
      );

      await tester.pumpWidget(
        buildSessionApp(
          container: container,
          initialPage: 1,
          quranRepo: quranRepo,
          settingsRepo: settingsRepo,
        ),
      );
      await tester.pumpAndSettle();

      // Verify PageView is reverse: false inside RTL Directionality.
      final pageView = tester.widget<PageView>(find.byType(PageView));
      expect(pageView.reverse, isFalse);

      // Verify physical horizontal ordering: LEFT < CENTER < RIGHT.
      final leftArrow = find.byIcon(Icons.chevron_left);
      final rightArrow = find.byIcon(Icons.chevron_right);
      final endSessionBtn = find.text('إنهاء الجلسة');

      final leftCenter = tester.getCenter(leftArrow);
      final centerBtn = tester.getCenter(endSessionBtn);
      final rightCenter = tester.getCenter(rightArrow);

      expect(leftCenter.dx, lessThan(centerBtn.dx));
      expect(centerBtn.dx, lessThan(rightCenter.dx));

      // On page 1: RIGHT (previous) is disabled; LEFT (next) advances to page 2.
      expect(container.read(sessionProvider).currentPage, 1);
      await tester.tap(rightArrow);
      await tester.pumpAndSettle();
      expect(container.read(sessionProvider).currentPage, 1);

      await tester.tap(leftArrow);
      await tester.pumpAndSettle();
      expect(container.read(sessionProvider).currentPage, 2);

      // RIGHT arrow goes back from page 2 to page 1.
      await tester.tap(rightArrow);
      await tester.pumpAndSettle();
      expect(container.read(sessionProvider).currentPage, 1);

      // Swiping L->R advances 1 -> 2; R->L returns 2 -> 1.
      await tester.drag(find.byType(PageView), const Offset(500, 0));
      await tester.pumpAndSettle();
      expect(container.read(sessionProvider).currentPage, 2);

      await tester.drag(find.byType(PageView), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(container.read(sessionProvider).currentPage, 1);

      container.read(sessionProvider.notifier).reset();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      container.dispose();
    });

    testWidgets(
        'disables physical LEFT button on page 604 and renders FullPageMushaf for full_page mode',
        (tester) async {
      final container = createContainer();
      final quranRepo = _FakeQuranRepository(buildSamplePages());
      final settingsRepo = _FakeSettingsRepository(
        viewMode: SettingsRepository.viewModeFullPage,
      );

      await tester.pumpWidget(
        buildSessionApp(
          container: container,
          initialPage: 604,
          quranRepo: quranRepo,
          settingsRepo: settingsRepo,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FullPageMushaf), findsOneWidget);
      expect(container.read(sessionProvider).currentPage, 604);

      await tester.tap(find.byIcon(Icons.chevron_left));
      await tester.pumpAndSettle();
      expect(container.read(sessionProvider).currentPage, 604);

      container.read(sessionProvider.notifier).reset();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      container.dispose();
    });
  });
}
