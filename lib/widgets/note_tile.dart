import 'package:flutter/material.dart';

import '../core/app_design.dart';
import '../core/typography.dart';
import '../models/note.dart';
import '../utils/quran_helpers.dart';
import 'premium_card.dart';

class NoteTile extends StatelessWidget {
  final NoteWithAyah note;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const NoteTile({
    super.key,
    required this.note,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cleanedAyah = QuranHelpers.cleanAyahText(note.ayaText);
    final surahLabel = note.soraName.isNotEmpty
        ? '${note.soraName} • آية ${note.ayaNo}'
        : 'آية ${note.ayaNo}';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDesign.radius16),
        child: PremiumCard(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          padding: const EdgeInsets.all(14),
          borderRadius: BorderRadius.circular(AppDesign.radius16),
          borderColor: AppDesign.gold.withValues(alpha: 0.3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppDesign.goldSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppDesign.gold.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            surahLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(
                              color: AppDesign.gold,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppDesign.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppDesign.glassBorder),
                          ),
                          child: Text(
                            'ص ${note.page}',
                            style: AppTypography.caption(
                              color: AppDesign.textSecondary,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onEdit != null)
                    IconButton(
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: AppDesign.gold,
                        size: 20,
                      ),
                      tooltip: 'تعديل الملاحظة',
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.all(6),
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      onPressed: onEdit,
                    ),
                  if (onDelete != null)
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppDesign.danger,
                        size: 20,
                      ),
                      tooltip: 'حذف الملاحظة',
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.all(6),
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      onPressed: onDelete,
                    ),
                ],
              ),
              if (cleanedAyah.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppDesign.bgDeep.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(AppDesign.radius12),
                    border: Border.all(color: AppDesign.glassBorder),
                  ),
                  child: Text(
                    cleanedAyah,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.quranAyah(
                      color: AppDesign.textSecondary,
                      fontSize: 16,
                      height: 1.65,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.sticky_note_2_outlined,
                      size: 18,
                      color: AppDesign.gold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      note.content,
                      textAlign: TextAlign.right,
                      style: AppTypography.arabicBody(
                        color: AppDesign.textPrimary,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
