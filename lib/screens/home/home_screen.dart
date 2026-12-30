import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_design.dart';
import '../../core/constants.dart';
import '../../core/typography.dart';
import '../../models/session.dart';
import '../../providers/mistakes_provider.dart';
import '../../providers/mutashabih_provider.dart';
import '../../providers/notes_provider.dart';
import '../../repositories/mistake_repository.dart';
import '../../repositories/quran_repository.dart';
import '../../repositories/session_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/quick_jump_sheet.dart';
import '../exam/exam_setup_screen.dart';
import '../mutashabihat/add_mutashabih_screen.dart';
import '../mutashabihat/mutashabihat_screen.dart';
import '../review/review_screen.dart';
import '../review/session_details_screen.dart';
import '../session/session_screen.dart';
import '../settings/settings_screen.dart';
import '../stats/stats_screen.dart';

class HomeDashboardData {
  final int lastPage;
  final String lastSoraName;
  final int currentJozz;
  final int khatmaNumber;
  final int totalSessions;
  final int totalMistakes;
  final double avgMistakesPerSession;
  final double avgMinutesPerJozz;
  final Session? lastSession;

  const HomeDashboardData({
    this.lastPage = 1,
    this.lastSoraName = 'الفاتحة',
    this.currentJozz = 1,
    this.khatmaNumber = 1,
    this.totalSessions = 0,
    this.totalMistakes = 0,
    this.avgMistakesPerSession = 0,
    this.avgMinutesPerJozz = 0,
    this.lastSession,
  });
}

class HomeScreen extends ConsumerStatefulWidget {
  final HomeDashboardData? initialData;
  final Future<HomeDashboardData> Function()? dataLoader;

  const HomeScreen({
    super.key,
    this.initialData,
    this.dataLoader,
  });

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
  int currentJozz = 1;
  int khatmaNumber = 1;
  bool loading = true;
  int totalSessions = 0;
  int totalMistakes = 0;
  double avgMistakesPerSession = 0;
  double avgMinutesPerJozz = 0;
  Session? lastSession;

  int _currentIndex = 0;
  int _refreshTrigger = 0;
  String? _reviewSurahFilter;
  int _reviewFilterTrigger = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _applyData(widget.initialData!);
    } else {
      _loadData();
    }
    if (widget.initialData == null && widget.dataLoader == null) {
      Future.microtask(_ensureProvidersLoaded);
    }
  }

  void _applyData(HomeDashboardData data) {
    lastPage = data.lastPage.clamp(1, AppConstants.totalPages).toInt();
    lastSoraName = data.lastSoraName;
    currentJozz = data.currentJozz.clamp(1, AppConstants.totalJozz).toInt();
    khatmaNumber = data.khatmaNumber;
    totalSessions = data.totalSessions;
    totalMistakes = data.totalMistakes;
    avgMistakesPerSession = data.avgMistakesPerSession;
    avgMinutesPerJozz = data.avgMinutesPerJozz;
    lastSession = data.lastSession;
    loading = false;
  }

  Future<void> _ensureProvidersLoaded() async {
    if (!mounted) return;
    if (ref.read(mistakesProvider).isLoading) {
      ref.read(mistakesProvider.notifier).loadMistakes();
    }
    if (ref.read(notesProvider).isLoading) {
      ref.read(notesProvider.notifier).loadNotes();
    }
  }

  Future<void> _loadData() async {
    if (widget.dataLoader != null) {
      try {
        final data = await widget.dataLoader!();
        if (mounted) {
          setState(() => _applyData(data));
        }
      } catch (_) {
        if (mounted) {
          setState(() => loading = false);
        }
      }
      return;
    }
    if (widget.initialData != null) {
      if (mounted) {
        setState(() => _applyData(widget.initialData!));
      }
      return;
    }

    int resolvedPage = 1;
    try {
      final storedPage = await _settingsRepo.getLastPage();
      resolvedPage = storedPage.clamp(1, AppConstants.totalPages).toInt();
    } catch (_) {
      resolvedPage = 1;
    }

    int lastAyahId = 1;
    try {
      lastAyahId = await _settingsRepo.getLastAyahId();
    } catch (_) {
      lastAyahId = 1;
    }

    String resolvedSoraName = 'الفاتحة';
    int resolvedJozz =
        ((resolvedPage - 1) ~/ 20 + 1).clamp(1, AppConstants.totalJozz).toInt();
    try {
      final ayah = await _quranRepo.getAyah(lastAyahId);
      if (ayah != null && ayah.page == resolvedPage) {
        resolvedSoraName = ayah.soraName;
        resolvedJozz = ayah.jozz.clamp(1, AppConstants.totalJozz).toInt();
      } else {
        final pageAyat = await _quranRepo.getPage(resolvedPage);
        if (pageAyat.isNotEmpty) {
          resolvedSoraName = pageAyat.first.soraName;
          resolvedJozz =
              pageAyat.first.jozz.clamp(1, AppConstants.totalJozz).toInt();
        } else if (ayah != null) {
          resolvedSoraName = ayah.soraName;
          resolvedJozz = ayah.jozz.clamp(1, AppConstants.totalJozz).toInt();
        }
      }
    } catch (_) {
      // Keep safe fallbacks if database is unavailable.
    }

    int resolvedKhatma = 1;
    try {
      resolvedKhatma = await _settingsRepo.getKhatmaNumber();
    } catch (_) {
      resolvedKhatma = 1;
    }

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
    final avgJozz =
        sessions.isEmpty ? 0.0 : totalMinutesPerJozz / sessions.length;
    final avgMistakes =
        sessions.isEmpty ? 0.0 : totalMistakesSum / sessions.length;
    final latestSession = sessions.isNotEmpty ? sessions.first : null;

    if (mounted) {
      setState(() {
        lastPage = resolvedPage;
        lastSoraName = resolvedSoraName;
        currentJozz = resolvedJozz;
        khatmaNumber = resolvedKhatma;
        lastSession = latestSession;
        totalSessions = sessions.length;
        totalMistakes = mistakesCount;
        avgMinutesPerJozz = avgJozz;
        avgMistakesPerSession = avgMistakes;
        loading = false;
      });
    }
  }

  Future<void> _openAndRefresh(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
    if (!mounted) return;
    await _refreshAllData();
  }

  Future<void> _refreshAllData() async {
    await _loadData();
    if (!mounted) return;
    ref.read(mistakesProvider.notifier).loadMistakes(silent: true);
    ref.read(notesProvider.notifier).loadNotes(silent: true);
    ref.read(mutashabihatProvider.notifier).loadGroups();
    setState(() => _refreshTrigger++);
  }

  Future<void> _pickPageAndStartSession() async {
    final selectedPage = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QuickJumpSheet(
        currentPage: lastPage,
        currentJozz: currentJozz,
      ),
    );
    if (selectedPage != null && mounted) {
      await _openAndRefresh(SessionScreen(initialPage: selectedPage));
    }
  }

  String get _headerTitle {
    switch (_currentIndex) {
      case 0:
        return 'رفيق السرد';
      case 1:
        return 'المراجعة';
      case 2:
        return 'المتشابهات';
      case 3:
        return 'الإحصائيات';
      default:
        return 'رفيق السرد';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _StarsPainter()),
          ),
          Positioned(
            top: -50,
            right: -35,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: -0.04, end: 0.04),
              duration: const Duration(seconds: 4),
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(value * 18, value * 8),
                  child: child,
                );
              },
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppDesign.gold.withValues(alpha: 0.12),
                      blurRadius: 72,
                      spreadRadius: 24,
                    ),
                  ],
                ),
                child: CustomPaint(painter: _CrescentPainter()),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildUnifiedHeader(),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: AppDesign.fastDuration,
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: _buildBody(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _buildContextFab(),
    );
  }

  Widget _buildUnifiedHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: AnimatedSwitcher(
              duration: AppDesign.fastDuration,
              child: Align(
                key: ValueKey(_currentIndex),
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  _headerTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.arabicTitle(
                    color: AppDesign.gold,
                    fontSize: 22,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              color: AppDesign.surface.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppDesign.gold.withValues(alpha: 0.25),
              ),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.settings_outlined,
                color: AppDesign.gold,
                size: 22,
              ),
              tooltip: 'الإعدادات',
              onPressed: () => _openAndRefresh(const SettingsScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget? _buildContextFab() {
    if (_currentIndex == 1) {
      return FloatingActionButton(
        backgroundColor: AppDesign.gold,
        foregroundColor: AppDesign.bgDeep,
        tooltip: 'اختبار الأخطاء',
        onPressed: () => _openAndRefresh(const ExamSetupScreen()),
        child: const Icon(Icons.quiz_rounded),
      );
    }
    if (_currentIndex == 2) {
      return FloatingActionButton(
        backgroundColor: AppDesign.gold,
        foregroundColor: AppDesign.bgDeep,
        tooltip: 'إضافة متشابهة',
        onPressed: () => _openAndRefresh(const AddMutashabihScreen()),
        child: const Icon(Icons.add_rounded),
      );
    }
    return null;
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return KeyedSubtree(
          key: const ValueKey(0),
          child: _buildSessionTab(),
        );
      case 1:
        return ReviewScreen(
          key: const ValueKey(1),
          embedded: true,
          refreshTrigger: _refreshTrigger,
          initialSurahFilter: _reviewSurahFilter,
          filterTrigger: _reviewFilterTrigger,
          onSurahFilterCleared: () {
            if (_reviewSurahFilter != null) {
              setState(() => _reviewSurahFilter = null);
            }
          },
          onDataChanged: _refreshAllData,
        );
      case 2:
        return const MutashabihatScreen(
          key: ValueKey(2),
          embedded: true,
        );
      case 3:
        return StatsScreen(
          key: const ValueKey(3),
          embedded: true,
          refreshTrigger: _refreshTrigger,
          onSurahTap: (soraName) {
            setState(() {
              _reviewSurahFilter = soraName;
              _reviewFilterTrigger++;
              _currentIndex = 1;
            });
          },
        );
      default:
        return KeyedSubtree(
          key: const ValueKey(0),
          child: _buildSessionTab(),
        );
    }
  }

  Widget _buildSessionTab() {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppDesign.gold),
      );
    }

    final clampedPage = lastPage.clamp(1, AppConstants.totalPages);
    final progressRatio =
        (clampedPage / AppConstants.totalPages).clamp(0.0, 1.0);
    final progressPercent = (clampedPage / AppConstants.totalPages) * 100;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 6, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildKhatmaHeroCard(clampedPage, progressRatio, progressPercent)
              .animate()
              .slideY(
                begin: 0.12,
                end: 0,
                duration: 450.ms,
                curve: Curves.easeOutCubic,
              )
              .fadeIn(duration: 350.ms),
          const SizedBox(height: 16),
          _buildQuickStatsGrid(),
          const SizedBox(height: 20),
          _buildQuickActions(),
        ],
      ),
    );
  }

  Widget _buildKhatmaHeroCard(
    int clampedPage,
    double progressRatio,
    double progressPercent,
  ) {
    return HeroCard(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppDesign.goldSoft,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppDesign.goldBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppDesign.gold,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'الختمة $khatmaNumber',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.arabicBody(
                            color: AppDesign.gold,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppDesign.surfaceLight.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppDesign.glassBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.layers_outlined,
                        color: AppDesign.textSecondary,
                        size: 15,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'الجزء $currentJozz',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption(
                            color: AppDesign.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'آخر موضع',
            style: AppTypography.caption(
              color: AppDesign.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$lastSoraName • صفحة $clampedPage',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.arabicTitle(
              color: AppDesign.textPrimary,
              fontSize: 21,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'صفحة $clampedPage من ${AppConstants.totalPages} — ${progressPercent.toStringAsFixed(1)}%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption(
                    color: AppDesign.gold,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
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
                tween: Tween(begin: 0, end: progressRatio),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: value.clamp(0.02, 1.0),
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
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: AnimatedButton(
              backgroundColor: AppDesign.gold,
              borderRadius: BorderRadius.circular(AppDesign.radius14),
              padding: const EdgeInsets.symmetric(vertical: 14),
              onPressed: () =>
                  _openAndRefresh(SessionScreen(initialPage: clampedPage)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.play_arrow_rounded,
                    color: AppDesign.bgDeep,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'أكمل السرد',
                    style: AppTypography.arabicBody(
                      color: AppDesign.bgDeep,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _pickPageAndStartSession,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppDesign.gold,
                backgroundColor: AppDesign.bgDeep.withValues(alpha: 0.3),
                side: BorderSide(
                  color: AppDesign.gold.withValues(alpha: 0.35),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppDesign.radius12),
                ),
              ),
              icon: const Icon(Icons.menu_book_rounded, size: 18),
              label: Text(
                'اختر صفحة للبدء',
                style: AppTypography.arabicBody(
                  color: AppDesign.gold,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsGrid() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.history_rounded,
                    label: 'إجمالي الجلسات',
                    value: '$totalSessions',
                    accentColor: AppDesign.softBlue,
                  )
                      .animate(delay: 80.ms)
                      .slideY(begin: 0.18, end: 0, duration: 380.ms)
                      .fadeIn(duration: 320.ms),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.error_outline_rounded,
                    label: 'إجمالي الأخطاء',
                    value: '$totalMistakes',
                    accentColor: AppDesign.danger,
                    valueColor: AppDesign.danger,
                  )
                      .animate(delay: 140.ms)
                      .slideY(begin: 0.18, end: 0, duration: 380.ms)
                      .fadeIn(duration: 320.ms),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.timer_outlined,
                    label: 'متوسط د/جزء',
                    value: avgMinutesPerJozz.toStringAsFixed(1),
                    accentColor: AppDesign.emerald,
                  )
                      .animate(delay: 200.ms)
                      .slideY(begin: 0.18, end: 0, duration: 380.ms)
                      .fadeIn(duration: 320.ms),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.trending_up_rounded,
                    label: 'متوسط الأخطاء/جلسة',
                    value: avgMistakesPerSession.toStringAsFixed(1),
                    accentColor: AppDesign.gold,
                    valueColor: AppDesign.gold,
                  )
                      .animate(delay: 260.ms)
                      .slideY(begin: 0.18, end: 0, duration: 380.ms)
                      .fadeIn(duration: 320.ms),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color accentColor,
    Color? valueColor,
  }) {
    return PremiumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(14),
      borderColor: accentColor.withValues(alpha: 0.24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.28),
                  ),
                ),
                child: Icon(icon, size: 19, color: accentColor),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    value,
                    style: AppTypography.numberLarge(
                      color: valueColor ?? AppDesign.textPrimary,
                      fontSize: 24,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption(
                color: AppDesign.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final session = lastSession;
    final hasLastSession = session != null;
    final lastSessionSubtitle = hasLastSession
        ? 'صفحة ${session.startPage} → ${session.endPage} • ${session.mistakesCount == 0 ? 'بلا أخطاء' : '${session.mistakesCount} أخطاء'}'
        : 'لا توجد جلسات مسجلة بعد';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'إجراءات سريعة',
              style: AppTypography.arabicSubtitle(
                color: AppDesign.textPrimary,
                fontSize: 15.5,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildQuickActionCard(
            icon: Icons.quiz_rounded,
            accentColor: AppDesign.gold,
            title: 'اختبار الأخطاء السريع',
            subtitle: totalMistakes > 0
                ? '$totalMistakes خطأ مسجل جاهز للمراجعة'
                : 'اختبر حفظك في مواضع الأخطاء',
            enabled: true,
            onTap: () => _openAndRefresh(const ExamSetupScreen()),
          )
              .animate(delay: 320.ms)
              .slideY(begin: 0.14, end: 0, duration: 360.ms)
              .fadeIn(duration: 300.ms),
          const SizedBox(height: 10),
          _buildQuickActionCard(
            icon: Icons.history_edu_rounded,
            accentColor:
                hasLastSession ? AppDesign.emerald : AppDesign.textMuted,
            title: 'مراجعة آخر جلسة',
            subtitle: lastSessionSubtitle,
            enabled: hasLastSession,
            onTap: () {
              if (session != null) {
                _openAndRefresh(SessionDetailsScreen(session: session));
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('ابدأ أول جلسة سرد لعرض تفاصيلها هنا'),
                  ),
                );
              }
            },
          )
              .animate(delay: 380.ms)
              .slideY(begin: 0.14, end: 0, duration: 360.ms)
              .fadeIn(duration: 300.ms),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required Color accentColor,
    required String title,
    required String subtitle,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDesign.radius16),
        child: PremiumCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          borderColor: enabled
              ? accentColor.withValues(alpha: 0.28)
              : AppDesign.glassBorder,
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: enabled ? 0.14 : 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: accentColor.withValues(alpha: enabled ? 0.3 : 0.16),
                  ),
                ),
                child: Icon(icon, color: accentColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.arabicBody(
                        color: enabled
                            ? AppDesign.textPrimary
                            : AppDesign.textSecondary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(
                        color: AppDesign.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15,
                color: enabled ? accentColor : AppDesign.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            gradient: AppDesign.cardGradient,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppDesign.gold.withValues(alpha: 0.22),
              width: 1,
            ),
            boxShadow: AppDesign.shadowMedium,
          ),
          child: Row(
            children: [
              _buildNavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'الرئيسية',
                index: 0,
              ),
              _buildNavItem(
                icon: Icons.fact_check_outlined,
                activeIcon: Icons.fact_check_rounded,
                label: 'المراجعة',
                index: 1,
              ),
              _buildNavItem(
                icon: Icons.compare_arrows_rounded,
                activeIcon: Icons.compare_arrows_rounded,
                label: 'المتشابهات',
                index: 2,
              ),
              _buildNavItem(
                icon: Icons.bar_chart_outlined,
                activeIcon: Icons.bar_chart_rounded,
                label: 'الإحصائيات',
                index: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
  }) {
    final isSelected = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (_currentIndex == index) return;
          setState(() => _currentIndex = index);
          if (index == 0) {
            _loadData();
          }
        },
        child: AnimatedContainer(
          duration: AppDesign.fastDuration,
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? AppDesign.gold.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? AppDesign.gold.withValues(alpha: 0.35)
                  : Colors.transparent,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: AppDesign.fastDuration,
                curve: Curves.easeOutCubic,
                width: isSelected ? 18 : 0,
                height: 2.5,
                margin: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  color: AppDesign.gold,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Icon(
                isSelected ? activeIcon : icon,
                color: isSelected ? AppDesign.gold : AppDesign.textSecondary,
                size: 22,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption(
                  color: isSelected ? AppDesign.gold : AppDesign.textSecondary,
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.55);
    final random = Random(123);
    for (int i = 0; i < 40; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.4 + 0.4;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CrescentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) * 0.7;

    final outerPath = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final innerPath = Path()
      ..addOval(
        Rect.fromCircle(
          center: center + Offset(radius * 0.24, -radius * 0.14),
          radius: radius * 0.84,
        ),
      );
    final crescentPath = Path.combine(
      PathOperation.difference,
      outerPath,
      innerPath,
    );

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          AppDesign.gold.withValues(alpha: 0.34),
          AppDesign.goldDark.withValues(alpha: 0.12),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawPath(crescentPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
