import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';
import '../../models/mistake.dart';
import '../../models/note.dart';
import '../../providers/mistakes_provider.dart';
import '../../providers/notes_provider.dart';
import '../../repositories/session_repository.dart';
import '../../widgets/mistake_tile.dart';
import '../../widgets/note_tile.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/animated_button.dart';
import 'mistake_details_screen.dart';
import 'session_details_screen.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    Future.microtask(() {
      ref.read(mistakesProvider.notifier).loadMistakes();
      ref.read(notesProvider.notifier).loadNotes();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mistakesState = ref.watch(mistakesProvider);
    final notesState = ref.watch(notesProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(
        title: Text('المراجعة', style: AppTypography.arabicTitle()),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primaryAccent,
          labelColor: AppColors.primaryAccent,
          unselectedLabelColor: AppColors.mutedText,
          tabs: const [
            Tab(text: 'الأخطاء'),
            Tab(text: 'الملاحظات'),
            Tab(text: 'الجلسات'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMistakesTab(mistakesState),
          _buildNotesTab(notesState),
          const _SessionsTab(),
        ],
      ),
    );
  }

  Widget _buildMistakesTab(MistakesState state) {
    if (state.isLoading) return const Center(child: CircularProgressIndicator());
    if (state.mistakes.isEmpty) return const EmptyState(message: 'ما شاء الله! لا توجد أخطاء مسجلة 🌱', icon: Icons.verified_outlined);

    return Column(
      children: [
        _buildMistakesSummary(state.mistakes),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: state.mistakes.length,
            itemBuilder: (context, index) {
              final mistake = state.mistakes[index];
              return MistakeTile(
                mistake: mistake,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MistakeDetailsScreen(mistake: mistake),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNotesTab(NotesState state) {
    if (state.isLoading) return const Center(child: CircularProgressIndicator());
    if (state.notes.isEmpty) return const EmptyState(message: 'لا توجد ملاحظات', icon: Icons.note_add_outlined);

    return Column(
      children: [
        _buildNotesSummary(state.notes),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: state.notes.length,
            itemBuilder: (context, index) {
              final note = state.notes[index];
              return NoteTile(
                note: note,
                onTap: () => _editNoteDialog(note),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMistakesSummary(List<Mistake> mistakes) {
    final totalErrors = mistakes.fold<int>(0, (sum, m) => sum + m.totalErrors);
    final totalRecitation = mistakes.fold<int>(0, (sum, m) => sum + m.recitationCount);
    final totalExam = mistakes.fold<int>(0, (sum, m) => sum + m.examCount);

    return PremiumCard(
      margin: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _stat('إجمالي الأخطاء', '$totalErrors', AppColors.primaryAccent),
          _stat('التسميع', '$totalRecitation', AppColors.goldAccent),
          _stat('الامتحانات', '$totalExam', AppColors.singleMistakeFg),
          _stat('المواضع', '${mistakes.length}', AppColors.warmWhite),
        ],
      ),
    );
  }

  Widget _buildNotesSummary(List<Note> notes) {
    return PremiumCard(
      margin: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.note_alt, color: AppColors.goldAccent),
          const SizedBox(width: 10),
          Text('${notes.length} ملاحظة', style: AppTypography.arabicBody()),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: AppTypography.numberMedium(color: color)),
        const SizedBox(height: 4),
        Text(label, style: AppTypography.caption()),
      ],
    );
  }

  void _editNoteDialog(Note note) {
    final controller = TextEditingController(text: note.content);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.secondaryBg,
        title: Text('تعديل الملاحظة', style: AppTypography.arabicTitle()),
        content: TextField(
          controller: controller,
          maxLines: 4,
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
          AnimatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref.read(notesProvider.notifier).saveNote(
                      ayahId: note.ayahId,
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
}

// ========== تبويب الجلسات (تصميم فاخر) ==========
class _SessionsTab extends ConsumerStatefulWidget {
  const _SessionsTab();

  @override
  ConsumerState<_SessionsTab> createState() => _SessionsTabState();
}

class _SessionsTabState extends ConsumerState<_SessionsTab> {
  final SessionRepository _sessionRepo = SessionRepository();
  List<Session> sessions = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    try {
      final list = await _sessionRepo.getAllSessions();
      if (mounted) setState(() { sessions = list; isLoading = false; });
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (sessions.isEmpty) return const EmptyState(message: 'لا توجد جلسات سابقة', icon: Icons.history);

    return Column(
      children: [
        PremiumCard(
          margin: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.history, color: AppColors.primaryAccent),
              const SizedBox(width: 10),
              Text('${sessions.length} جلسة مسجلة', style: AppTypography.arabicBody()),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 4),
            itemCount: sessions.length,
            itemBuilder: (context, index) {
              final s = sessions[index];
              return PremiumCard(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => SessionDetailsScreen(session: s)),
                    );
                  },
                  title: Text('جلسة ${s.id}', style: AppTypography.arabicBody()),
                  subtitle: Text(
                    'صفحة ${s.startPage} → ${s.endPage}  •  ${s.mistakesCount} خطأ',
                    style: AppTypography.caption(),
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, color: AppColors.mutedText, size: 16),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}