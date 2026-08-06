import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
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
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text('$_soraName • ${widget.mistake.ayahId}', style: AppTypography.arabicTitle(color: AppDesign.gold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDesign.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            PremiumCard(
              margin: EdgeInsets.zero,
              child: Text(_ayahText, textAlign: TextAlign.right,
                  style: AppTypography.quranAyah(color: AppDesign.textPrimary)),
            ),
            const SizedBox(height: AppDesign.space20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStat('أخطاء التسميع', widget.mistake.recitationCount, AppDesign.gold),
                _buildStat('أخطاء الامتحانات', widget.mistake.examCount, AppDesign.danger),
                _buildStat('المجموع', widget.mistake.totalErrors, AppDesign.softBlue),
              ],
            ),
            const SizedBox(height: AppDesign.space24),
            Text('الملاحظة:', style: AppTypography.arabicTitle(color: AppDesign.gold)),
            const SizedBox(height: AppDesign.space8),
            PremiumCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(12),
              child: Text(
                note?.content ?? 'لا توجد ملاحظة',
                style: AppTypography.arabicBody(color: AppDesign.textSecondary),
              ),
            ),
            const Spacer(),
            AnimatedButton(
              backgroundColor: AppDesign.gold.withOpacity(0.2),
              onPressed: () => _editNote(note?.content ?? ''),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit, color: AppDesign.gold),
                  const SizedBox(width: AppDesign.space8),
                  Text('تعديل الملاحظة', style: AppTypography.arabicBody(color: AppDesign.gold)),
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
        Text(label, style: AppTypography.caption(color: AppDesign.textSecondary)),
      ],
    );
  }

  void _editNote(String currentContent) {
    final controller = TextEditingController(text: currentContent);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppDesign.surface,
        title: Text('تعديل الملاحظة', style: AppTypography.arabicTitle(color: AppDesign.gold)),
        content: TextField(
          controller: controller,
          maxLines: 3,
          style: AppTypography.arabicBody(color: AppDesign.textPrimary),
          decoration: InputDecoration(
            hintText: 'ملاحظة...',
            hintStyle: AppTypography.caption(color: AppDesign.textSecondary),
            fillColor: AppDesign.surfaceLight,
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
            child: Text('حفظ', style: AppTypography.arabicBody(color: AppDesign.bgDeep)),
          ),
        ],
      ),
    );
  }
}