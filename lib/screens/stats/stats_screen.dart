import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../repositories/session_repository.dart';
import '../../repositories/mistake_repository.dart';
import '../../widgets/hero_card.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  final _sessionRepo = SessionRepository();
  final _mistakeRepo = MistakeRepository();

  int totalSessions = 0;
  int totalMistakes = 0;
  double avgMinutesPerJozz = 0;
  List<Map<String, dynamic>> surahMistakes = []; // [{sura_name, total}]
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final sessions = await _sessionRepo.getAllSessions();
    final mistakesCount = await _mistakeRepo.getTotalMistakesCount();
    final mistakesWithAyah = await _mistakeRepo.getMistakesWithAyah();

    double totalMinutes = 0;
    for (final s in sessions) {
      totalMinutes += s.minutesPerJozz;
    }
    final avg = sessions.isEmpty ? 0.0 : totalMinutes / sessions.length;

    // تجميع الأخطاء حسب السورة
    final Map<String, int> surahCount = {};
    for (final m in mistakesWithAyah) {
      final name = m['sora_name'] as String;
      final total = (m['total'] as num).toInt();
      surahCount[name] = (surahCount[name] ?? 0) + total;
    }
    // تحويل لخريطة وترتيب تنازلي
    final sorted = surahCount.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final surahList = sorted.map((e) => {'sura_name': e.key, 'total': e.value}).toList();

    if (mounted) {
      setState(() {
        totalSessions = sessions.length;
        totalMistakes = mistakesCount;
        avgMinutesPerJozz = avg;
        surahMistakes = surahList;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text('الإحصائيات', style: AppTypography.arabicTitle(color: AppDesign.gold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: loading
          ? Center(child: CircularProgressIndicator(color: AppDesign.gold))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ملخص سريع
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(Icons.history, 'الجلسات', '$totalSessions'),
                      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSummaryCard(Icons.error_outline, 'الأخطاء', '$totalMistakes',
                            color: AppDesign.danger),
                      ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.1, end: 0),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryCard(Icons.timer, 'متوسط الوقت/جزء',
                      '${avgMinutesPerJozz.toStringAsFixed(1)} دقيقة', color: AppDesign.gold)
                      .animate().fadeIn(duration: 400.ms, delay: 200.ms).slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 24),
                  // قسم الأخطاء حسب السور
                  if (surahMistakes.isNotEmpty)
                    HeroCard(
                      margin: EdgeInsets.zero,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('السور الأكثر أخطاءً',
                              style: AppTypography.arabicBody(color: AppDesign.gold)),
                          const SizedBox(height: 12),
                          ...surahMistakes.take(10).map((s) {
                            final name = s['sura_name'] as String;
                            final total = s['total'] as int;
                            final max = surahMistakes.first['total'] as int;
                            final ratio = max > 0 ? total / max : 0.0;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('$total', style: AppTypography.numberMedium(color: AppDesign.danger)),
                                      Text(name, style: AppTypography.arabicBody(color: AppDesign.textPrimary)),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: ratio,
                                      backgroundColor: AppDesign.surfaceLight,
                                      color: AppDesign.danger.withOpacity(0.7),
                                      minHeight: 6,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    )
                  else
                    Text('لا توجد أخطاء مسجلة بعد',
                        style: AppTypography.caption(color: AppDesign.textSecondary))
                        .animate().fadeIn(),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard(IconData icon, String title, String value, {Color? color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppDesign.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppDesign.glassBorder),
        boxShadow: AppDesign.shadowSoft,
      ),
      child: Column(
        children: [
          Icon(icon, color: color ?? AppDesign.textSecondary, size: 28),
          const SizedBox(height: 8),
          Text(value, style: AppTypography.numberMedium(color: color ?? AppDesign.textPrimary)),
          const SizedBox(height: 4),
          Text(title, style: AppTypography.caption(color: AppDesign.textSecondary)),
        ],
      ),
    );
  }
}