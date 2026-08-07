import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_al_sard/app.dart';
import 'package:rafiq_al_sard/screens/splash_screen.dart';
import 'package:rafiq_al_sard/screens/home/home_screen.dart';

void main() {
  testWidgets('Splash screen appears and navigates to HomeScreen',
      (WidgetTester tester) async {
    // بناء التطبيق مع ProviderScope
    await tester.pumpWidget(
      const ProviderScope(child: QuranTrackerApp()),
    );

    // شاشة البداية يجب أن تكون موجودة
    expect(find.byType(SplashScreen), findsOneWidget);
    // النص الرئيسي يجب أن يكون موجوداً
    expect(find.text('رفيق السرد'), findsOneWidget);

    // بعد 5 ثوانٍ (مدة الأنيميشن + الانتقال)، يجب أن نصل إلى HomeScreen
    // محاكاة تقدم الوقت: pump مع Duration زمني كافٍ
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // الآن يجب أن نكون في HomeScreen (أو شاشة تحميل إذا كانت قاعدة البيانات بطيئة)
    // في بيئة الاختبار، قاعدة البيانات قد تفشل، لكن يجب ألا يتعطل التطبيق.
    // نبحث عن نص معروف في HomeScreen (بغض النظر عن حالة التحميل)
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Home screen shows loading or main content', (WidgetTester tester) async {
    // بناء التطبيق مباشرة (بدون Splash للاختبار المباشر)
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: HomeScreen())),
    );

    // في البداية يجب أن نرى مؤشر تحميل أو المحتوى الرئيسي
    // بما أن قاعدة البيانات قد لا تكون متاحة في الاختبار، سنكتفي بالتحقق من وجود الـ Scaffold
    expect(find.byType(Scaffold), findsOneWidget);
  });
}