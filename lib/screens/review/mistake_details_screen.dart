import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';
import '../../models/mistake.dart';
import '../../repositories/quran_repository.dart';
import '../../providers/notes_provider.dart';
import '../../widgets/premium_card.dart';
import '../../widgets/animated_button.dart';

class MistakeDetailsScreen extends ConsumerStatefulWidget {
  final Mistake mistake;

  const MistakeDetailsScreen({super.key, required this.mistake});

  @override
  ConsumerState<MistakeDetailsScreen> createState() => _MistakeDetailsScreenState();
}

class _MistakeDetailsScreenState extends ConsumerState<MistakeDetailsScreen> {
  final QuranRepository _quranRepo = QuranRepository();
  String _soraName = '';
  String _ayahText = '';

  @override
  void initState() {
    super.initState();
    _loadAyahData();
  }

  Future<void> _loadAyahData() async {
    final ayah = await _quranRepo.getAyah(widget.mistake.ayahId);
    if (ayah != null) {
      setState(() {
        _soraName = ayah.soraName;
        _ayahText = ayah.ayaText;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final notesNotifier = ref.read(notesProvider.notifier);
    final note = notesNotifier.getNoteByAyahId(widget.mistake.ayahId);

    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(
        title: Text('$_soraName • ${widget.mistake.ayahId}', style: AppTypography.arabicTitle()),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            PremiumCard(
              margin: EdgeInsets.zero,
              child: Text(_ayahText, textAlign: TextAlign.right, style: AppTypography.quranAyah()),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStat('أخطاء التسميع', widget.mistake.recitationCount, AppColors.goldAccent),
                _buildStat('أخطاء الامتحانات', widget.mistake.examCount, AppColors.singleMistakeFg),
                _buildStat('المجموع', widget.mistake.totalErrors, AppColors.primaryAccent),
              ],
            ),
            const SizedBox(height: 24),
            Text('الملاحظة:', style: AppTypography.arabicTitle(color: AppColors.noteHighlightFg)),
            const SizedBox(height: 8),
            PremiumCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(12),
              child: Text(
                note?.content ?? 'لا توجد ملاحظة',
                style: AppTypography.arabicBody(),
              ),
            ),
            const Spacer(),
            AnimatedButton(
              backgroundColor: AppColors.noteHighlight,
              onPressed: () => _editNote(note?.content ?? ''),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.edit, color: AppColors.noteHighlightFg),
                  const SizedBox(width: 8),
                  Text('تعديل الملاحظة', style: AppTypography.arabicBody(color: AppColors.noteHighlightFg)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, int value, Color color) {
    return Column(
      children: [
        Text('$value', style: AppTypography.numberMedium(color: color)),
        Text(label, style: AppTypography.caption()),
      ],
    );
  }

  void _editNote(String currentContent) {
    final controller = TextEditingController(text: currentContent);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.secondaryBg,
        title: Text('تعديل الملاحظة', style: AppTypography.arabicTitle()),
        content: TextField(
          controller: controller,
          maxLines: 3,
          style: AppTypography.arabicBody(),
          decoration: InputDecoration(
            hintText: 'ملاحظة...',
            hintStyle: AppTypography.caption(),
            fillColor: AppColors.tertiaryBg,
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('إلغاء')),
          AnimatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref.read(notesProvider.notifier).saveNote(
                  ayahId: widget.mistake.ayahId,
                  content: controller.text.trim(),
                );
              }
              Navigator.pop(context);
              setState(() {});
            },
            child: Text('حفظ', style: AppTypography.arabicBody(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}