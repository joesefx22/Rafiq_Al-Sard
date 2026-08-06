import 'package:flutter/material.dart';
import '../core/app_design.dart';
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
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppDesign.textSecondary.withOpacity(0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppDesign.gold.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppDesign.gold.withOpacity(0.5)),
                ),
                child: Text(
                  '$soraName • $ayaNo',
                  style: AppTypography.arabicBody(color: AppDesign.gold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppDesign.dangerBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.error_outline_rounded, color: AppDesign.danger, size: 22),
            ),
            title: Text('تسجيل خطأ', style: AppTypography.arabicBody(color: AppDesign.textPrimary)),
            subtitle: mistakesCount > 0
                ? Text('${mistakesCount} خطأ سابق', style: AppTypography.caption(color: AppDesign.danger))
                : null,
            onTap: onRecordMistake,
          ),
          const Divider(color: AppDesign.glassBorder, height: 1),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: hasNote ? AppDesign.gold.withOpacity(0.2) : AppDesign.surfaceLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                hasNote ? Icons.edit_note_rounded : Icons.note_add_rounded,
                color: hasNote ? AppDesign.gold : AppDesign.softBlue,
                size: 22,
              ),
            ),
            title: Text(
              hasNote ? 'تعديل الملاحظة' : 'إضافة ملاحظة',
              style: AppTypography.arabicBody(color: AppDesign.textPrimary),
            ),
            onTap: onEditNote,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}