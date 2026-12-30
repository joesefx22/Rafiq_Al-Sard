import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_design.dart';
import '../../core/constants.dart';
import '../../core/typography.dart';
import '../../models/session.dart';
import '../../repositories/mistake_repository.dart';
import '../../repositories/session_repository.dart';
import '../../utils/duration_formatter.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/premium_card.dart';
import '../review/review_screen.dart';
import '../review/session_details_screen.dart';

class SurahMistakeStat {
  final String soraName;
  final int totalErrors;
  final int ayatCount;

  const SurahMistakeStat({
    required this.soraName,
    required this.totalErrors,
    required this.ayatCount,
  });
}

class StatsData {
  final int totalSessions;
  final int totalMistakes;
  final int totalPagesRead;
  final int totalStudySeconds;
  final double avgMinutesPerJozz;
  final double errorRatePerPage;
  final List<SurahMistakeStat> surahMistakes;
  final List<Session> recentSessions;

  const StatsData({
    this.totalSessions = 0,
    this.totalMistakes = 0,
    this.totalPagesRead = 0,
    this.totalStudySeconds = 0,
    this.avgMinutesPerJozz = 0,
    this.errorRatePerPage = 0,
    this.surahMistakes = const [],
    this.recentSessions = const [],
  });
}

enum _PerformanceChartMetric { mistakes, pace }

class StatsScreen extends ConsumerStatefulWidget {
  final bool embedded;
  final int refreshTrigger;
  final StatsData? initialData;
  final Future<StatsData> Function()? dataLoader;
  final ValueChanged<String>? onSurahTap;

  const StatsScreen({
    super.key,
    this.embedded = false,
    this.refreshTrigger = 0,
    this.initialData,
    this.dataLoader,
    this.onSurahTap,
  });

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  final _sessionRepo = SessionRepository();
  final _mistakeRepo = MistakeRepository();

  StatsData _data = const StatsData();
  bool _loading = true;
  _PerformanceChartMetric _chartMetric = _PerformanceChartMetric.mistakes;

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _data = widget.initialData!;
      _loading = false;
    } else {
      _loadStats();
    }
  }

  @override
  void didUpdateWidget(covariant StatsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTrigger != oldWidget.refreshTrigger) {
      _loadStats();
    } else if (widget.initialData != null &&
        widget.initialData != oldWidget.initialData) {
      setState(() {
        _data = widget.initialData!;
        _loading = false;
      });
    }
  }

  Future<void> _loadStats() async {
    if (widget.dataLoader != null) {
      try {
        final data = await widget.dataLoader!();
        if (mounted) {
          setState(() {
            _data = data;
            _loading = false;
          });
        }
      } catch (_) {
        if (mounted) {
          setState(() => _loading = false);
        }
      }
      return;
    }

    if (widget.initialData != null) {
      if (mounted) {
        setState(() {
          _data = widget.initialData!;
          _loading = false;
        });
      }
      return;
    }

    try {
      final sessions = await _sessionRepo.getAllSessions();
      final mistakesCount = await _mistakeRepo.getTotalMistakesCount();
      final mistakesWithAyah = await _mistakeRepo.getMistakesWithAyah();

      final totalPagesRead =
          sessions.fold<int>(0, (sum, s) => sum + s.pagesCount);
      final totalStudySeconds =
          sessions.fold<int>(0, (sum, s) => sum + s.durationSeconds);
      final totalMinutesPerJozz =
          sessions.fold<double>(0, (sum, s) => sum + s.minutesPerJozz);
      final avgPace =
          sessions.isEmpty ? 0.0 : totalMinutesPerJozz / sessions.length;
      final errorRate =
          totalPagesRead > 0 ? mistakesCount / totalPagesRead : 0.0;
      final recentSessions = sessions.take(7).toList().reversed.toList();

      final Map<String, ({int total, int ayat})> surahAgg = {};
      for (final m in mistakesWithAyah) {
        if (m.totalErrors <= 0) continue;
        final current = surahAgg[m.soraName] ?? (total: 0, ayat: 0);
        surahAgg[m.soraName] = (
          total: current.total + m.totalErrors,
          ayat: current.ayat + 1,
        );
      }

      final surahList = surahAgg.entries
          .map(
            (e) => SurahMistakeStat(
              soraName: e.key,
              totalErrors: e.value.total,
              ayatCount: e.value.ayat,
            ),
          )
          .toList()
        ..sort((a, b) => b.totalErrors.compareTo(a.totalErrors));

      if (mounted) {
        setState(() {
          _data = StatsData(
            totalSessions: sessions.length,
            totalMistakes: mistakesCount,
            totalPagesRead: totalPagesRead,
            totalStudySeconds: totalStudySeconds,
            avgMinutesPerJozz: avgPace,
            errorRatePerPage: errorRate,
            surahMistakes: surahList,
            recentSessions: recentSessions,
          );
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _handleSurahTap(String soraName) {
    if (widget.onSurahTap != null) {
      widget.onSurahTap!(soraName);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReviewScreen(initialSurahFilter: soraName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = _buildContent();
    if (widget.embedded) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text(
          'الإحصائيات',
          style: AppTypography.arabicTitle(color: AppDesign.gold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: content,
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppDesign.gold),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKhatmaOverviewCard()
              .animate()
              .fadeIn(duration: 380.ms)
              .slideY(begin: 0.08, end: 0),
          const SizedBox(height: 16),
          _buildPerformanceChartCard()
              .animate(delay: 100.ms)
              .fadeIn(duration: 380.ms)
              .slideY(begin: 0.08, end: 0),
          const SizedBox(height: 16),
          _buildSurahMistakesCard()
              .animate(delay: 180.ms)
              .fadeIn(duration: 380.ms)
              .slideY(begin: 0.08, end: 0),
        ],
      ),
    );
  }

  Widget _buildKhatmaOverviewCard() {
    final rawRatio = _data.totalPagesRead / AppConstants.totalPages;
    final clampedRatio = rawRatio.clamp(0.0, 1.0);
    final completedKhatmas = _data.totalPagesRead ~/ AppConstants.totalPages;
    final progressLabel = completedKhatmas >= 1
        ? '$completedKhatmas ختمة مكتملة'
        : '${(clampedRatio * 100).toStringAsFixed(1)}%';

    return HeroCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_graph_rounded,
                color: AppDesign.gold,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ملخص التقدم في الختمة',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.arabicSubtitle(
                    color: AppDesign.gold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppDesign.goldSoft,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppDesign.gold.withValues(alpha: 0.4),
                  ),
                ),
                child: Text(
                  progressLabel,
                  style: AppTypography.caption(
                    color: AppDesign.gold,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: AppDesign.bgDeep.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppDesign.gold.withValues(alpha: 0.16),
                width: 0.6,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: clampedRatio),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: value <= 0 ? 0.01 : value.clamp(0.02, 1.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppDesign.goldDark, AppDesign.gold],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildMiniMetric(
                    icon: Icons.menu_book_rounded,
                    label: 'الصفحات المقروءة',
                    value: '${_data.totalPagesRead}',
                    color: AppDesign.gold,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMiniMetric(
                    icon: Icons.schedule_rounded,
                    label: 'إجمالي وقت التلاوة',
                    value: DurationFormatter.format(
                      Duration(seconds: _data.totalStudySeconds),
                    ),
                    color: AppDesign.emerald,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildMiniMetric(
                    icon: Icons.history_rounded,
                    label: 'إجمالي الجلسات',
                    value: '${_data.totalSessions}',
                    color: AppDesign.softBlue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMiniMetric(
                    icon: Icons.speed_rounded,
                    label: 'متوسط د/جزء',
                    value: '${_data.avgMinutesPerJozz.toStringAsFixed(1)} د',
                    color: AppDesign.gold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildMiniMetric(
                    icon: Icons.analytics_outlined,
                    label: 'معدل الأخطاء/صفحة',
                    value: _data.errorRatePerPage.toStringAsFixed(2),
                    color: AppDesign.warning,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildMiniMetric(
                    icon: Icons.error_outline_rounded,
                    label: 'إجمالي الأخطاء',
                    value: '${_data.totalMistakes}',
                    color: AppDesign.danger,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniMetric({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppDesign.bgDeep.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppDesign.radius12),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption(
                    color: AppDesign.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              style: AppTypography.numberMedium(
                color: color,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceChartCard() {
    final sessions = _data.recentSessions;
    final isMistakes = _chartMetric == _PerformanceChartMetric.mistakes;

    return PremiumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.bar_chart_rounded,
                    color: AppDesign.gold,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'تطور الأداء في آخر الجلسات',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.arabicSubtitle(
                        color: AppDesign.textPrimary,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppDesign.bgDeep.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppDesign.glassBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _metricToggleButton(
                      label: 'الأخطاء',
                      selected: isMistakes,
                      onTap: () => setState(
                        () => _chartMetric = _PerformanceChartMetric.mistakes,
                      ),
                    ),
                    _metricToggleButton(
                      label: 'السرعة',
                      selected: !isMistakes,
                      onTap: () => setState(
                        () => _chartMetric = _PerformanceChartMetric.pace,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (sessions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'أكمل جلسة واحدة على الأقل لعرض تطور الأداء',
                  textAlign: TextAlign.center,
                  style: AppTypography.caption(
                    color: AppDesign.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
            )
          else
            _PerformanceMiniBarChart(
              sessions: sessions,
              metric: _chartMetric,
              onBarTap: (session) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SessionDetailsScreen(session: session),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _metricToggleButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDesign.fastDuration,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? AppDesign.gold.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: AppTypography.caption(
            color: selected ? AppDesign.gold : AppDesign.textSecondary,
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSurahMistakesCard() {
    final surahs = _data.surahMistakes.take(10).toList();
    if (surahs.isEmpty) {
      return PremiumCard(
        margin: EdgeInsets.zero,
        padding: const EdgeInsets.all(20),
        borderColor: AppDesign.emerald.withValues(alpha: 0.3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.verified_outlined,
              color: AppDesign.emerald,
              size: 22,
            ),
            const SizedBox(width: 10),
            Text(
              'لا توجد أخطاء مسجلة بعد',
              style: AppTypography.arabicBody(
                color: AppDesign.textSecondary,
                fontSize: 14.5,
              ),
            ),
          ],
        ),
      );
    }

    final maxErrors = surahs.first.totalErrors;

    return HeroCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.format_list_numbered_rtl_rounded,
                color: AppDesign.gold,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'السور الأكثر أخطاءً',
                  style: AppTypography.arabicSubtitle(
                    color: AppDesign.gold,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                'اضغط للتصفية',
                style: AppTypography.caption(
                  color: AppDesign.textSecondary,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...List.generate(surahs.length, (index) {
            final stat = surahs[index];
            final rank = index + 1;
            final ratio = maxErrors > 0 ? stat.totalErrors / maxErrors : 0.0;
            final rankColor = _rankColor(rank);

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == surahs.length - 1 ? 0 : 12,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _handleSurahTap(stat.soraName),
                  borderRadius: BorderRadius.circular(AppDesign.radius12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppDesign.bgDeep.withValues(alpha: 0.42),
                      borderRadius: BorderRadius.circular(AppDesign.radius12),
                      border: Border.all(
                        color: rank <= 3
                            ? rankColor.withValues(alpha: 0.3)
                            : AppDesign.glassBorder,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: rankColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: rankColor.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                '#$rank',
                                style: AppTypography.caption(
                                  color: rankColor,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    stat.soraName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.arabicBody(
                                      color: AppDesign.textPrimary,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${stat.ayatCount} مواضع',
                                    style: AppTypography.caption(
                                      color: AppDesign.textSecondary,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppDesign.dangerBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color:
                                      AppDesign.danger.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                '${stat.totalErrors}',
                                style: AppTypography.numberMedium(
                                  color: AppDesign.danger,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.chevron_left_rounded,
                              size: 18,
                              color: AppDesign.textSecondary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            height: 6,
                            color: AppDesign.surfaceLight,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: ratio),
                              duration: Duration(
                                milliseconds: 450 + math.min(index * 45, 350),
                              ),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, _) {
                                return FractionallySizedBox(
                                  alignment: AlignmentDirectional.centerStart,
                                  widthFactor: value.clamp(0.02, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          rankColor.withValues(alpha: 0.65),
                                          AppDesign.danger,
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Color _rankColor(int rank) {
    switch (rank) {
      case 1:
        return AppDesign.gold;
      case 2:
        return AppDesign.softBlue;
      case 3:
        return AppDesign.warning;
      default:
        return AppDesign.textSecondary;
    }
  }
}

class _PerformanceMiniBarChart extends StatelessWidget {
  final List<Session> sessions;
  final _PerformanceChartMetric metric;
  final ValueChanged<Session> onBarTap;

  const _PerformanceMiniBarChart({
    required this.sessions,
    required this.metric,
    required this.onBarTap,
  });

  @override
  Widget build(BuildContext context) {
    final isMistakes = metric == _PerformanceChartMetric.mistakes;
    final values = sessions
        .map((s) => isMistakes ? s.mistakesCount.toDouble() : s.minutesPerJozz)
        .toList();
    final maxValue = values.fold<double>(0, math.max);

    const chartHeight = 112.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: chartHeight + 46,
          child: Stack(
            children: [
              // Subtle dashed/solid horizontal guide lines via CustomPaint
              Positioned(
                top: 22,
                left: 0,
                right: 0,
                height: chartHeight,
                child: const CustomPaint(
                  painter: _ChartGridPainter(),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(sessions.length, (index) {
                  final session = sessions[index];
                  final val = values[index];
                  final ratio = maxValue > 0 ? (val / maxValue) : 0.0;
                  final displayValue = isMistakes
                      ? val.toInt().toString()
                      : val.toStringAsFixed(0);
                  final isZero = val <= 0;
                  final barColors = isMistakes
                      ? (isZero
                          ? const [AppDesign.emerald, AppDesign.emerald]
                          : const [AppDesign.goldDark, AppDesign.danger])
                      : const [AppDesign.softBlue, AppDesign.gold];

                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => onBarTap(session),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            SizedBox(
                              height: 18,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  displayValue,
                                  style: AppTypography.caption(
                                    color: isZero && isMistakes
                                        ? AppDesign.emerald
                                        : AppDesign.textPrimary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              height: chartHeight,
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: TweenAnimationBuilder<double>(
                                  key: ValueKey('${metric.name}_$index'),
                                  tween: Tween(begin: 0, end: ratio),
                                  duration: Duration(
                                    milliseconds: 420 + index * 45,
                                  ),
                                  curve: Curves.easeOutCubic,
                                  builder: (context, animRatio, _) {
                                    final barHeight = isZero
                                        ? 6.0
                                        : math.max(
                                            10.0,
                                            chartHeight * animRatio,
                                          );
                                    return Container(
                                      width: 22,
                                      height: barHeight,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: barColors,
                                        ),
                                        borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(6),
                                          bottom: Radius.circular(2),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            SizedBox(
                              height: 16,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  DurationFormatter.formatShortDate(
                                    session.startedAt,
                                  ),
                                  style: AppTypography.caption(
                                    color: AppDesign.textSecondary,
                                    fontSize: 10.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isMistakes
              ? 'عدد الأخطاء في آخر ${sessions.length} جلسات (اضغط على العمود للتفاصيل)'
              : 'متوسط الدقائق لكل جزء في آخر ${sessions.length} جلسات',
          textAlign: TextAlign.center,
          style: AppTypography.caption(
            color: AppDesign.textSecondary,
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}

class _ChartGridPainter extends CustomPainter {
  const _ChartGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppDesign.glassBorder.withValues(alpha: 0.14)
      ..strokeWidth = 1;

    const divisions = 4;
    for (int i = 0; i <= divisions; i++) {
      final y = size.height * (i / divisions);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
