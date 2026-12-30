import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../models/mistake.dart';
import '../../models/note.dart';
import '../../models/session.dart';
import '../../providers/mistakes_provider.dart';
import '../../providers/notes_provider.dart';
import '../../repositories/session_repository.dart';
import '../../utils/duration_formatter.dart';
import '../../utils/quran_helpers.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/mistake_tile.dart';
import '../../widgets/note_tile.dart';
import '../../widgets/premium_card.dart';
import '../exam/exam_setup_screen.dart';
import 'mistake_details_screen.dart';
import 'session_details_screen.dart';

enum MistakeFilter { all, repeated, recitation, exam }

class ReviewScreen extends ConsumerStatefulWidget {
  final bool embedded;
  final int refreshTrigger;
  final String? initialSurahFilter;
  final int filterTrigger;
  final int initialTabIndex;
  final VoidCallback? onSurahFilterCleared;
  final VoidCallback? onDataChanged;
  final Future<List<Session>> Function()? sessionsLoader;
  final SessionRepository? sessionRepository;
  final bool autoLoad;

  const ReviewScreen({
    super.key,
    this.embedded = false,
    this.refreshTrigger = 0,
    this.initialSurahFilter,
    this.filterTrigger = 0,
    this.initialTabIndex = 0,
    this.onSurahFilterCleared,
    this.onDataChanged,
    this.sessionsLoader,
    this.sessionRepository,
    this.autoLoad = true,
  });

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController _searchController;

  MistakeFilter _selectedFilter = MistakeFilter.all;
  String _searchQuery = '';
  String? _activeSurahFilter;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 2).toInt(),
    );
    _searchController = TextEditingController();
    _activeSurahFilter = widget.initialSurahFilter;

    if (widget.autoLoad) {
      Future.microtask(() {
        if (!mounted) return;
        ref.read(mistakesProvider.notifier).loadMistakes(
              silent: ref.read(mistakesProvider).mistakes.isNotEmpty,
            );
        ref.read(notesProvider.notifier).loadNotes(
              silent: ref.read(notesProvider).notes.isNotEmpty,
            );
      });
    }
  }

  @override
  void didUpdateWidget(covariant ReviewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filterTrigger != oldWidget.filterTrigger ||
        widget.initialSurahFilter != oldWidget.initialSurahFilter) {
      setState(() {
        _activeSurahFilter = widget.initialSurahFilter;
        if (widget.initialSurahFilter != null &&
            widget.initialSurahFilter!.isNotEmpty) {
          _selectedFilter = MistakeFilter.all;
          _searchQuery = '';
          _searchController.clear();
          if (_tabController.index != 0) {
            _tabController.animateTo(0);
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<MistakeWithAyah> _applyMistakeFilters(List<MistakeWithAyah> source) {
    final normalizedQuery = QuranHelpers.normalizeArabicForSearch(_searchQuery);
    final normalizedSurahFilter = _activeSurahFilter != null &&
            _activeSurahFilter!.trim().isNotEmpty
        ? QuranHelpers.normalizeArabicForSearch(_activeSurahFilter!)
        : null;

    return source.where((m) {
      if (normalizedSurahFilter != null) {
        final normalizedName = QuranHelpers.normalizeArabicForSearch(m.soraName);
        if (normalizedName != normalizedSurahFilter) return false;
      }

      switch (_selectedFilter) {
        case MistakeFilter.all:
          break;
        case MistakeFilter.repeated:
          if (m.totalErrors < 2) return false;
          break;
        case MistakeFilter.recitation:
          if (m.recitationCount <= 0) return false;
          break;
        case MistakeFilter.exam:
          if (m.examCount <= 0) return false;
          break;
      }

      if (normalizedQuery.isNotEmpty) {
        final nameMatch = QuranHelpers.normalizeArabicForSearch(m.soraName)
            .contains(normalizedQuery);
        final textMatch = QuranHelpers.normalizeArabicForSearch(m.ayaText)
            .contains(normalizedQuery);
        if (!nameMatch && !textMatch) return false;
      }

      return true;
    }).toList();
  }

  void _resetFilters() {
    setState(() {
      _selectedFilter = MistakeFilter.all;
      _searchQuery = '';
      _searchController.clear();
      _activeSurahFilter = null;
    });
    widget.onSurahFilterCleared?.call();
  }

  @override
  Widget build(BuildContext context) {
    final mistakesState = ref.watch(mistakesProvider);
    final notesState = ref.watch(notesProvider);
    final content = _buildContent(mistakesState, notesState);

    if (widget.embedded) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text(
          'المراجعة',
          style: AppTypography.arabicTitle(color: AppDesign.gold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: content,
    );
  }

  Widget _buildContent(MistakesState mistakesState, NotesState notesState) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppDesign.surface.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(AppDesign.radius14),
            border: Border.all(color: AppDesign.glassBorder),
          ),
          child: TabBar(
            controller: _tabController,
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            indicator: BoxDecoration(
              color: AppDesign.gold.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppDesign.gold.withValues(alpha: 0.45),
              ),
            ),
            labelColor: AppDesign.gold,
            unselectedLabelColor: AppDesign.textSecondary,
            labelStyle: AppTypography.arabicBody(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
            unselectedLabelStyle: AppTypography.arabicBody(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            tabs: const [
              Tab(text: 'الأخطاء'),
              Tab(text: 'الملاحظات'),
              Tab(text: 'الجلسات'),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildMistakesTab(mistakesState),
              _buildNotesTab(notesState),
              _SessionsTab(
                refreshTrigger: widget.refreshTrigger,
                sessionsLoader: widget.sessionsLoader,
                sessionRepository: widget.sessionRepository,
                onDataChanged: widget.onDataChanged,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMistakesTab(MistakesState state) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppDesign.gold),
      );
    }
    if (state.mistakes.isEmpty) {
      return const EmptyState(
        message: 'ما شاء الله! لا توجد أخطاء مسجلة 🌱',
        icon: Icons.verified_outlined,
      );
    }

    final filtered = _applyMistakeFilters(state.mistakes);

    return Column(
      children: [
        _buildMistakesSummary(state.mistakes),
        _buildSearchField(),
        _buildFilterRow(),
        if (_activeSurahFilter != null && _activeSurahFilter!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: InputChip(
                backgroundColor: AppDesign.goldSoft,
                side: BorderSide(color: AppDesign.gold.withValues(alpha: 0.45)),
                label: Text(
                  'السورة: $_activeSurahFilter',
                  style: AppTypography.caption(
                    color: AppDesign.gold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                deleteIcon: const Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: AppDesign.gold,
                ),
                onDeleted: () {
                  setState(() => _activeSurahFilter = null);
                  widget.onSurahFilterCleared?.call();
                },
              ),
            ),
          ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.filter_alt_off_outlined,
                          size: 56,
                          color: AppDesign.textSecondary.withValues(alpha: 0.6),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'لا توجد نتائج مطابقة للبحث أو الفلتر',
                          textAlign: TextAlign.center,
                          style: AppTypography.arabicBody(
                            color: AppDesign.textSecondary,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _resetFilters,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppDesign.gold,
                            side: BorderSide(
                              color: AppDesign.gold.withValues(alpha: 0.45),
                            ),
                          ),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: Text(
                            'إعادة ضبط الفلتر',
                            style: AppTypography.caption(
                              color: AppDesign.gold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(0, 6, 0, 88),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final mistake = filtered[index];
                    return MistakeTile(
                      mistake: mistake,
                      onTap: () async {
                        final resolved = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                MistakeDetailsScreen(mistake: mistake),
                          ),
                        );
                        if (resolved == true && mounted) {
                          widget.onDataChanged?.call();
                        }
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: TextField(
        controller: _searchController,
        textAlign: TextAlign.right,
        onChanged: (value) => setState(() => _searchQuery = value),
        style: AppTypography.arabicBody(
          color: AppDesign.textPrimary,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          isDense: true,
          hintText: 'ابحث باسم السورة أو نص الآية...',
          hintStyle: AppTypography.caption(
            color: AppDesign.textSecondary,
            fontSize: 13,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppDesign.gold,
            size: 20,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.clear_rounded,
                    color: AppDesign.textSecondary,
                    size: 18,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
          filled: true,
          fillColor: AppDesign.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDesign.radius12),
            borderSide: const BorderSide(color: AppDesign.glassBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDesign.radius12),
            borderSide: const BorderSide(color: AppDesign.glassBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDesign.radius12),
            borderSide: BorderSide(
              color: AppDesign.gold.withValues(alpha: 0.6),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    const items = [
      (MistakeFilter.all, 'الكل'),
      (MistakeFilter.repeated, 'متكررة 2+'),
      (MistakeFilter.recitation, 'تسميع'),
      (MistakeFilter.exam, 'اختبارات'),
    ];

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (filter, label) = items[index];
          final selected = _selectedFilter == filter;
          return ChoiceChip(
            label: Text(
              label,
              style: AppTypography.caption(
                color: selected ? AppDesign.bgDeep : AppDesign.textPrimary,
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            selected: selected,
            selectedColor: AppDesign.gold,
            backgroundColor: AppDesign.surface,
            showCheckmark: false,
            side: BorderSide(
              color: selected ? AppDesign.gold : AppDesign.glassBorder,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            onSelected: (_) => setState(() => _selectedFilter = filter),
          );
        },
      ),
    );
  }

  Widget _buildMistakesSummary(List<MistakeWithAyah> mistakes) {
    final totalErrors = mistakes.fold<int>(0, (sum, m) => sum + m.totalErrors);
    final totalRecitation =
        mistakes.fold<int>(0, (sum, m) => sum + m.recitationCount);
    final totalExam = mistakes.fold<int>(0, (sum, m) => sum + m.examCount);

    return PremiumCard(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _stat('إجمالي الأخطاء', '$totalErrors', AppDesign.gold),
              ),
              Expanded(
                child: _stat('التسميع', '$totalRecitation', AppDesign.gold),
              ),
              Expanded(
                child: _stat('الاختبارات', '$totalExam', AppDesign.danger),
              ),
              Expanded(
                child: _stat(
                  'المواضع',
                  '${mistakes.length}',
                  AppDesign.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: AnimatedButton(
              backgroundColor: AppDesign.gold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppDesign.radius12),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ExamSetupScreen()),
                );
                if (!mounted) return;
                ref.read(mistakesProvider.notifier).loadMistakes(silent: true);
                widget.onDataChanged?.call();
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.quiz_rounded,
                    color: AppDesign.gold,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'ابدأ اختبار الأخطاء',
                    style: AppTypography.arabicBody(
                      color: AppDesign.gold,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesTab(NotesState state) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppDesign.gold),
      );
    }
    if (state.notes.isEmpty) {
      return const EmptyState(
        message: 'لا توجد ملاحظات',
        icon: Icons.note_add_outlined,
      );
    }
    return Column(
      children: [
        _buildNotesSummary(state.notes),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(0, 4, 0, 88),
            itemCount: state.notes.length,
            itemBuilder: (context, index) {
              final note = state.notes[index];
              return NoteTile(
                note: note,
                onTap: () => _editNoteDialog(note),
                onEdit: () => _editNoteDialog(note),
                onDelete: () => _confirmDeleteNote(note),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNotesSummary(List<NoteWithAyah> notes) {
    return PremiumCard(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.note_alt_outlined, color: AppDesign.gold),
          const SizedBox(width: 10),
          Text(
            '${notes.length} ملاحظة',
            style: AppTypography.arabicBody(color: AppDesign.textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: AppTypography.numberMedium(color: color)),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption(
            color: AppDesign.textSecondary,
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }

  void _editNoteDialog(NoteWithAyah note) {
    showDialog<void>(
      context: context,
      builder: (_) => _NoteEditorDialog(
        title: note.soraName.isNotEmpty
            ? 'تعديل ملاحظة ${note.soraName} • آية ${note.ayaNo}'
            : 'تعديل الملاحظة',
        initialContent: note.content,
        onSave: (content) {
          ref.read(notesProvider.notifier).saveNote(
                ayahId: note.ayahId,
                content: content,
              );
        },
      ),
    );
  }

  Future<void> _confirmDeleteNote(NoteWithAyah note) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppDesign.surface,
        title: Text(
          'حذف الملاحظة',
          style: AppTypography.arabicTitle(
            color: AppDesign.danger,
            fontSize: 18,
          ),
        ),
        content: Text(
          'هل أنت متأكد من حذف ملاحظة ${note.soraName.isNotEmpty ? '${note.soraName} • آية ${note.ayaNo}' : 'هذه الآية'}؟',
          style: AppTypography.arabicBody(
            color: AppDesign.textPrimary,
            fontSize: 14.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'إلغاء',
              style: AppTypography.arabicBody(
                color: AppDesign.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppDesign.dangerBg,
              foregroundColor: AppDesign.danger,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'حذف',
              style: AppTypography.arabicBody(
                color: AppDesign.danger,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref.read(notesProvider.notifier).deleteNote(note.ayahId);
    }
  }
}

class _NoteEditorDialog extends StatefulWidget {
  final String title;
  final String initialContent;
  final ValueChanged<String> onSave;

  const _NoteEditorDialog({
    required this.title,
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
    return AlertDialog(
      backgroundColor: AppDesign.surface,
      title: Text(
        widget.title,
        style: AppTypography.arabicTitle(color: AppDesign.gold, fontSize: 17),
      ),
      content: TextField(
        controller: _controller,
        maxLines: 4,
        textAlign: TextAlign.right,
        style: AppTypography.arabicBody(
          color: AppDesign.textPrimary,
          fontSize: 14.5,
        ),
        decoration: InputDecoration(
          hintText: 'اكتب الملاحظة...',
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
            style: AppTypography.arabicBody(
              color: AppDesign.textSecondary,
              fontSize: 14,
            ),
          ),
        ),
        AnimatedButton(
          backgroundColor: AppDesign.gold,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

// ========== تبويب الجلسات ==========
class _SessionsTab extends ConsumerStatefulWidget {
  final int refreshTrigger;
  final Future<List<Session>> Function()? sessionsLoader;
  final SessionRepository? sessionRepository;
  final VoidCallback? onDataChanged;

  const _SessionsTab({
    this.refreshTrigger = 0,
    this.sessionsLoader,
    this.sessionRepository,
    this.onDataChanged,
  });

  @override
  ConsumerState<_SessionsTab> createState() => _SessionsTabState();
}

class _SessionsTabState extends ConsumerState<_SessionsTab> {
  late final SessionRepository _sessionRepo;
  List<Session> sessions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _sessionRepo = widget.sessionRepository ?? SessionRepository();
    _loadSessions();
  }

  @override
  void didUpdateWidget(covariant _SessionsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshTrigger != oldWidget.refreshTrigger) {
      _loadSessions();
    }
  }

  Future<void> _loadSessions() async {
    try {
      final list = widget.sessionsLoader != null
          ? await widget.sessionsLoader!()
          : await _sessionRepo.getAllSessions();
      if (mounted) {
        setState(() {
          sessions = list;
          isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Future<void> _confirmDeleteSession(Session session) async {
    final sessionId = session.id;
    if (sessionId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppDesign.surface,
        title: Text(
          'حذف الجلسة',
          style: AppTypography.arabicTitle(
            color: AppDesign.danger,
            fontSize: 18,
          ),
        ),
        content: Text(
          'هل أنت متأكد من حذف جلسة ${DurationFormatter.formatDateTime(session.startedAt)}؟',
          style: AppTypography.arabicBody(
            color: AppDesign.textPrimary,
            fontSize: 14.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'إلغاء',
              style: AppTypography.arabicBody(
                color: AppDesign.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppDesign.dangerBg,
              foregroundColor: AppDesign.danger,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'حذف',
              style: AppTypography.arabicBody(
                color: AppDesign.danger,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await _sessionRepo.deleteSession(sessionId);
    await _loadSessions();
    widget.onDataChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppDesign.gold),
      );
    }
    if (sessions.isEmpty) {
      return const EmptyState(
        message: 'لا توجد جلسات سابقة',
        icon: Icons.history,
      );
    }
    return Column(
      children: [
        PremiumCard(
          margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.history, color: AppDesign.gold),
              const SizedBox(width: 10),
              Text(
                '${sessions.length} جلسة مسجلة',
                style: AppTypography.arabicBody(color: AppDesign.textPrimary),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(0, 4, 0, 88),
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final s = sessions[index];
              final hasMistakes = s.mistakesCount > 0;
              final pillColor =
                  hasMistakes ? AppDesign.danger : AppDesign.emerald;
              final pillBg =
                  hasMistakes ? AppDesign.dangerBg : AppDesign.emeraldBg;
              final pillText = hasMistakes
                  ? (s.mistakesCount == 1
                      ? '1 خطأ'
                      : '${s.mistakesCount} أخطاء')
                  : 'بلا أخطاء';

              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    final deleted = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SessionDetailsScreen(
                          session: s,
                          sessionRepository: _sessionRepo,
                        ),
                      ),
                    );
                    if (deleted == true && mounted) {
                      await _loadSessions();
                      widget.onDataChanged?.call();
                    }
                  },
                  borderRadius: BorderRadius.circular(AppDesign.radius16),
                  child: PremiumCard(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    padding: const EdgeInsets.all(14),
                    borderColor: hasMistakes
                        ? AppDesign.danger.withValues(alpha: 0.25)
                        : AppDesign.emerald.withValues(alpha: 0.25),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 14,
                              color: AppDesign.gold,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                DurationFormatter.formatDateTime(s.startedAt),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.arabicBody(
                                  color: AppDesign.textPrimary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: pillBg,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: pillColor.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                pillText,
                                style: AppTypography.caption(
                                  color: pillColor,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (s.id != null)
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppDesign.danger,
                                  size: 19,
                                ),
                                tooltip: 'حذف الجلسة',
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.all(4),
                                constraints: const BoxConstraints(
                                  minWidth: 30,
                                  minHeight: 30,
                                ),
                                onPressed: () => _confirmDeleteSession(s),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _sessionMeta(
                              Icons.menu_book_rounded,
                              'صفحة ${s.startPage} → ${s.endPage}',
                            ),
                            _sessionMeta(
                              Icons.timer_outlined,
                              DurationFormatter.format(
                                Duration(seconds: s.durationSeconds),
                              ),
                            ),
                            _sessionMeta(
                              Icons.speed_rounded,
                              '${s.minutesPerJozz.toStringAsFixed(1)} د/جزء',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _sessionMeta(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppDesign.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTypography.caption(
            color: AppDesign.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
