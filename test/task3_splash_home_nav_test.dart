import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rafiq_al_sard/models/session.dart';
import 'package:rafiq_al_sard/screens/home/home_screen.dart';
import 'package:rafiq_al_sard/screens/settings/settings_screen.dart';
import 'package:rafiq_al_sard/screens/splash_screen.dart';
import 'package:rafiq_al_sard/widgets/quick_jump_sheet.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Task 3 — SplashScreen', () {
    testWidgets(
      'renders cleanly on compact 320x480 viewport, uses AmiriQuran, and transitions to HomeScreen',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(320, 480);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: SplashScreen(),
              ),
            ),
          ),
        );

        // Advance midway through splash animation to reveal text.
        await tester.pump(const Duration(milliseconds: 1200));

        expect(tester.takeException(), isNull);
        final verseFinder = find.text('﴿ وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا ﴾');
        expect(verseFinder, findsOneWidget);

        final verseWidget = tester.widget<Text>(verseFinder);
        expect(verseWidget.style?.fontFamily, contains('AmiriQuran'));

        // Finish splash (~1900ms total) and transition (450ms).
        await tester.pump(const Duration(milliseconds: 900));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 600));

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Task 3 — HomeScreen Dashboard & Unified Shell', () {
    testWidgets(
      'renders Khatma Hero Card, 2x2 stats, quick actions without overflow on 320x640',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final sampleSession = Session(
          id: 1,
          startedAt: DateTime(2026, 12, 30, 10, 0),
          endedAt: DateTime(2026, 12, 30, 10, 30),
          startPage: 20,
          endPage: 45,
          endSora: 3,
          endAyah: 120,
          durationSeconds: 1800,
          pagesCount: 26,
          jozzCount: 1.3,
          minutesPerJozz: 23.1,
          mistakesCount: 2,
        );

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: HomeScreen(
                  initialData: HomeDashboardData(
                    lastPage: 45,
                    lastSoraName: 'آل عمران',
                    currentJozz: 3,
                    khatmaNumber: 2,
                    totalSessions: 12,
                    totalMistakes: 5,
                    avgMinutesPerJozz: 24.5,
                    avgMistakesPerSession: 0.4,
                    lastSession: sampleSession,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 900));

        expect(tester.takeException(), isNull);

        // Hero Card
        expect(find.text('الختمة 2'), findsOneWidget);
        expect(find.text('الجزء 3'), findsOneWidget);
        expect(find.text('آل عمران • صفحة 45'), findsOneWidget);
        expect(find.text('صفحة 45 من 604 — 7.5%'), findsOneWidget);
        expect(find.text('أكمل السرد'), findsOneWidget);
        expect(find.text('اختر صفحة للبدء'), findsOneWidget);

        // 2x2 Quick Stats Grid
        expect(find.text('إجمالي الجلسات'), findsOneWidget);
        expect(find.text('12'), findsOneWidget);
        expect(find.text('إجمالي الأخطاء'), findsOneWidget);
        expect(find.text('5'), findsOneWidget);
        expect(find.text('متوسط د/جزء'), findsOneWidget);
        expect(find.text('24.5'), findsOneWidget);
        expect(find.text('متوسط الأخطاء/جلسة'), findsOneWidget);
        expect(find.text('0.4'), findsOneWidget);

        // Quick Actions
        expect(find.text('اختبار الأخطاء السريع'), findsOneWidget);
        expect(find.text('مراجعة آخر جلسة'), findsOneWidget);
        expect(find.text('صفحة 20 → 45 • 2 أخطاء'), findsOneWidget);
      },
    );

    testWidgets(
      'switches all 4 tabs with one Scaffold and zero nested AppBars',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: Directionality(
                textDirection: TextDirection.rtl,
                child: HomeScreen(
                  initialData: HomeDashboardData(),
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 900));

        // Tab 0: الرئيسية
        expect(find.byType(Scaffold), findsOneWidget);
        expect(find.byType(AppBar), findsNothing);
        expect(find.text('رفيق السرد'), findsOneWidget);

        // Tab 1: المراجعة
        await tester.tap(find.text('المراجعة'));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(Scaffold), findsOneWidget);
        expect(find.byType(AppBar), findsNothing);
        expect(find.text('المراجعة'), findsNWidgets(2)); // header + nav label

        // Tab 2: المتشابهات
        await tester.tap(find.text('المتشابهات'));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(Scaffold), findsOneWidget);
        expect(find.byType(AppBar), findsNothing);
        expect(find.text('المتشابهات'), findsNWidgets(2));

        // Tab 3: الإحصائيات
        await tester.tap(find.text('الإحصائيات'));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(Scaffold), findsOneWidget);
        expect(find.byType(AppBar), findsNothing);
        expect(find.text('الإحصائيات'), findsNWidgets(2));

        // Back to Tab 0: الرئيسية
        await tester.tap(find.text('الرئيسية'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump(const Duration(milliseconds: 900));
        expect(find.byType(Scaffold), findsOneWidget);
        expect(find.byType(AppBar), findsNothing);
        expect(find.text('رفيق السرد'), findsOneWidget);
      },
    );

    testWidgets('tapping اختر صفحة للبدء opens QuickJumpSheet',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: HomeScreen(
                initialData: HomeDashboardData(),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));

      await tester.tap(find.text('اختر صفحة للبدء'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(QuickJumpSheet), findsOneWidget);
      expect(find.text('انتقال سريع'), findsOneWidget);
    });

    testWidgets('refreshes dashboard data when returning from SettingsScreen',
        (WidgetTester tester) async {
      int loadCalls = 0;
      Future<HomeDashboardData> fakeLoader() async {
        loadCalls++;
        if (loadCalls == 1) {
          return const HomeDashboardData(lastPage: 1);
        }
        return const HomeDashboardData(
          lastPage: 45,
          lastSoraName: 'آل عمران',
          currentJozz: 3,
        );
      }

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: HomeScreen(dataLoader: fakeLoader),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));

      expect(loadCalls, 1);
      expect(find.text('صفحة 1 من 604 — 0.2%'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(SettingsScreen), findsOneWidget);

      Navigator.of(tester.element(find.byType(SettingsScreen))).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 900));

      expect(loadCalls, 2);
      expect(find.text('صفحة 45 من 604 — 7.5%'), findsOneWidget);
    });
  });
}
