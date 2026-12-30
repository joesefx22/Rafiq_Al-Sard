import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rafiq_al_sard/core/app_design.dart';
import 'package:rafiq_al_sard/models/ayah.dart';
import 'package:rafiq_al_sard/models/session.dart';
import 'package:rafiq_al_sard/providers/session_provider.dart';
import 'package:rafiq_al_sard/screens/session/session_summary_screen.dart';
import 'package:rafiq_al_sard/utils/quran_helpers.dart';
import 'package:rafiq_al_sard/widgets/ayah_bottom_sheet.dart';
import 'package:rafiq_al_sard/widgets/ayah_card.dart';
import 'package:rafiq_al_sard/widgets/mushaf_page.dart';
import 'package:rafiq_al_sard/widgets/surah_header_banner.dart';
import 'package:rafiq_al_sard/widgets/timer_widget.dart';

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

    testWidgets('RTL reverse PageView advances to next page on right-to-left swipe',
        (tester) async {
      int pageIndex = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: PageView.builder(
                reverse: true,
                itemCount: 5,
                onPageChanged: (i) => pageIndex = i,
                itemBuilder: (_, i) => Center(child: Text('Page ${i + 1}')),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Page 1'), findsOneWidget);
      // Swipe finger right-to-left (negative dx) to go to Page 2.
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();

      expect(pageIndex, 1);
      expect(find.text('Page 2'), findsOneWidget);
    });
  });
}
