import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';
import '../../models/ayah.dart';
import '../../providers/session_provider.dart';
import '../../providers/mistakes_provider.dart';
import '../../providers/notes_provider.dart';
import '../../repositories/quran_repository.dart';
import '../../widgets/ayah_card.dart';
import '../../widgets/ayah_bottom_sheet.dart';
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
  List<Ayah> ayat = [];
  int currentPage = 1;
  bool pageLoading = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(sessionProvider.notifier).start(page: widget.initialPage);
      currentPage = widget.initialPage;
      _loadPage(currentPage);
    });
  }

  Future<void> _loadPage(int page) async {
    setState(() => pageLoading = true);
    final loaded = await _quranRepo.getPage(page);
    if (mounted) {
      setState(() {
        ayat = loaded;
        pageLoading = false;
      });
    }
  }

  void _changePage(int delta) {
    final notifier = ref.read(sessionProvider.notifier);
    final state = ref.read(sessionProvider);
    if (!state.isRunning) return;
    final newPage = (state.currentPage + delta).clamp(1, 604);
    notifier.changePage(newPage);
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
    final mistakesState = ref.watch(mistakesProvider);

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
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 120),
              itemCount: ayat.length,
              itemBuilder: (context, index) {
                final ayah = ayat[index];
                final mistake = mistakesState.getMistakeByAyahId(ayah.id);
                return AyahCardV2( // الفئة من ملف ayah_card.dart
                  ayahNumber: ayah.ayaNo,
                  text: ayah.ayaText,
                  mistakeCount: mistake?.totalErrors ?? 0,
                  hasNote: ref.read(notesProvider).getNoteByAyahId(ayah.id) != null,
                  onTap: () => _onAyahTap(ayah),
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