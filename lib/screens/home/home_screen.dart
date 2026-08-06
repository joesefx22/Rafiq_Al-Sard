import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../models/session.dart';
import '../../repositories/settings_repository.dart';
import '../../repositories/quran_repository.dart';
import '../../repositories/session_repository.dart';
import '../../repositories/mistake_repository.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/subtle_button.dart';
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
  String lastSoraName = 'الفاتحة';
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
    if (loading) {
      return Scaffold(
        backgroundColor: AppDesign.bgDeep,
        body: Center(child: CircularProgressIndicator(color: AppDesign.gold)),
      );
    }

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text('رفيق السرد', style: TextStyle(color: AppDesign.gold, fontFamily: 'Tajawal', fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: AppDesign.space24),
        child: Column(
          children: [
            // البطاقة البطل
            HeroCard(
              margin: const EdgeInsets.symmetric(horizontal: AppDesign.space16),
              child: Column(
                children: [
                  Text('الختمة $khatmaNumber',
                      style: AppTypography.numberLarge(color: AppDesign.gold)),
                  const SizedBox(height: AppDesign.space8),
                  Text('آخر موضع',
                      style: TextStyle(color: AppDesign.textSecondary, fontSize: 13)),
                  const SizedBox(height: AppDesign.space4),
                  Text('$lastSoraName - صفحة $lastPage',
                      style: AppTypography.arabicTitle(color: AppDesign.textPrimary)),
                  const SizedBox(height: AppDesign.space24),
                  SubtleButton(
                    backgroundColor: AppDesign.gold,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => SessionScreen(initialPage: lastPage)),
                      ).then((_) => _loadData());
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.play_arrow_rounded, color: AppDesign.bgDeep),
                        const SizedBox(width: AppDesign.space8),
                        Text('بدء جلسة جديدة',
                            style: AppTypography.arabicBody(color: AppDesign.bgDeep)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDesign.space24),
            // دوائر الإحصائيات
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDesign.space16),
              child: Row(
                children: [
                  _buildStat(Icons.history, 'الجلسات', '$totalSessions'),
                  const SizedBox(width: AppDesign.space12),
                  _buildStat(Icons.error_outline, 'الأخطاء', '$totalMistakes',
                      valueColor: AppDesign.danger),
                  const SizedBox(width: AppDesign.space12),
                  _buildStat(Icons.timer, 'د/جزء', avgMinutesPerJozz.toStringAsFixed(1)),
                  const SizedBox(width: AppDesign.space12),
                  _buildStat(Icons.trending_up, 'متوسط', avgMistakesPerSession.toStringAsFixed(1),
                      valueColor: AppDesign.gold),
                ],
              ),
            ),
            const SizedBox(height: AppDesign.space32),
            // قائمة الأزرار
            _menuButton('مراجعة الأخطاء والملاحظات', Icons.auto_stories, () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ReviewScreen()));
            }),
            const SizedBox(height: AppDesign.space12),
            _menuButton('اختبار الأخطاء', Icons.quiz, () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ExamSetupScreen()));
            }),
            const SizedBox(height: AppDesign.space12),
            _menuButton('المتشابهات', Icons.compare_arrows, () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const MutashabihatScreen()));
            }),
            const SizedBox(height: AppDesign.space12),
            _menuButton('الإعدادات', Icons.settings_outlined, () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(IconData icon, String label, String value, {Color? valueColor}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppDesign.space16),
        decoration: BoxDecoration(
          color: AppDesign.surface,
          borderRadius: BorderRadius.circular(AppDesign.radius12),
          border: Border.all(color: AppDesign.glassBorder),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: valueColor ?? AppDesign.textSecondary),
            const SizedBox(height: AppDesign.space8),
            Text(value,
                style: AppTypography.numberMedium(color: valueColor ?? AppDesign.textPrimary)),
            const SizedBox(height: AppDesign.space4),
            Text(label, textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AppDesign.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _menuButton(String label, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDesign.space16),
      child: SubtleButton(
        backgroundColor: AppDesign.surface,
        onPressed: onTap,
        child: Row(
          children: [
            Icon(icon, color: AppDesign.gold, size: 24),
            const SizedBox(width: AppDesign.space12),
            Expanded(
              child: Text(label,
                  style: AppTypography.arabicBody(color: AppDesign.textPrimary), textAlign: TextAlign.right),
            ),
            Icon(Icons.arrow_forward_ios, color: AppDesign.textSecondary, size: 16),
          ],
        ),
      ),
    );
  }
}