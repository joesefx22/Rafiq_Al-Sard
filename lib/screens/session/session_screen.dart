import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../models/ayah.dart';
import '../../models/session.dart';
import '../../providers/mistakes_provider.dart';
import '../../providers/notes_provider.dart';
import '../../providers/session_provider.dart';
import '../../repositories/quran_repository.dart';
import '../../repositories/settings_repository.dart';
import '../../utils/quran_helpers.dart';
import '../../widgets/ayah_bottom_sheet.dart';
import '../../widgets/ayah_card.dart';
import '../../widgets/full_page_mushaf.dart';
import '../../widgets/mushaf_page.dart';
import '../../widgets/quick_jump_sheet.dart';
import '../../widgets/reader_settings_sheet.dart';
import '../../widgets/surah_header_banner.dart';
import '../../widgets/timer_widget.dart';
import 'end_session_dialog.dart';
import 'session_summary_screen.dart';

class SessionScreen extends ConsumerStatefulWidget {
  final int initialPage;
  final QuranRepository? quranRepository;
  final SettingsRepository? settingsRepository;

  const SessionScreen({
    super.key,
    required this.initialPage,
    this.quranRepository,
    this.settingsRepository,
  });

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  late final QuranRepository _quranRepo;
  late final SettingsRepository _settingsRepo;
  late final SessionNotifier _sessionNotifier;
  late final PageController _pageController;

  int currentPage = 1;
  String _viewMode = SettingsRepository.viewModeMushaf;
  MushafThemeMode _themeMode = MushafThemeMode.parchment;
  double _fontSize = 24.0;
  final Map<int, String> _pageSurahNames = {};
  int? _currentJozz;

  @override
  void initState() {
    super.initState();
    _quranRepo = widget.quranRepository ?? QuranRepository();
    _settingsRepo = widget.settingsRepository ?? SettingsRepository();
    currentPage = widget.initialPage.clamp(1, 604).toInt();
    _pageController = PageController(initialPage: currentPage - 1);
    _sessionNotifier = ref.read(sessionProvider.notifier);

    // Seed top pill metadata synchronously when page is already cached.
    final cached = _quranRepo.getCachedPage(currentPage);
    if (cached != null && cached.isNotEmpty) {
      _pageSurahNames[currentPage] = cached.first.soraName;
      _currentJozz = cached.first.jozz;
    }

    Future.microtask(() {
      if (!mounted) return;
      _sessionNotifier.start(page: currentPage);
      ref.read(mistakesProvider.notifier).loadMistakes(
            silent: ref.read(mistakesProvider).mistakes.isNotEmpty,
          );
      ref.read(notesProvider.notifier).loadNotes(
            silent: ref.read(notesProvider).notes.isNotEmpty,
          );
      _loadReaderSettings();
      _prefetchPages(currentPage);
    });
  }

  Future<void> _loadReaderSettings() async {
    try {
      final results = await Future.wait([
        _settingsRepo.getMushafThemeMode(),
        _settingsRepo.getMushafFontSize(),
        _settingsRepo.getSessionViewMode(),
      ]);
      if (!mounted) return;
      setState(() {
        _themeMode = results[0] as MushafThemeMode;
        _fontSize =
            (results[1] as double).clamp(18.0, 34.0).toDouble();
        final loadedMode = results[2] as String;
        _viewMode = SettingsRepository.normalizeSessionViewMode(loadedMode);
      });
    } catch (_) {
      // Keep sensible defaults if settings table cannot be read yet.
    }
  }

  Future<void> _prefetchPages(int page) async {
    try {
      final ayat = await _quranRepo.getPage(page);
      if (mounted && ayat.isNotEmpty) {
        setState(() {
          _pageSurahNames[page] = ayat.first.soraName;
          if (currentPage == page) {
            _currentJozz = ayat.first.jozz;
          }
        });
      }
    } catch (_) {}

    if (page + 1 <= 604) {
      _quranRepo.getPage(page + 1).then((nextAyat) {
        if (mounted && nextAyat.isNotEmpty) {
          _pageSurahNames[page + 1] = nextAyat.first.soraName;
        }
      }).catchError((_) {});
    }
    if (page - 1 >= 1) {
      _quranRepo.getPage(page - 1).then((prevAyat) {
        if (mounted && prevAyat.isNotEmpty) {
          _pageSurahNames[page - 1] = prevAyat.first.soraName;
        }
      }).catchError((_) {});
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    Future.microtask(() {
      if (_sessionNotifier.mounted) {
        _sessionNotifier.resetIfRunning();
      }
    });
    super.dispose();
  }

  void _onPageChanged(int pageIndex) {
    final newPage = pageIndex + 1;
    final cached = _quranRepo.getCachedPage(newPage);
    setState(() {
      currentPage = newPage;
      if (cached != null && cached.isNotEmpty) {
        _pageSurahNames[newPage] = cached.first.soraName;
        _currentJozz = cached.first.jozz;
      }
    });
    _sessionNotifier.changePage(newPage);
    _prefetchPages(newPage);
  }

  void _goToPage(int targetPage, {bool animate = true}) {
    final safePage = targetPage.clamp(1, 604).toInt();
    if (!_pageController.hasClients) return;
    if (animate) {
      _pageController.animateToPage(
        safePage - 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      _pageController.jumpToPage(safePage - 1);
    }
  }

  Future<void> _openQuickJump() async {
    final targetPage = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QuickJumpSheet(
        currentPage: currentPage,
        currentJozz: _currentJozz,
      ),
    );
    if (targetPage != null && mounted && targetPage != currentPage) {
      _goToPage(targetPage, animate: false);
    }
  }

  void _openReaderSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReaderSettingsSheet(
        viewMode: _viewMode,
        themeMode: _themeMode,
        fontSize: _fontSize,
        onViewModeChanged: (mode) {
          setState(() => _viewMode = mode);
          _settingsRepo.setSessionViewMode(mode);
        },
        onThemeChanged: (mode) {
          setState(() => _themeMode = mode);
          _settingsRepo.setMushafThemeMode(mode);
        },
        onFontSizeChanged: (size) {
          setState(() => _fontSize = size);
        },
        onFontSizeChangeEnd: (size) {
          _settingsRepo.setMushafFontSize(size);
        },
      ),
    );
  }

  void _onAyahTap(Ayah ayah) {
    final mistakesNotifier = ref.read(mistakesProvider.notifier);
    final notesNotifier = ref.read(notesProvider.notifier);
    final mistake = mistakesNotifier.getMistakeByAyahId(ayah.id);
    final note = notesNotifier.getNoteByAyahId(ayah.id);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => AyahBottomSheet(
        soraName: ayah.soraName,
        ayaNo: ayah.ayaNo,
        ayaText: ayah.ayaText,
        recitationMistakes: mistake?.recitationCount ?? 0,
        examMistakes: mistake?.examCount ?? 0,
        noteContent: note?.content,
        onRecordMistake: () {
          Navigator.pop(sheetCtx);
          _recordMistakeWithUndo(ayah);
        },
        onEditNote: () {
          Navigator.pop(sheetCtx);
          _showNoteDialog(ayah, note?.content ?? '');
        },
        onDeleteNote: note != null
            ? () {
                Navigator.pop(sheetCtx);
                notesNotifier.deleteNote(ayah.id);
              }
            : null,
      ),
    );
  }

  void _recordMistakeWithUndo(Ayah ayah) {
    final sessionNotifier = ref.read(sessionProvider.notifier);
    final mistakesNotifier = ref.read(mistakesProvider.notifier);
    final addedToSession = sessionNotifier.addMistake(ayah.id);
    mistakesNotifier.addRecitationMistake(ayah.id);

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 4),
        content: Text(
          'تم تسجيل خطأ في ${ayah.soraName} • آية ${AppTypography.toArabicDigits(ayah.ayaNo)}',
          style: AppTypography.arabicBody(
            color: AppDesign.textPrimary,
            fontSize: 14,
          ),
        ),
        action: SnackBarAction(
          label: 'تراجع',
          textColor: AppDesign.gold,
          onPressed: () {
            if (addedToSession) {
              sessionNotifier.removeMistake(ayah.id);
            }
            mistakesNotifier.decrementRecitationMistake(ayah.id);
          },
        ),
      ),
    );
  }

  void _showNoteDialog(Ayah ayah, String existingContent) {
    showDialog<void>(
      context: context,
      builder: (ctx) => _NoteEditorDialog(
        soraName: ayah.soraName,
        ayaNo: ayah.ayaNo,
        initialContent: existingContent,
        onSave: (content) {
          ref.read(notesProvider.notifier).saveNote(
                ayahId: ayah.id,
                content: content,
              );
        },
      ),
    );
  }

  Future<void> _endSession() async {
    final stateBefore = ref.read(sessionProvider);
    final wasRunningUnpaused = stateBefore.isRunning && !stateBefore.isPaused;
    if (wasRunningUnpaused) {
      _sessionNotifier.togglePause();
    }

    final snapshot = ref.read(sessionProvider);
    final savedSession = await showDialog<Session?>(
      context: context,
      barrierDismissible: false,
      builder: (_) => EndSessionDialog(
        startPage: snapshot.startPage,
        currentPage: currentPage,
        mistakes: snapshot.mistakes.toList(),
        duration: Duration(seconds: snapshot.elapsedSeconds),
        startedAt: snapshot.startedAt,
      ),
    );

    if (!mounted) return;

    if (savedSession == null) {
      // Cancelled: stay in SessionScreen and resume if it was running.
      final current = ref.read(sessionProvider);
      if (wasRunningUnpaused && current.isRunning && current.isPaused) {
        _sessionNotifier.togglePause();
      }
      return;
    }

    _sessionNotifier.reset();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SessionSummaryScreen(session: savedSession),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(sessionProvider);
    final surahName = _pageSurahNames[currentPage];
    final pillLabel = surahName != null && surahName.isNotEmpty
        ? 'ص ${AppTypography.toArabicDigits(currentPage)} • $surahName'
        : 'ص ${AppTypography.toArabicDigits(currentPage)}';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppDesign.bgDeep,
        appBar: AppBar(
          backgroundColor: AppDesign.surface.withValues(alpha: 0.94),
          automaticallyImplyLeading: false,
          titleSpacing: 8,
          title: Row(
            children: [
              // Timer widget (tap to pause/resume)
              const TimerWidget(),
              const SizedBox(width: 8),

              // Tappable Page/Surah Pill -> Quick Jump Sheet
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _openQuickJump,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppDesign.surfaceLight.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppDesign.gold.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              pillLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.arabicBody(
                                color: AppDesign.textPrimary,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ).copyWith(height: 1.15),
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 16,
                            color: AppDesign.gold,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Mistake counter badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: sessionState.mistakesCount > 0
                      ? AppDesign.dangerBg
                      : AppDesign.emeraldBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: (sessionState.mistakesCount > 0
                            ? AppDesign.danger
                            : AppDesign.emerald)
                        .withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      sessionState.mistakesCount > 0
                          ? Icons.error_outline_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 14,
                      color: sessionState.mistakesCount > 0
                          ? AppDesign.danger
                          : AppDesign.emerald,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      AppTypography.toArabicDigits(sessionState.mistakesCount),
                      style: AppTypography.numberMedium(
                        color: sessionState.mistakesCount > 0
                            ? AppDesign.danger
                            : AppDesign.emerald,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ).copyWith(height: 1.1),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),

              // Reader settings button
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'إعدادات القراءة',
                icon: const Icon(
                  Icons.tune_rounded,
                  color: AppDesign.gold,
                  size: 22,
                ),
                onPressed: _openReaderSettings,
              ),
            ],
          ),
        ),
        // Inside RTL Directionality, default reverse: false places page N+1
        // to the LEFT of page N, matching a real Arabic Mushaf:
        // swiping left-to-right (dx > 0) advances to currentPage + 1,
        // and swiping right-to-left (dx < 0) goes back to currentPage - 1.
        body: PageView.builder(
          controller: _pageController,
          itemCount: 604,
          onPageChanged: _onPageChanged,
          itemBuilder: (context, index) {
            final pageNum = index + 1;
            return AnimatedBuilder(
              animation: _pageController,
              builder: (context, child) {
                double delta = 0.0;
                if (_pageController.hasClients &&
                    _pageController.position.haveDimensions) {
                  final page = _pageController.page ??
                      _pageController.initialPage.toDouble();
                  delta = (page - index).clamp(-1.0, 1.0);
                }
                final absDelta = delta.abs();
                final opacity = (1.0 - absDelta * 0.25).clamp(0.75, 1.0);
                final scale = (1.0 - absDelta * 0.025).clamp(0.975, 1.0);
                final slideX = -delta * 14.0;

                return Opacity(
                  opacity: opacity,
                  child: Transform.translate(
                    offset: Offset(slideX, 0),
                    child: Transform.scale(
                      scale: scale,
                      child: child,
                    ),
                  ),
                );
              },
              child: _SessionPageContent(
                pageNumber: pageNum,
                viewMode: _viewMode,
                themeMode: _themeMode,
                fontSize: _fontSize,
                quranRepository: _quranRepo,
                onAyahTap: _onAyahTap,
              ),
            );
          },
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppDesign.surface.withValues(alpha: 0.94),
              border: const Border(
                top: BorderSide(color: AppDesign.glassBorder),
              ),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Physical LEFT button: next page in Arabic Mushaf (page + 1)
                  _buildPageButton(
                    icon: Icons.chevron_left,
                    tooltip: 'الصفحة التالية',
                    enabled: currentPage < 604,
                    onTap: () => _goToPage(currentPage + 1),
                  ),
                  Directionality(
                    textDirection: TextDirection.rtl,
                    child: ElevatedButton.icon(
                      onPressed: _endSession,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppDesign.dangerBg,
                        foregroundColor: AppDesign.danger,
                        elevation: 0,
                        side: BorderSide(
                          color: AppDesign.danger.withValues(alpha: 0.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.flag_rounded, size: 19),
                      label: Text(
                        'إنهاء الجلسة',
                        style: AppTypography.arabicBody(
                          color: AppDesign.danger,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  // Physical RIGHT button: previous page in Arabic Mushaf (page - 1)
                  _buildPageButton(
                    icon: Icons.chevron_right,
                    tooltip: 'الصفحة السابقة',
                    enabled: currentPage > 1,
                    onTap: () => _goToPage(currentPage - 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageButton({
    required IconData icon,
    required String tooltip,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppDesign.surfaceLight.withValues(alpha: enabled ? 0.9 : 0.35),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppDesign.gold.withValues(alpha: enabled ? 0.32 : 0.1),
              ),
            ),
            child: Icon(
              icon,
              color: enabled
                  ? AppDesign.gold
                  : AppDesign.textMuted.withValues(alpha: 0.5),
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionPageContent extends ConsumerStatefulWidget {
  final int pageNumber;
  final String viewMode;
  final MushafThemeMode themeMode;
  final double fontSize;
  final QuranRepository quranRepository;
  final ValueChanged<Ayah> onAyahTap;

  const _SessionPageContent({
    required this.pageNumber,
    required this.viewMode,
    required this.themeMode,
    required this.fontSize,
    required this.quranRepository,
    required this.onAyahTap,
  });

  @override
  ConsumerState<_SessionPageContent> createState() =>
      _SessionPageContentState();
}

class _SessionPageContentState extends ConsumerState<_SessionPageContent> {
  Future<List<Ayah>>? _pageFuture;

  @override
  void initState() {
    super.initState();
    _ensureFutureIfNeeded();
  }

  @override
  void didUpdateWidget(covariant _SessionPageContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageNumber != widget.pageNumber ||
        oldWidget.quranRepository != widget.quranRepository) {
      _pageFuture = null;
      _ensureFutureIfNeeded();
    }
  }

  void _ensureFutureIfNeeded() {
    if (widget.quranRepository.getCachedPage(widget.pageNumber) == null) {
      _pageFuture = widget.quranRepository.getPage(widget.pageNumber);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mistakesState = ref.watch(mistakesProvider);
    final notesState = ref.watch(notesProvider);

    final mistakeCounts = <int, int>{
      for (final m in mistakesState.mistakes) m.ayahId: m.totalErrors,
    };
    final noteContentMap = <int, String>{
      for (final n in notesState.notes) n.ayahId: n.content,
    };
    final hasNoteMap = <int, bool>{
      for (final n in notesState.notes) n.ayahId: true,
    };

    final cachedAyat = widget.quranRepository.getCachedPage(widget.pageNumber);
    if (cachedAyat != null) {
      return _buildPageContent(
        cachedAyat,
        mistakeCounts,
        hasNoteMap,
        noteContentMap,
      );
    }

    return FutureBuilder<List<Ayah>>(
      future: _pageFuture ??= widget.quranRepository.getPage(widget.pageNumber),
      builder: (context, snapshot) {
        if (!snapshot.hasData &&
            snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppDesign.gold),
          );
        }

        final ayat = snapshot.data;
        if (ayat == null || ayat.isEmpty) {
          return Center(
            child: Text(
              'تعذر تحميل الصفحة',
              style: AppTypography.caption(color: AppDesign.textSecondary),
            ),
          );
        }

        return _buildPageContent(
          ayat,
          mistakeCounts,
          hasNoteMap,
          noteContentMap,
        );
      },
    );
  }

  Widget _buildPageContent(
    List<Ayah> ayat,
    Map<int, int> mistakeCounts,
    Map<int, bool> hasNoteMap,
    Map<int, String> noteContentMap,
  ) {
    if (widget.viewMode == SettingsRepository.viewModeFullPage) {
      return FullPageMushaf(
        pageNumber: widget.pageNumber,
        pageAyat: ayat,
        mistakeCounts: mistakeCounts,
        hasNoteMap: hasNoteMap,
        themeMode: widget.themeMode,
        onAyahTap: widget.onAyahTap,
      );
    }

    if (widget.viewMode == SettingsRepository.viewModeMushaf) {
      return MushafPage(
        pageNumber: widget.pageNumber,
        pageAyat: ayat,
        mistakeCounts: mistakeCounts,
        hasNoteMap: hasNoteMap,
        themeMode: widget.themeMode,
        fontSize: widget.fontSize,
        onAyahTap: widget.onAyahTap,
      );
    }

    final palette = AppDesign.mushafPalette(widget.themeMode);
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 28),
      itemCount: ayat.length,
      itemBuilder: (context, index) {
        final ayah = ayat[index];
        final card = AyahCardV2(
          ayahNumber: ayah.ayaNo,
          text: ayah.ayaText,
          mistakeCount: mistakeCounts[ayah.id] ?? 0,
          hasNote: hasNoteMap[ayah.id] ?? false,
          noteSnippet: noteContentMap[ayah.id],
          fontSize: (widget.fontSize - 1).clamp(18.0, 32.0).toDouble(),
          themeMode: widget.themeMode,
          onTap: () => widget.onAyahTap(ayah),
        );

        if (ayah.ayaNo == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SurahHeaderBanner(
                  soraName: ayah.soraName,
                  palette: palette,
                  showBasmalah: ayah.sora != 1 &&
                      ayah.sora != 9 &&
                      !QuranHelpers.startsWithBasmalah(ayah.ayaText),
                  fontSize: widget.fontSize,
                ),
              ),
              card,
            ],
          );
        }

        return card;
      },
    );
  }
}

class _NoteEditorDialog extends StatefulWidget {
  final String soraName;
  final int ayaNo;
  final String initialContent;
  final ValueChanged<String> onSave;

  const _NoteEditorDialog({
    required this.soraName,
    required this.ayaNo,
    required this.initialContent,
    required this.onSave,
  });

  @override
  State<_NoteEditorDialog> createState() => _NoteEditorDialogState();
}

class _NoteEditorDialogState extends State<_NoteEditorDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialContent);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: AppDesign.surface,
        title: Text(
          'ملاحظة • ${widget.soraName} (${AppTypography.toArabicDigits(widget.ayaNo)})',
          style: AppTypography.arabicTitle(
            color: AppDesign.gold,
            fontSize: 18,
          ),
        ),
        content: TextField(
          controller: _controller,
          maxLines: 4,
          autofocus: true,
          textAlign: TextAlign.right,
          style: AppTypography.arabicBody(color: AppDesign.textPrimary),
          decoration: InputDecoration(
            hintText: 'اكتب الملاحظة أو رابط الحفظ...',
            hintStyle: AppTypography.caption(color: AppDesign.textSecondary),
            fillColor: AppDesign.surfaceLight,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'إلغاء',
              style: AppTypography.arabicBody(color: AppDesign.textSecondary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppDesign.gold),
            onPressed: () {
              final text = _controller.text.trim();
              if (text.isNotEmpty) {
                widget.onSave(text);
              }
              Navigator.pop(context);
            },
            child: Text(
              'حفظ',
              style: AppTypography.arabicBody(
                color: AppDesign.bgDeep,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
