import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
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
  late PageController _pageController;
  int currentPage = 1;

  @override
  void initState() {
    super.initState();
    currentPage = widget.initialPage;
    // PageController يبدأ من index = 0 (الصفحة الأولى = index 0)
    _pageController = PageController(initialPage: widget.initialPage - 1);
    
    Future.microtask(() {
      ref.read(sessionProvider.notifier).start(page: currentPage);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int pageIndex) {
    final newPage = pageIndex + 1;
    setState(() {
      currentPage = newPage;
    });
    ref.read(sessionProvider.notifier).changePage(newPage);
  }

  void _goToPage(int targetPage) {
    if (targetPage < 1 || targetPage > 604) return;
    _pageController.animateToPage(
      targetPage - 1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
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
          setState(() {});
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
        backgroundColor: AppDesign.surface,
        title: Text('ملاحظة', style: AppTypography.arabicTitle(color: AppDesign.gold)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          textAlign: TextAlign.right,
          style: AppTypography.arabicBody(color: AppDesign.textPrimary),
          decoration: InputDecoration(
            hintText: 'اكتب الملاحظة...',
            hintStyle: AppTypography.caption(color: AppDesign.textSecondary),
            fillColor: AppDesign.surfaceLight,
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppDesign.gold),
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref.read(notesProvider.notifier).saveNote(ayahId: ayah.id, content: controller.text.trim());
              }
              Navigator.pop(ctx);
              setState(() {});
            },
            child: Text('حفظ', style: AppTypography.arabicBody(color: AppDesign.bgDeep)),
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
        duration: Duration.zero,
      ),
    ).then((_) {
      ref.read(sessionProvider.notifier).reset();
      Navigator.popUntil(context, (route) => route.isFirst);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(sessionProvider);

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        backgroundColor: AppDesign.surface.withOpacity(0.8),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const TimerWidget(),
            Text('صفحة $currentPage', style: AppTypography.arabicBody(color: AppDesign.textPrimary)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppDesign.dangerBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${sessionState.mistakesCount}',
                style: AppTypography.caption(color: AppDesign.danger),
              ),
            ),
          ],
        ),
      ),
      // تغليف المكون بـ Directionality RTL لجعل السحب يطابق تقليب الكتاب العربي
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: PageView.builder(
          controller: _pageController,
          itemCount: 604,
          onPageChanged: _onPageChanged,
          itemBuilder: (context, index) {
            final pageNum = index + 1;
            return AnimatedBuilder(
              animation: _pageController,
              builder: (context, child) {
                double value = 0.0;
                if (_pageController.position.haveDimensions) {
                  value = (_pageController.page ?? _pageController.initialPage.toDouble()) - index;
                }
                
                // أنيميشن تقليب الصفحة ثلاثي الأبعاد مع التلاشي والظل (Book Flip Animation)
                final double rotate = (value * pi / 6).clamp(-pi / 3, pi / 3);
                final double opacity = (1 - value.abs() * 0.4).clamp(0.2, 1.0);
                final double scale = (1 - value.abs() * 0.05).clamp(0.9, 1.0);

                return Transform(
                  alignment: value > 0 ? Alignment.centerRight : Alignment.centerLeft,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001) // Depth (3D)
                    ..rotateY(rotate)
                    ..scale(scale),
                  child: Opacity(
                    opacity: opacity,
                    child: child,
                  ),
                );
              },
              child: _QuranPageContent(
                pageNumber: pageNum,
                onAyahTap: _onAyahTap,
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // الزر الأيسر (سهم يتجه لليسار) -> يزيد العداد والصفحة
              _buildPageButton(Icons.chevron_left, () => _goToPage(currentPage + 1)),
              ElevatedButton(
                onPressed: _endSession,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppDesign.dangerBg,
                  foregroundColor: AppDesign.danger,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text('إنهاء الجلسة', style: AppTypography.arabicBody()),
              ),
              // الزر الأيمن (سهم يتجه لليمين) -> يقلل العداد والصفحة
              _buildPageButton(Icons.chevron_right, () => _goToPage(currentPage - 1)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPageButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: AppDesign.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: AppDesign.gold, size: 24),
        ),
      ),
    );
  }
}

// ويدجت منفصل لبناء محتوى الصفحة بشكل خفيف ومنفصل
class _QuranPageContent extends ConsumerWidget {
  final int pageNumber;
  final Function(Ayah) onAyahTap;

  const _QuranPageContent({
    required this.pageNumber,
    required this.onAyahTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mistakesState = ref.watch(mistakesProvider);

    return FutureBuilder<List<Ayah>>(
      future: QuranRepository().getPage(pageNumber),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator(color: AppDesign.gold));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final ayat = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 120),
          itemCount: ayat.length,
          itemBuilder: (context, index) {
            final ayah = ayat[index];
            final m = mistakesState.mistakes.where((mm) => mm.ayahId == ayah.id).firstOrNull;
            final mistakeCount = m?.totalErrors ?? 0;
            final hasNote = ref.read(notesProvider.notifier).getNoteByAyahId(ayah.id) != null;

            return AyahCardV2(
              ayahNumber: ayah.ayaNo,
              text: ayah.ayaText,
              mistakeCount: mistakeCount,
              hasNote: hasNote,
              onTap: () => onAyahTap(ayah),
            );
          },
        );
      },
    );
  }
}