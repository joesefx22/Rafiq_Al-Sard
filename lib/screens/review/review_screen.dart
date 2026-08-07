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
import '../../widgets/mistake_tile.dart';
import '../../widgets/note_tile.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/animated_button.dart'; // ← تمت الإضافة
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
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text('المراجعة', style: AppTypography.arabicTitle(color: AppDesign.gold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppDesign.gold,
          labelColor: AppDesign.gold,
          unselectedLabelColor: AppDesign.textSecondary,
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
    if (state.isLoading) {
      return Center(child: CircularProgressIndicator(color: AppDesign.gold));
    }
    if (state.mistakes.isEmpty) {
      return const EmptyState(
        message: 'ما شاء الله! لا توجد أخطاء مسجلة 🌱',
        icon: Icons.verified_outlined,
      );
    }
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
    if (state.isLoading) {
      return Center(child: CircularProgressIndicator(color: AppDesign.gold));
    }
    if (state.notes.isEmpty) {
      return const EmptyState(message: 'لا توجد ملاحظات', icon: Icons.note_add_outlined);
    }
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
          _stat('إجمالي الأخطاء', '$totalErrors', AppDesign.gold),
          _stat('التسميع', '$totalRecitation', AppDesign.gold),
          _stat('الامتحانات', '$totalExam', AppDesign.danger),
          _stat('المواضع', '${mistakes.length}', AppDesign.textPrimary),
        ],
      ),
    );
  }

  Widget _buildNotesSummary(List<Note> notes) {
    return PremiumCard(
      margin: const EdgeInsets.all(12),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.note_alt, color: AppDesign.gold),
        const SizedBox(width: 10),
        Text('${notes.length} ملاحظة', style: AppTypography.arabicBody(color: AppDesign.textPrimary)),
      ]),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: AppTypography.numberMedium(color: color)),
        const SizedBox(height: 4),
        Text(label, style: AppTypography.caption(color: AppDesign.textSecondary)),
      ],
    );
  }

  void _editNoteDialog(Note note) {
    final controller = TextEditingController(text: note.content);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppDesign.surface,
        title: Text('تعديل الملاحظة', style: AppTypography.arabicTitle(color: AppDesign.gold)),
        content: TextField(
          controller: controller,
          maxLines: 4,
          textAlign: TextAlign.right,
          style: AppTypography.arabicBody(color: AppDesign.textPrimary),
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
            onPressed: () => Navigator.pop(ctx),
            child: Text('إلغاء', style: AppTypography.arabicBody(color: AppDesign.textSecondary)),
          ),
          AnimatedButton(
            backgroundColor: AppDesign.gold,
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref.read(notesProvider.notifier).saveNote(
                      ayahId: note.ayahId,
                      content: controller.text.trim(),
                    );
              }
              Navigator.pop(ctx);
            },
            child: Text('حفظ', style: AppTypography.arabicBody(color: AppDesign.bgDeep)),
          ),
        ],
      ),
    );
  }
}

// ========== تبويب الجلسات ==========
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

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Center(child: CircularProgressIndicator(color: AppDesign.gold));
    }
    if (sessions.isEmpty) {
      return const EmptyState(message: 'لا توجد جلسات سابقة', icon: Icons.history);
    }
    return Column(
      children: [
        PremiumCard(
          margin: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.history, color: AppDesign.gold),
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
                  title: Text(
                    'جلسة ${s.id}',
                    style: AppTypography.arabicBody(color: AppDesign.textPrimary),
                  ),
                  subtitle: Text(
                    'صفحة ${s.startPage} → ${s.endPage}  •  ${s.mistakesCount} خطأ',
                    style: AppTypography.caption(color: AppDesign.textSecondary),
                  ),
                  trailing: Icon(Icons.arrow_forward_ios, color: AppDesign.textSecondary, size: 16),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}