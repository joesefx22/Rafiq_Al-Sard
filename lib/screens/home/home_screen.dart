import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';
import '../../repositories/settings_repository.dart';
import '../../repositories/quran_repository.dart';
import '../../repositories/session_repository.dart';
import '../../repositories/mistake_repository.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/animated_button.dart';
import '../session/session_screen.dart';
import '../review/review_screen.dart';
import '../exam/exam_setup_screen.dart';
import '../mutashabihat/mutashabihat_screen.dart';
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
  String lastSoraName = '';
  int khatmaNumber = 1;
  bool loading = true;
  int totalSessions = 0;
  int totalMistakes = 0;
  double avgMistakesPerSession = 0;
  double avgMinutesPerJozz = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final page = await _settingsRepo.getLastPage();
      final ayahId = await _settingsRepo.getLastAyahId();
      final khatma = await _settingsRepo.getKhatmaNumber();

      final ayah = await _quranRepo.getAyah(ayahId);
      final soraName = ayah?.soraName ?? 'الفاتحة';

      final sessions = await _sessionRepo.getAllSessions();
      final totalMistakesCount = await _mistakeRepo.getTotalMistakesCount();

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
          lastPage = page;
          lastSoraName = soraName;
          khatmaNumber = khatma;
          totalSessions = sessions.length;
          totalMistakes = totalMistakesCount;
          avgMinutesPerJozz = avgJozz;
          avgMistakesPerSession = avgMistakes;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        backgroundColor: AppColors.primaryBg,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(
        title: Text('المرافق', style: AppTypography.arabicTitle()),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.mutedText),
            onPressed: () {
              setState(() => loading = true);
              _loadData();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            PremiumCard(
              padding: const EdgeInsets.all(24),
              margin: const EdgeInsets.symmetric(horizontal: 16),
              borderColor: AppColors.goldAccent.withOpacity(0.3),
              child: Column(
                children: [
                  Text('الختمة $khatmaNumber', style: AppTypography.numberLarge(color: AppColors.goldAccent)),
                  const SizedBox(height: 12),
                  Text('آخر موضع', style: AppTypography.caption()),
                  const SizedBox(height: 6),
                  Text('$lastSoraName - صفحة $lastPage', style: AppTypography.arabicTitle()),
                  const SizedBox(height: 20),
                  AnimatedButton(
                    backgroundColor: AppColors.primaryAccent,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => SessionScreen(initialPage: lastPage)),
                      ).then((_) => _loadData());
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.play_arrow_rounded, color: Colors.white),
                        const SizedBox(width: 8),
                        Text('بدء جلسة جديدة', style: AppTypography.arabicBody(color: Colors.white)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(child: _buildStat(Icons.history, 'الجلسات', '$totalSessions')),
                  const SizedBox(width: 12),
                  Expanded(child: _buildStat(Icons.error_outline, 'الأخطاء', '$totalMistakes', valueColor: AppColors.singleMistakeFg)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildStat(Icons.trending_up, 'متوسط الخطأ', avgMistakesPerSession.toStringAsFixed(1), valueColor: AppColors.goldAccent)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildStat(Icons.timer, 'د/جزء', avgMinutesPerJozz.toStringAsFixed(1), valueColor: AppColors.primaryAccent)),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _menuButton('مراجعة الأخطاء والملاحظات', Icons.auto_stories, () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ReviewScreen()));
                  }),
                  const SizedBox(height: 12),
                  _menuButton('اختبار الأخطاء', Icons.quiz, () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ExamSetupScreen()));
                  }),
                  const SizedBox(height: 12),
                  _menuButton('المتشابهات', Icons.compare_arrows, () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const MutashabihatScreen()));
                  }),
                  const SizedBox(height: 12),
                  _menuButton('الإعدادات', Icons.settings_outlined, () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(IconData icon, String label, String value, {Color? valueColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.glassBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        children: [
          Icon(icon, size: 22, color: valueColor ?? AppColors.mutedText),
          const SizedBox(height: 8),
          Text(value, style: AppTypography.numberMedium(color: valueColor ?? AppColors.warmWhite)),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center, style: AppTypography.caption()),
        ],
      ),
    );
  }

  Widget _menuButton(String label, IconData icon, VoidCallback onTap) {
    return AnimatedButton(
      backgroundColor: AppColors.glassBg,
      onPressed: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryAccent, size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label, style: AppTypography.arabicBody(), textAlign: TextAlign.right),
          ),
          const Icon(Icons.arrow_forward_ios, color: AppColors.mutedText, size: 18),
        ],
      ),
    );
  }
}