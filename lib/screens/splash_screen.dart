import 'package:flutter/material.dart';
import '../core/app_design.dart';
import 'home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _mainController;

  @override
  void initState() {
    super.initState();
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _mainController.forward();

    Future.delayed(const Duration(seconds: 4), () {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      body: AnimatedBuilder(
        animation: _mainController,
        builder: (context, child) {
          final progress = _mainController.value; // 0.0 -> 1.0
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // الختم الذهبي
                Transform.scale(
                  scale: 0.8 + (0.4 * progress.clamp(0.0, 0.5) * 2),
                  child: Transform.rotate(
                    angle: 0.1 * (1 - progress.clamp(0.0, 0.5) * 2),
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppDesign.gold, width: 2),
                        boxShadow: progress > 0.5 ? AppDesign.shadowGlow : [],
                      ),
                      child: const Icon(Icons.menu_book_rounded, color: AppDesign.gold, size: 48),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // النص
                AnimatedOpacity(
                  opacity: progress > 0.3 ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 400),
                  child: Column(
                    children: [
                      Text(
                        'رفيق السرد',
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppDesign.gold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'رفيقك في رحلة القرآن الكريم',
                        style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 16,
                          color: AppDesign.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '﴿ ورتل القرآن ترتيلا ﴾',
                        style: TextStyle(
                          fontFamily: 'UthmanicHafs',
                          fontSize: 20,
                          color: AppDesign.gold.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}