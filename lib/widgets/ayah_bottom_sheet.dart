import 'package:flutter/material.dart';
import '../core/colors.dart';
import '../core/typography.dart';
import 'glass_bottom_sheet.dart';

class AyahBottomSheet extends StatelessWidget {
  final String soraName;
  final int ayaNo;
  final int mistakesCount;
  final bool hasNote;
  final VoidCallback onRecordMistake;
  final VoidCallback onEditNote;

  const AyahBottomSheet({
    super.key,
    required this.soraName,
    required this.ayaNo,
    required this.mistakesCount,
    required this.hasNote,
    required this.onRecordMistake,
    required this.onEditNote,
  });

  @override
  Widget build(BuildContext context) {
    return GlassBottomSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // مقبض السحب
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.mutedText.withOpacity(0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // عنوان
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.goldAccent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.goldAccent.withOpacity(0.5),
                  ),
                ),
                child: Text(
                  '$soraName • $ayaNo',
                  style: AppTypography.arabicBody(color: AppColors.goldAccent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // خيار تسجيل الخطأ
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.singleMistakeBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.error_outline_rounded,
                  color: AppColors.singleMistakeFg, size: 22),
            ),
            title: Text(
              'تسجيل خطأ',
              style: AppTypography.arabicBody(),
            ),
            subtitle: mistakesCount > 0
                ? Text(
                    '${mistakesCount} خطأ سابق',
                    style: AppTypography.caption(color: AppColors.singleMistakeFg),
                  )
                : null,
            onTap: onRecordMistake,
          ),
          const Divider(color: AppColors.glassBorder, height: 1),
          // خيار تعديل الملاحظة
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: hasNote ? AppColors.noteHighlight : AppColors.tertiaryBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                hasNote ? Icons.edit_note_rounded : Icons.note_add_rounded,
                color: hasNote ? AppColors.noteHighlightFg : AppColors.primaryAccent,
                size: 22,
              ),
            ),
            title: Text(
              hasNote ? 'تعديل الملاحظة' : 'إضافة ملاحظة',
              style: AppTypography.arabicBody(),
            ),
            onTap: onEditNote,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}