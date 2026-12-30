import 'package:flutter/material.dart';
import '../core/app_design.dart';
import '../core/typography.dart';
import '../utils/quran_helpers.dart';
import 'glass_bottom_sheet.dart';

class AyahBottomSheet extends StatelessWidget {
  final String soraName;
  final int ayaNo;
  final String ayaText;
  final int recitationMistakes;
  final int examMistakes;
  final String? noteContent;
  final VoidCallback onRecordMistake;
  final VoidCallback onEditNote;
  final VoidCallback? onDeleteNote;

  const AyahBottomSheet({
    super.key,
    required this.soraName,
    required this.ayaNo,
    required this.ayaText,
    this.recitationMistakes = 0,
    this.examMistakes = 0,
    this.noteContent,
    required this.onRecordMistake,
    required this.onEditNote,
    this.onDeleteNote,
  });

  @override
  Widget build(BuildContext context) {
    final totalMistakes = recitationMistakes + examMistakes;
    final trimmedNote = noteContent?.trim();
    final hasNote = trimmedNote != null && trimmedNote.isNotEmpty;
    final cleanText = QuranHelpers.cleanAyahText(ayaText);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: GlassBottomSheet(
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppDesign.textSecondary.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Surah & Ayah pill
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppDesign.gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppDesign.gold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      '${QuranHelpers.formatSurahTitle(soraName)} • آية ${AppTypography.toArabicDigits(ayaNo)}',
                      style: AppTypography.arabicBody(
                        color: AppDesign.gold,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Ayah text preview
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppDesign.bgDeep.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(AppDesign.radius14),
                    border: Border.all(
                      color: AppDesign.gold.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Text(
                    cleanText,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.quranAyah(
                      color: AppDesign.textPrimary,
                      fontSize: 20,
                      height: 1.9,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Mistake breakdown strip
                if (totalMistakes > 0)
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _statChip(
                        label: 'التسميع',
                        value: AppTypography.toArabicDigits(recitationMistakes),
                        color: AppDesign.danger,
                        bgColor: AppDesign.dangerBg,
                      ),
                      _statChip(
                        label: 'الاختبارات',
                        value: AppTypography.toArabicDigits(examMistakes),
                        color: AppDesign.repeatedDanger,
                        bgColor: AppDesign.repeatedDangerBg,
                      ),
                      _statChip(
                        label: 'الإجمالي',
                        value: AppTypography.toArabicDigits(totalMistakes),
                        color: AppDesign.gold,
                        bgColor: AppDesign.goldSoft,
                      ),
                    ],
                  )
                else
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppDesign.emeraldBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppDesign.emerald.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: AppDesign.emerald,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'لا توجد أخطاء مسجلة',
                            style: AppTypography.caption(
                              color: AppDesign.emerald,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Existing note preview
                if (hasNote) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppDesign.gold.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppDesign.radius12),
                      border: Border.all(
                        color: AppDesign.gold.withValues(alpha: 0.32),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.sticky_note_2_outlined,
                          size: 18,
                          color: AppDesign.gold,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            trimmedNote,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                            style: AppTypography.caption(
                              color: AppDesign.textPrimary,
                              fontSize: 13.5,
                            ).copyWith(height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),
                const Divider(color: AppDesign.glassBorder, height: 1),

                // Action: Record mistake
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppDesign.dangerBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.error_outline_rounded,
                      color: AppDesign.danger,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    'تسجيل خطأ',
                    style: AppTypography.arabicBody(
                      color: AppDesign.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: totalMistakes > 0
                      ? Text(
                          'إضافة خطأ تسميع جديد (السابق: ${AppTypography.toArabicDigits(totalMistakes)})',
                          style: AppTypography.caption(
                            color: AppDesign.danger,
                            fontSize: 12,
                          ),
                        )
                      : Text(
                          'تسجيل خطأ في التسميع على هذه الآية',
                          style: AppTypography.caption(
                            color: AppDesign.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                  trailing: const Icon(
                    Icons.chevron_left_rounded,
                    color: AppDesign.textSecondary,
                  ),
                  onTap: onRecordMistake,
                ),
                const Divider(color: AppDesign.glassBorder, height: 1),

                // Action: Add / Edit note
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: hasNote
                          ? AppDesign.gold.withValues(alpha: 0.18)
                          : AppDesign.surfaceLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      hasNote
                          ? Icons.edit_note_rounded
                          : Icons.note_add_rounded,
                      color: hasNote ? AppDesign.gold : AppDesign.softBlue,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    hasNote ? 'تعديل الملاحظة' : 'إضافة ملاحظة',
                    style: AppTypography.arabicBody(
                      color: AppDesign.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    hasNote
                        ? 'تحديث الملاحظة المرتبطة بهذه الآية'
                        : 'تدوين تنبيه أو رابط حفظ أو متشابهة',
                    style: AppTypography.caption(
                      color: AppDesign.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_left_rounded,
                    color: AppDesign.textSecondary,
                  ),
                  onTap: onEditNote,
                ),

                // Action: Delete note (only when note exists)
                if (hasNote && onDeleteNote != null) ...[
                  const Divider(color: AppDesign.glassBorder, height: 1),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppDesign.dangerBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppDesign.danger,
                        size: 22,
                      ),
                    ),
                    title: Text(
                      'حذف الملاحظة',
                      style: AppTypography.arabicBody(
                        color: AppDesign.danger,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: onDeleteNote,
                  ),
                ],
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }

  Widget _statChip({
    required String label,
    required String value,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.38), width: 0.9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: AppTypography.caption(color: AppDesign.textSecondary, fontSize: 12),
          ),
          Text(
            value,
            style: AppTypography.numberMedium(
              color: color,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}