import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../models/session.dart';
import '../../repositories/settings_repository.dart';
import '../../repositories/quran_repository.dart';
import '../../repositories/session_repository.dart';
import '../../repositories/mistake_repository.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/animated_button.dart';
import '../session/session_screen.dart';
import '../review/review_screen.dart';
import '../exam/exam_setup_screen.dart';
import '../mutashabihat/mutashabihat_screen.dart';
import '../stats/stats_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _settingsRepo = SettingsRepository();
  final _quranRepo = QuranRepository();
  final _sessionRepo = SessionRepository();
  final _mistakeRepo = MistakeRepository();

  int lastPage = 1;
  String lastSoraName = 'الفاتحة';
  int khatmaNumber = 1;
  bool loading = true;
  int totalSessions = 0;
  int totalMistakes = 0;
  double avgMistakesPerSession = 0;
  double avgMinutesPerJozz = 0;

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      lastPage = await _settingsRepo.getLastPage();
    } catch (_) { lastPage = 1; }
    try {
      final lastAyahId = await _settingsRepo.getLastAyahId();
      final ayah = await _quranRepo.getAyah(lastAyahId);
      lastSoraName = ayah?.soraName ?? 'الفاتحة';
    } catch (_) { lastSoraName = 'الفاتحة'; }
    try {
      khatmaNumber = await _settingsRepo.getKhatmaNumber();
    } catch (_) { khatmaNumber = 1; }
    List<Session> sessions = [];
    try {
      sessions = await _sessionRepo.getAllSessions();
    } catch (_) {}
    int mistakesCount = 0;
    try {
      mistakesCount = await _mistakeRepo.getTotalMistakesCount();
    } catch (_) {}

    double totalMinutesPerJozz = 0;
    int totalMistakesSum = 0;
    for (final s in sessions) {
      totalMinutesPerJozz += s.minutesPerJozz;
      totalMistakesSum += s.mistakesCount;
    }
    final avgJozz = sessions.isEmpty ? 0.0 : totalMinutesPerJozz / sessions.length;
    final avgMistakes = sessions.isEmpty ? 0.0 : totalMistakesSum / sessions.length;

    if (mounted) {
      setState(() {
        totalSessions = sessions.length;
        totalMistakes = mistakesCount;
        avgMinutesPerJozz = avgJozz;
        avgMistakesPerSession = avgMistakes;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      body: Stack(
        children: [
          // خلفية النجوم والهلال
          Positioned.fill(
            child: CustomPaint(painter: _StarsPainter()),
          ),
          Positioned(
            top: -60,
            right: -40,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: -0.05, end: 0.05),
              duration: const Duration(seconds: 4),
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(value * 20, value * 10),
                  child: child,
                );
              },
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppDesign.gold.withOpacity(0.15),
                      blurRadius: 80,
                      spreadRadius: 40,
                    ),
                  ],
                ),
                child: CustomPaint(painter: _CrescentPainter()),
              ),
            ),
          ),
          // المحتوى الرئيسي
          SafeArea(
            child: Column(
              children: [
                // شريط العنوان
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'رفيق السرد',
                        style: TextStyle(
                          color: AppDesign.gold,
                          fontFamily: 'Tajawal',
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.settings_outlined, color: AppDesign.gold),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SettingsScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
                // المحتوى القابل للتبديل
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: _buildBody(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
      // زر عائم لاختبار الأخطاء يظهر فقط في تبويب الأخطاء
      floatingActionButton: _currentIndex == 1
          ? FloatingActionButton(
              backgroundColor: AppDesign.gold,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ExamSetupScreen()),
                );
              },
              child: Icon(Icons.quiz, color: AppDesign.bgDeep),
            )
          : null,
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildSessionTab();
      case 1:
        return const ReviewScreen();
      case 2:
        return const MutashabihatScreen();
      case 3:
        return const StatsScreen();
      default:
        return _buildSessionTab();
    }
  }

  Widget _buildSessionTab() {
    if (loading) {
      return Center(child: CircularProgressIndicator(color: AppDesign.gold));
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          HeroCard(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Text('الختمة $khatmaNumber',
                    style: AppTypography.numberLarge(color: AppDesign.gold)),
                const SizedBox(height: 8),
                Text('آخر موضع',
                    style: TextStyle(color: AppDesign.textSecondary, fontSize: 13)),
                const SizedBox(height: 4),
                Text('$lastSoraName - صفحة $lastPage',
                    style: AppTypography.arabicTitle(color: AppDesign.textPrimary)),
                const SizedBox(height: 24),
                AnimatedButton(
                  backgroundColor: AppDesign.gold,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => SessionScreen(initialPage: lastPage)),
                    ).then((_) => _loadData());
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow_rounded, color: AppDesign.bgDeep),
                      const SizedBox(width: 8),
                      Text('بدء جلسة جديدة',
                          style: AppTypography.arabicBody(color: AppDesign.bgDeep)),
                    ],
                  ),
                ),
              ],
            ),
          ).animate().slideY(begin: 0.2, end: 0, duration: 600.ms, curve: Curves.easeOut).fadeIn(),
          const SizedBox(height: 24),
          // الإحصائيات السريعة
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildStat(Icons.history, 'الجلسات', '$totalSessions')
                    .animate(delay: 100.ms).slideY(begin: 0.3, end: 0).fadeIn(),
                const SizedBox(width: 12),
                _buildStat(Icons.error_outline, 'الأخطاء', '$totalMistakes',
                        valueColor: AppDesign.danger)
                    .animate(delay: 200.ms).slideY(begin: 0.3, end: 0).fadeIn(),
                const SizedBox(width: 12),
                _buildStat(Icons.timer, 'د/جزء', avgMinutesPerJozz.toStringAsFixed(1))
                    .animate(delay: 300.ms).slideY(begin: 0.3, end: 0).fadeIn(),
                const SizedBox(width: 12),
                _buildStat(Icons.trending_up, 'متوسط',
                        avgMistakesPerSession.toStringAsFixed(1),
                        valueColor: AppDesign.gold)
                    .animate(delay: 400.ms).slideY(begin: 0.3, end: 0).fadeIn(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(IconData icon, String label, String value, {Color? valueColor}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppDesign.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppDesign.glassBorder),
          boxShadow: AppDesign.shadowSoft,
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: valueColor ?? AppDesign.textSecondary),
            const SizedBox(height: 8),
            Text(value,
                style: AppTypography.numberMedium(color: valueColor ?? AppDesign.textPrimary)),
            const SizedBox(height: 4),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AppDesign.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: AppDesign.surface.withOpacity(0.8),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.home_rounded, 'الجلسة', 0),
              _buildNavItem(Icons.error_outline, 'الأخطاء', 1),
              _buildNavItem(Icons.compare_arrows_rounded, 'المتشابهات', 2),
              _buildNavItem(Icons.bar_chart_rounded, 'الإحصائيات', 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppDesign.gold.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: isSelected ? AppDesign.gold : AppDesign.textSecondary, size: 24),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isSelected ? AppDesign.gold : AppDesign.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// رسام النجوم (نفس السابق)
class _StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.6);
    final random = Random(123);
    for (int i = 0; i < 40; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.5 + 0.5;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// رسام الهلال (نفس السابق)
class _CrescentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppDesign.gold.withOpacity(0.4);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 70.0;
    canvas.drawCircle(center, radius, paint);
    final erasePaint = Paint()..blendMode = BlendMode.clear;
    canvas.drawCircle(center + const Offset(15, -10), radius * 0.85, erasePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}