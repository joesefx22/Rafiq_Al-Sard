import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/app_design.dart';
import '../core/typography.dart';
import '../repositories/settings_repository.dart';
import 'home/home_screen.dart'; // إعادة التوجيه إلى الرئيسية

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _starController;
  late AnimationController _verseController;
  late AnimationController _exitController; // متحكم الخروج التدريجي
  late Animation<double> _lightReveal;
  late Animation<double> _textFade;
  late Animation<double> _exitFade;

  final SettingsRepository _settingsRepo = SettingsRepository();
  int _lastPage = 1;

  @override
  void initState() {
    super.initState();
    _loadLastPage();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    _starController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _verseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    // متحكم الخروج: يبدأ قبل النهاية بـ 400ms
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _lightReveal = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.1, 0.6, curve: Curves.easeInOut),
    );

    _textFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.5, 0.9, curve: Curves.easeIn),
    );

    _exitFade = CurvedAnimation(
      parent: _exitController,
      curve: Curves.easeIn,
    );

    _mainController.forward();
    _verseController.forward();

    // بدء الخروج قبل النهاية بـ 400ms
    _mainController.addListener(() {
      if (_mainController.value >= 0.85 && !_exitController.isAnimating && !_exitController.isCompleted) {
        _exitController.forward();
      }
    });

    _mainController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateToHome();
      }
    });
  }

  Future<void> _loadLastPage() async {
    try {
      final page = await _settingsRepo.getLastPage();
      if (page > 0 && page <= 604) {
        if (mounted) setState(() => _lastPage = page);
      }
    } catch (_) {}
  }

  void _navigateToHome() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 1.05, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _mainController.dispose();
    _starController.dispose();
    _verseController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // الخلفية الحية
          _buildAnimatedBackground(),
          // تأثير الخروج التدريجي (اختفاء النجوم + زيادة التوهج)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _exitController,
              builder: (context, _) {
                final exitProgress = _exitController.value;
                return Container(
                  color: Colors.black.withOpacity(exitProgress * 0.7),
                  child: Center(
                    child: Container(
                      width: 150 * exitProgress,
                      height: 150 * exitProgress,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppDesign.gold.withOpacity(0.15 * exitProgress),
                        boxShadow: [
                          BoxShadow(
                            color: AppDesign.gold.withOpacity(0.4 * exitProgress),
                            blurRadius: 30 * exitProgress,
                            spreadRadius: 10 * exitProgress,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // المحتوى الرئيسي
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                _buildLightReveal(),
                const Spacer(flex: 1),
                _buildVerseReveal(),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedBuilder(
      animation: Listenable.merge([_starController, _lightReveal]),
      builder: (context, _) {
        return CustomPaint(
          painter: _SpiritualSkyPainter(
            starPulse: _starController.value,
            lightProgress: _lightReveal.value,
          ),
          size: MediaQuery.of(context).size,
        );
      },
    );
  }

  Widget _buildLightReveal() {
    return AnimatedBuilder(
      animation: _mainController,
      builder: (context, _) {
        final revealWidth = _lightReveal.value * 250.0;
        return SizedBox(
          width: 250,
          height: 140,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (_lightReveal.value > 0.1)
                Positioned(
                  bottom: 0,
                  child: Container(
                    width: revealWidth,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppDesign.gold.withOpacity(0.3 * _lightReveal.value),
                          AppDesign.gold.withOpacity(0.6 * _lightReveal.value),
                        ],
                      ),
                    ),
                  ),
                ),
              Opacity(
                opacity: _textFade.value,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // الزخرفة الإسلامية (نجمة)
                    CustomPaint(
                      size: const Size(40, 40),
                      painter: _IslamicStarPainter(progress: _textFade.value),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'رفيق السرد',
                      style: AppTypography.arabicTitle(color: AppDesign.gold).copyWith(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(color: AppDesign.gold.withOpacity(0.7), blurRadius: 20),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    // الآية الكريمة
                    Text(
                      '﴿ وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا ﴾',
                      style: TextStyle(
                        fontFamily: 'UthmanicHafs',
                        fontSize: 18,
                        color: AppDesign.gold,
                        height: 1.8,
                        shadows: [
                          Shadow(color: AppDesign.gold.withOpacity(0.5), blurRadius: 6),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'اقرأ ورتل كما كنت ترتل في الدنيا',
                      style: AppTypography.caption(color: AppDesign.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVerseReveal() {
    // استخدمنا الآية في الأعلى، لذلك هذه الوظيفة يمكن أن تكون فارغة أو تحتفظ بشيء إضافي
    return const SizedBox.shrink();
  }
}

// --------------------------------------------
// رسام الخلفية (نجوم متحركة، هلال محسن، ضباب)
// --------------------------------------------
class _SpiritualSkyPainter extends CustomPainter {
  final double starPulse;
  final double lightProgress;
  _SpiritualSkyPainter({required this.starPulse, required this.lightProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final center = Offset(size.width / 2, size.height / 2);

    // النجوم المتلألئة
    for (int i = 0; i < 70; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final baseRadius = 0.5 + random.nextDouble() * 1.2;
      final radius = baseRadius * (0.7 + 0.5 * math.sin(starPulse * math.pi * 2 + i));
      final opacity = (0.5 + 0.5 * math.cos(starPulse * math.pi * 3 + i)).clamp(0.3, 1.0);
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()..color = Colors.white.withOpacity(opacity * 0.8),
      );
    }

    // هلال باستخدام PathOperation.difference
    final outerPath = Path()..addOval(Rect.fromCircle(center: Offset(size.width * 0.85, size.height * 0.15), radius: 45));
    final innerPath = Path()..addOval(Rect.fromCircle(center: Offset(size.width * 0.85 - 15, size.height * 0.15 + 5), radius: 35));
    final crescentPath = Path.combine(PathOperation.difference, outerPath, innerPath);
    canvas.drawPath(
      crescentPath,
      Paint()..color = AppDesign.gold.withOpacity(0.12 + lightProgress * 0.1)..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.15),
      55,
      Paint()..color = AppDesign.gold.withOpacity(0.05 * lightProgress)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15),
    );

    // شعاع النور من المركز
    if (lightProgress > 0) {
      final lightPaint = Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 0.6 * lightProgress,
          colors: [
            AppDesign.gold.withOpacity(0.15 * lightProgress),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.5));
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), lightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _IslamicStarPainter extends CustomPainter {
  final double progress;
  _IslamicStarPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2 * progress;
    final innerRadius = outerRadius * 0.4;
    final path = Path();
    const int points = 8;
    for (int i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final angle = (i / (points * 2)) * 2 * math.pi - math.pi / 2;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = AppDesign.gold.withOpacity(0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppDesign.gold.withOpacity(0.2)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}