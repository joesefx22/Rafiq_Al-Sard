import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rafiq_al_sard/app.dart';
import 'package:rafiq_al_sard/core/app_design.dart';
import 'package:rafiq_al_sard/core/typography.dart';
import 'package:rafiq_al_sard/screens/home/home_screen.dart';
import 'package:rafiq_al_sard/screens/splash_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('QuranTrackerApp configures RTL, dark theme, and SplashScreen',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: QuranTrackerApp()),
    );

    // App boots on SplashScreen with global RTL directionality.
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('رفيق السرد'), findsOneWidget);

    final splashContext = tester.element(find.byType(SplashScreen));
    expect(Directionality.of(splashContext), TextDirection.rtl);

    final theme = Theme.of(splashContext);
    expect(theme.useMaterial3, isTrue);
    expect(theme.scaffoldBackgroundColor, AppDesign.bgDeep);

    // Advance past splash animation (1900ms) and route transition (450ms).
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('HomeScreen renders cleanly inside MaterialApp',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: HomeScreen(),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('رفيق السرد'), findsOneWidget);
  });

  test('toArabicDigits converts digits to Arabic-Indic numerals', () {
    expect(toArabicDigits(0), '٠');
    expect(toArabicDigits(1234567890), '١٢٣٤٥٦٧٨٩٠');
    expect(AppTypography.toArabicDigits(286), '٢٨٦');
  });

  test('MushafThemeMode resolves keys safely with parchment default', () {
    expect(MushafThemeMode.fromKey('parchment'), MushafThemeMode.parchment);
    expect(MushafThemeMode.fromKey('night'), MushafThemeMode.night);
    expect(MushafThemeMode.fromKey('amoled'), MushafThemeMode.amoled);
    expect(MushafThemeMode.fromKey('unknown'), MushafThemeMode.parchment);
    expect(MushafThemeMode.fromKey(null), MushafThemeMode.parchment);
    expect(
      AppDesign.mushafPalette(MushafThemeMode.amoled).background,
      const Color(0xFF000000),
    );
  });
}
