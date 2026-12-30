import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/app_design.dart';
import '../core/typography.dart';
import '../providers/mistakes_provider.dart';
import '../providers/mutashabih_provider.dart';
import '../providers/notes_provider.dart';
import '../repositories/quran_repository.dart';
import '../repositories/settings_repository.dart';
import 'home/home_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _starController;
  late AnimationController _exitController;
  late Animation<double> _lightReveal;
  late Animation<double> _textFade;
  late Animation<double> _contentScale;

  final SettingsRepository _settingsRepo = SettingsRepository();
  final QuranRepository _quranRepo = QuranRepository();

  @override
  void initState() {
    super.initState();
    Future.microtask(_preloadUserState);

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    );

    _starController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );

    _lightReveal = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.05, 0.55, curve: Curves.easeOutCubic),
    );

    _textFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.25, 0.75, curve: Curves.easeOut),
    );

    _contentScale = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.22, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _mainController.forward();

    _mainController.addListener(() {
      if (_mainController.value >= 0.80 &&
          !_exitController.isAnimating &&
          !_exitController.isCompleted) {
        _exitController.forward();
      }
    });

    _mainController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateToHome();
      }
    });
  }

  Future<void> _preloadUserState() async {
    if (!mounted) return;

    // Preload Riverpod user state & warm QuranRepository caches during splash.
    final tasks = <Future<void>>[
      ref.read(mistakesProvider.notifier).loadMistakes(),
      ref.read(notesProvider.notifier).loadNotes(),
      ref.read(mutashabihatProvider.notifier).loadGroups(),
      _warmQuranCache(),
    ];

    try {
      await Future.wait(tasks);
    } catch (_) {
      // Non-fatal: individual screens handle fallback loading safely.
    }
  }

  Future<void> _warmQuranCache() async {
    try {
      final lastPage = await _settingsRepo.getLastPage();
      final safePage = (lastPage >= 1 && lastPage <= 604) ? lastPage : 1;
      await Future.wait([
        _quranRepo.getPage(safePage),
        _quranRepo.getAllSurahs(),
        _quranRepo.getSurahStartPages(),
      ]);
    } catch (_) {
      // Non-fatal if database is not available yet (e.g. unit/widget tests).
    }
  }

  void _navigateToHome() {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 1.03, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  @override
  void dispose() {
    _mainController.dispose();
    _starController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      body: Stack(
        children: [
          Positioned.fill(
            child: _buildAnimatedBackground(),
          ),
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _exitController,
              builder: (context, _) {
                final exitProgress = _exitController.value;
                return Container(
                  color: AppDesign.bgDeep.withValues(alpha: exitProgress * 0.7),
                  child: Center(
                    child: Container(
                      width: 150 * exitProgress,
                      height: 150 * exitProgress,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            AppDesign.gold.withValues(alpha: 0.15 * exitProgress),
                        boxShadow: [
                          BoxShadow(
                            color: AppDesign.gold
                                .withValues(alpha: 0.4 * exitProgress),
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
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDesign.space24,
                  vertical: AppDesign.space24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: _buildLightReveal(),
                ),
              ),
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
        );
      },
    );
  }

  Widget _buildLightReveal() {
    return AnimatedBuilder(
      animation: _mainController,
      builder: (context, _) {
        final revealWidth = _lightReveal.value * 260.0;
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 160),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (_lightReveal.value > 0.05)
                Positioned.fill(
                  child: Center(
                    child: Container(
                      width: revealWidth,
                      height: 120 * _lightReveal.value,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(120),
                        gradient: RadialGradient(
                          colors: [
                            AppDesign.gold
                                .withValues(alpha: 0.22 * _lightReveal.value),
                            AppDesign.gold
                                .withValues(alpha: 0.06 * _lightReveal.value),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              Opacity(
                opacity: _textFade.value,
                child: Transform.scale(
                  scale: _contentScale.value,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomPaint(
                        size: const Size(44, 44),
                        painter: _IslamicStarPainter(progress: _textFade.value),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'رفيق السرد',
                        textAlign: TextAlign.center,
                        style: AppTypography.arabicTitle(color: AppDesign.gold)
                            .copyWith(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(
                              color: AppDesign.gold.withValues(alpha: 0.65),
                              blurRadius: 18,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '﴿ وَرَتِّلِ الْقُرْآنَ تَرْتِيلًا ﴾',
                        textAlign: TextAlign.center,
                        style: AppTypography.quranAyah(
                          color: AppDesign.gold,
                          fontSize: 20,
                          height: 1.8,
                        ).copyWith(
                          shadows: [
                            Shadow(
                              color: AppDesign.gold.withValues(alpha: 0.45),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'اقرأ ورتل كما كنت ترتل في الدنيا',
                        textAlign: TextAlign.center,
                        style: AppTypography.caption(
                          color: AppDesign.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SpiritualSkyPainter extends CustomPainter {
  final double starPulse;
  final double lightProgress;
  _SpiritualSkyPainter({required this.starPulse, required this.lightProgress});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final center = Offset(size.width / 2, size.height / 2);

    for (int i = 0; i < 70; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final baseRadius = 0.5 + random.nextDouble() * 1.2;
      final radius =
          baseRadius * (0.7 + 0.5 * math.sin(starPulse * math.pi * 2 + i));
      final opacity =
          (0.5 + 0.5 * math.cos(starPulse * math.pi * 3 + i)).clamp(0.3, 1.0);
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()..color = Colors.white.withValues(alpha: opacity * 0.8),
      );
    }

    final outerPath = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(size.width * 0.85, size.height * 0.15),
        radius: 45,
      ));
    final innerPath = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(size.width * 0.85 - 15, size.height * 0.15 + 5),
        radius: 35,
      ));
    final crescentPath =
        Path.combine(PathOperation.difference, outerPath, innerPath);
    canvas.drawPath(
      crescentPath,
      Paint()
        ..color = AppDesign.gold.withValues(alpha: 0.12 + lightProgress * 0.1)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.15),
      55,
      Paint()
        ..color = AppDesign.gold.withValues(alpha: 0.05 * lightProgress)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15),
    );

    if (lightProgress > 0) {
      final lightPaint = Paint()
        ..shader = RadialGradient(
          center: Alignment.center,
          radius: 0.6 * lightProgress,
          colors: [
            AppDesign.gold.withValues(alpha: 0.15 * lightProgress),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.5));
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), lightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) =>
      oldDelegate is! _SpiritualSkyPainter ||
      oldDelegate.starPulse != starPulse ||
      oldDelegate.lightProgress != lightProgress;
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
        ..color = AppDesign.gold.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppDesign.gold.withValues(alpha: 0.2)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) =>
      oldDelegate is! _IslamicStarPainter || oldDelegate.progress != progress;
}
