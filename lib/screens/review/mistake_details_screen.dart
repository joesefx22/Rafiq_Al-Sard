import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../models/mistake.dart';
import '../../providers/mistakes_provider.dart';
import '../../providers/notes_provider.dart';
import '../../utils/quran_helpers.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/premium_card.dart';
import '../session/session_screen.dart';

class MistakeDetailsScreen extends ConsumerWidget {
  final MistakeWithAyah mistake;

  const MistakeDetailsScreen({
    super.key,
    required this.mistake,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mistakesState = ref.watch(mistakesProvider);
    MistakeWithAyah currentMistake = mistake;
    for (final m in mistakesState.mistakes) {
      if (m.ayahId == mistake.ayahId) {
        currentMistake = m;
        break;
      }
    }

    final notesState = ref.watch(notesProvider);
    String? noteContent;
    for (final n in notesState.notes) {
      if (n.ayahId == currentMistake.ayahId) {
        noteContent = n.content;
        break;
      }
    }

    final hasNote = noteContent != null && noteContent.trim().isNotEmpty;
    final cleanAyah = QuranHelpers.cleanAyahText(currentMistake.ayaText);
    final ayahWithMarker = cleanAyah.isNotEmpty
        ? '$cleanAyah${QuranHelpers.formatAyahEndMarker(currentMistake.ayaNo)}'
        : '';
    final titleText = currentMistake.soraName.isNotEmpty
        ? '${currentMistake.soraName} • آية ${currentMistake.ayaNo}'
        : 'آية ${currentMistake.ayaNo}';

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text(
          titleText,
          style: AppTypography.arabicTitle(color: AppDesign.gold, fontSize: 19),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDesign.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Styled Mushaf preview card
            HeroCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(AppDesign.space20),
              borderColor: AppDesign.gold.withValues(alpha: 0.42),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (currentMistake.soraName.isNotEmpty)
                        _badge(
                          icon: Icons.auto_stories_rounded,
                          label: QuranHelpers.formatSurahTitle(
                            currentMistake.soraName,
                          ),
                          color: AppDesign.gold,
                          bgColor: AppDesign.goldSoft,
                        ),
                      _badge(
                        icon: Icons.description_outlined,
                        label: 'صفحة ${currentMistake.page}',
                        color: AppDesign.softBlue,
                        bgColor: AppDesign.softBlue.withValues(alpha: 0.14),
                      ),
                      _badge(
                        icon: Icons.layers_outlined,
                        label: 'الجزء ${currentMistake.jozz}',
                        color: AppDesign.emerald,
                        bgColor: AppDesign.emeraldBg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppDesign.gold.withValues(alpha: 0.0),
                          AppDesign.gold.withValues(alpha: 0.45),
                          AppDesign.gold.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    ayahWithMarker.isNotEmpty
                        ? ayahWithMarker
                        : 'تعذر عرض نص الآية',
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.quranAyah(
                      color: AppDesign.textPrimary,
                      fontSize: 23,
                      height: 2.05,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDesign.space16),

            // Mistake stats row
            PremiumCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.symmetric(
                horizontal: AppDesign.space12,
                vertical: AppDesign.space16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStat(
                      'أخطاء التسميع',
                      currentMistake.recitationCount,
                      AppDesign.gold,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: AppDesign.glassBorder,
                  ),
                  Expanded(
                    child: _buildStat(
                      'أخطاء الاختبارات',
                      currentMistake.examCount,
                      AppDesign.danger,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 36,
                    color: AppDesign.glassBorder,
                  ),
                  Expanded(
                    child: _buildStat(
                      'الإجمالي',
                      currentMistake.totalErrors,
                      AppDesign.softBlue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDesign.space16),

            // Open in Mushaf CTA
            SizedBox(
              width: double.infinity,
              child: AnimatedButton(
                backgroundColor: AppDesign.gold,
                borderRadius: BorderRadius.circular(AppDesign.radius14),
                padding: const EdgeInsets.symmetric(vertical: 14),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          SessionScreen(initialPage: currentMistake.page),
                    ),
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.menu_book_rounded,
                      color: AppDesign.bgDeep,
                      size: 22,
                    ),
                    const SizedBox(width: AppDesign.space8),
                    Text(
                      'فتح في المصحف',
                      style: AppTypography.arabicBody(
                        color: AppDesign.bgDeep,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppDesign.space24),

            // Note section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الملاحظة',
                  style: AppTypography.arabicSubtitle(
                    color: AppDesign.gold,
                    fontSize: 17,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton.icon(
                      onPressed: () => _editNote(
                        context,
                        ref,
                        currentMistake.ayahId,
                        noteContent ?? '',
                      ),
                      icon: Icon(
                        hasNote
                            ? Icons.edit_outlined
                            : Icons.note_add_outlined,
                        color: AppDesign.gold,
                        size: 18,
                      ),
                      label: Text(
                        hasNote ? 'تعديل' : 'إضافة ملاحظة',
                        style: AppTypography.caption(
                          color: AppDesign.gold,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (hasNote)
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppDesign.danger,
                          size: 20,
                        ),
                        tooltip: 'حذف الملاحظة',
                        onPressed: () => _confirmDeleteNote(
                          context,
                          ref,
                          currentMistake.ayahId,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppDesign.space8),
            PremiumCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(AppDesign.space16),
              borderColor: hasNote
                  ? AppDesign.gold.withValues(alpha: 0.3)
                  : AppDesign.glassBorder,
              child: Text(
                hasNote
                    ? noteContent
                    : 'لا توجد ملاحظة مسجلة لهذه الآية بعد',
                textAlign: TextAlign.right,
                style: AppTypography.arabicBody(
                  color: hasNote
                      ? AppDesign.textPrimary
                      : AppDesign.textSecondary,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: AppDesign.space24),

            // Resolve / mastered action
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmResolveMistake(
                  context,
                  ref,
                  currentMistake,
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppDesign.emerald,
                  backgroundColor: AppDesign.emeraldBg,
                  side: BorderSide(
                    color: AppDesign.emerald.withValues(alpha: 0.45),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDesign.radius14),
                  ),
                ),
                icon: const Icon(Icons.check_circle_outline_rounded, size: 22),
                label: Text(
                  'تم الإتقان • إزالة من الأخطاء',
                  style: AppTypography.arabicBody(
                    color: AppDesign.emerald,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppDesign.space16),
          ],
        ),
      ),
    );
  }

  Widget _badge({
    required IconData icon,
    required String label,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTypography.caption(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, int value, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$value',
            style: AppTypography.numberMedium(color: color, fontSize: 22),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.caption(
            color: AppDesign.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  void _editNote(
    BuildContext context,
    WidgetRef ref,
    int ayahId,
    String currentContent,
  ) {
    showDialog<void>(
      context: context,
      builder: (_) => _MistakeNoteDialog(
        initialContent: currentContent,
        onSave: (content) {
          ref.read(notesProvider.notifier).saveNote(
                ayahId: ayahId,
                content: content,
              );
        },
      ),
    );
  }

  Future<void> _confirmDeleteNote(
    BuildContext context,
    WidgetRef ref,
    int ayahId,
  ) async {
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
          'هل أنت متأكد من حذف هذه الملاحظة؟',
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

    if (confirmed == true && context.mounted) {
      await ref.read(notesProvider.notifier).deleteNote(ayahId);
    }
  }

  Future<void> _confirmResolveMistake(
    BuildContext context,
    WidgetRef ref,
    MistakeWithAyah target,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppDesign.surface,
        title: Text(
          'تأكيد إتقان الآية',
          style: AppTypography.arabicTitle(
            color: AppDesign.emerald,
            fontSize: 18,
          ),
        ),
        content: Text(
          'هل تريد إزالة «${target.soraName} • آية ${target.ayaNo}» من قائمة الأخطاء؟',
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
              backgroundColor: AppDesign.emeraldBg,
              foregroundColor: AppDesign.emerald,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'تأكيد الإتقان',
              style: AppTypography.arabicBody(
                color: AppDesign.emerald,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await ref.read(mistakesProvider.notifier).deleteMistake(target.ayahId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تمت إزالة الآية من قائمة الأخطاء',
          style: AppTypography.arabicBody(
            color: AppDesign.textPrimary,
            fontSize: 14,
          ),
        ),
      ),
    );
    Navigator.pop(context, true);
  }
}

class _MistakeNoteDialog extends StatefulWidget {
  final String initialContent;
  final ValueChanged<String> onSave;

  const _MistakeNoteDialog({
    required this.initialContent,
    required this.onSave,
  });

  @override
  State<_MistakeNoteDialog> createState() => _MistakeNoteDialogState();
}

class _MistakeNoteDialogState extends State<_MistakeNoteDialog> {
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
        widget.initialContent.trim().isEmpty
            ? 'إضافة ملاحظة'
            : 'تعديل الملاحظة',
        style: AppTypography.arabicTitle(color: AppDesign.gold, fontSize: 18),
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
          hintText: 'اكتب ملاحظتك هنا...',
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
