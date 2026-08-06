import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';
import '../../models/ayah.dart';
import '../../providers/session_provider.dart';
import '../../providers/mistakes_provider.dart';
import '../../providers/notes_provider.dart';
import '../../repositories/quran_repository.dart';
import '../../widgets/mushaf_page.dart';
import '../../widgets/timer_widget.dart';
import 'end_session_dialog.dart';

class SessionScreen extends ConsumerStatefulWidget {
  final int initialPage;
  const SessionScreen({super.key, required this.initialPage});

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen> {
  final QuranRepository _quranRepo = QuranRepository();
  List<Ayah> currentPageAyat = [];
  int currentPage = 1;
  bool pageLoading = false;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.initialPage - 1);
    currentPage = widget.initialPage;
    Future.microtask(() {
      ref.read(sessionProvider.notifier).start(page: currentPage);
      _loadPage(currentPage);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadPage(int page) async {
    setState(() => pageLoading = true);
    try {
      final ayat = await _quranRepo.getPage(page);
      if (mounted) {
        setState(() {
          currentPageAyat = ayat;
          pageLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => pageLoading = false);
    }
  }

  void _changePage(int delta) {
    final notifier = ref.read(sessionProvider.notifier);
    final state = ref.read(sessionProvider);
    if (!state.isRunning) return;
    int newPage = (state.currentPage + delta).clamp(1, 604);
    notifier.changePage(newPage);
    _pageController.animateToPage(
      newPage - 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
    setState(() => currentPage = newPage);
    _loadPage(newPage);
  }

  void _onAyahTap(Ayah ayah) {
    final mistakesNotifier = ref.read(mistakesProvider.notifier);
    final notesNotifier = ref.read(notesProvider.notifier);
    final mistake = mistakesNotifier.getMistakeByAyahId(ayah.id);
    final note = notesNotifier.getNoteByAyahId(ayah.id);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AyahBottomSheet(
        soraName: ayah.soraName,
        ayaNo: ayah.ayaNo,
        mistakesCount: mistake?.totalErrors ?? 0,
        hasNote: note != null,
        onRecordMistake: () {
          ref.read(sessionProvider.notifier).addMistake(ayah.id);
          mistakesNotifier.addRecitationMistake(ayah.id);
          Navigator.pop(context);
        },
        onEditNote: () {
          Navigator.pop(context);
          _showNoteDialog(ayah, note?.content ?? '');
        },
      ),
    );
  }

  void _showNoteDialog(Ayah ayah, String existingContent) {
    final controller = TextEditingController(text: existingContent);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.secondaryBg,
        title: Text('ملاحظة', style: AppTypography.arabicTitle()),
        content: TextField(
          controller: controller,
          maxLines: 3,
          textAlign: TextAlign.right,
          style: AppTypography.arabicBody(),
          decoration: InputDecoration(
            hintText: 'اكتب الملاحظة...',
            hintStyle: AppTypography.caption(),
            fillColor: AppColors.tertiaryBg,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: AppTypography.arabicBody()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryAccent,
            ),
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref.read(notesProvider.notifier).saveNote(
                      ayahId: ayah.id,
                      content: controller.text.trim(),
                    );
              }
              Navigator.pop(ctx);
            },
            child: Text('حفظ', style: AppTypography.arabicBody(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _endSession() {
    final state = ref.read(sessionProvider);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => EndSessionDialog(
        startPage: state.startPage,
        mistakes: state.mistakes.toList(),
        duration: state.duration,
      ),
    ).then((_) {
      ref.read(sessionProvider.notifier).reset();
      Navigator.popUntil(context, (route) => route.isFirst);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(sessionProvider);

    // تجميع بيانات الأخطاء والملاحظات للصفحة الحالية
    final mistakeCounts = <int, int>{};
    final hasNoteMap = <int, bool>{};
    for (final ayah in currentPageAyat) {
      final m = ref.read(mistakesProvider.notifier).getMistakeByAyahId(ayah.id);
      mistakeCounts[ayah.id] = m?.totalErrors ?? 0;
      hasNoteMap[ayah.id] =
          ref.read(notesProvider.notifier).getNoteByAyahId(ayah.id) != null;
    }

    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryBg.withOpacity(0.8),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TimerWidget(duration: sessionState.duration),
            Text('صفحة $currentPage', style: AppTypography.arabicBody()),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.singleMistakeBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${sessionState.mistakesCount}',
                style: AppTypography.caption(color: AppColors.singleMistakeFg),
              ),
            ),
          ],
        ),
      ),
      body: pageLoading
          ? const Center(child: CircularProgressIndicator())
          : PageView.builder(
              controller: _pageController,
              reverse: true, // تنقل من اليمين لليسار (مثل الكتاب العربي)
              itemCount: 604,
              onPageChanged: (index) {
                final newPage = index + 1;
                if (newPage != currentPage) {
                  ref.read(sessionProvider.notifier).changePage(newPage);
                  setState(() => currentPage = newPage);
                  _loadPage(newPage);
                }
              },
              itemBuilder: (context, index) {
                return MushafPage(
                  pageAyat: currentPageAyat,
                  mistakeCounts: mistakeCounts,
                  hasNoteMap: hasNoteMap,
                  onAyahTap: _onAyahTap,
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildPageButton(Icons.chevron_left, () => _changePage(-1)),
              ElevatedButton(
                onPressed: _endSession,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.singleMistakeBg,
                  foregroundColor: AppColors.singleMistakeFg,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('إنهاء الجلسة', style: AppTypography.arabicBody()),
              ),
              _buildPageButton(Icons.chevron_right, () => _changePage(1)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: AppColors.glassBg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: AppColors.warmWhite, size: 24),
        ),
      ),
    );
  }
}