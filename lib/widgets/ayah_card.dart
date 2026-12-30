import 'package:flutter/material.dart';
import '../core/app_design.dart';
import '../core/typography.dart';
import '../utils/quran_helpers.dart';

class AyahCardV2 extends StatelessWidget {
  final int ayahNumber;
  final String text;
  final int mistakeCount;
  final bool hasNote;
  final String? noteSnippet;
  final double fontSize;
  final MushafThemeMode themeMode;
  final VoidCallback onTap;

  const AyahCardV2({
    super.key,
    required this.ayahNumber,
    required this.text,
    required this.mistakeCount,
    this.hasNote = false,
    this.noteSnippet,
    this.fontSize = 22.0,
    this.themeMode = MushafThemeMode.night,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = AppDesign.mushafPalette(themeMode);
    final isParchment = themeMode == MushafThemeMode.parchment;

    Color cardBg = isParchment
        ? palette.background
        : themeMode == MushafThemeMode.amoled
            ? const Color(0xFF06080F)
            : AppDesign.surface;
    Color borderColor = palette.border.withValues(alpha: isParchment ? 0.45 : 0.25);
    Color badgeColor = palette.ornament;
    Color badgeBg = palette.ornamentBg;
    Color inkColor = palette.text;

    if (mistakeCount == 1) {
      cardBg = isParchment
          ? Color.alphaBlend(palette.singleMistakeBg, palette.background)
          : AppDesign.dangerBg;
      borderColor = isParchment
          ? palette.singleMistakeText.withValues(alpha: 0.45)
          : AppDesign.danger.withValues(alpha: 0.65);
      badgeColor = isParchment ? palette.singleMistakeText : AppDesign.danger;
      badgeBg = badgeColor.withValues(alpha: 0.14);
      inkColor = isParchment ? palette.singleMistakeText : palette.text;
    } else if (mistakeCount >= 2) {
      cardBg = isParchment
          ? Color.alphaBlend(palette.repeatedMistakeBg, palette.background)
          : AppDesign.repeatedDangerBg;
      borderColor = isParchment
          ? palette.repeatedMistakeText.withValues(alpha: 0.5)
          : AppDesign.repeatedDanger.withValues(alpha: 0.72);
      badgeColor =
          isParchment ? palette.repeatedMistakeText : AppDesign.repeatedDanger;
      badgeBg = badgeColor.withValues(alpha: 0.15);
      inkColor = isParchment ? palette.repeatedMistakeText : palette.text;
    } else if (hasNote) {
      cardBg = isParchment
          ? Color.alphaBlend(palette.noteHighlightBg, palette.background)
          : Color.alphaBlend(
              AppDesign.gold.withValues(alpha: 0.08),
              themeMode == MushafThemeMode.amoled
                  ? const Color(0xFF06080F)
                  : AppDesign.surface,
            );
      borderColor = palette.noteHighlightBorder.withValues(alpha: 0.62);
    }

    final cleanText = QuranHelpers.cleanAyahText(text);
    final trimmedSnippet = noteSnippet?.trim();
    final hasSnippet = trimmedSnippet != null && trimmedSnippet.isNotEmpty;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(AppDesign.radius16),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isParchment ? 0.14 : 0.3),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppDesign.radius16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppDesign.radius16),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Right side in RTL: ornate rotated diamond ayah badge
                  _OrnateAyahBadge(
                    number: ayahNumber,
                    color: badgeColor,
                    fillColor: badgeBg,
                  ),
                  const SizedBox(width: 14),
                  // Quran text and metadata chips
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          cleanText,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: AppTypography.quranAyah(
                            color: inkColor,
                            fontSize: fontSize,
                            height: 1.95,
                          ),
                        ),
                        if (mistakeCount > 0 || hasNote) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (mistakeCount > 0)
                                _buildMistakePill(
                                  mistakeCount,
                                  isParchment,
                                  palette,
                                ),
                              if (hasNote && !hasSnippet)
                                _buildNoteBadge(palette),
                            ],
                          ),
                          if (hasNote && hasSnippet) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: palette.ornamentBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: palette.noteHighlightBorder
                                      .withValues(alpha: 0.4),
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.sticky_note_2_outlined,
                                    size: 15,
                                    color: palette.ornament,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      trimmedSnippet,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.right,
                                      style: AppTypography.caption(
                                        color: palette.secondaryText,
                                        fontSize: 12.5,
                                      ).copyWith(height: 1.4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMistakePill(
    int count,
    bool isParchment,
    MushafPalette palette,
  ) {
    final isRepeated = count >= 2;
    final fg = isRepeated
        ? (isParchment ? palette.repeatedMistakeText : AppDesign.repeatedDanger)
        : (isParchment ? palette.singleMistakeText : AppDesign.danger);
    final bg = isRepeated
        ? (isParchment ? palette.repeatedMistakeBg : AppDesign.repeatedDangerBg)
        : (isParchment ? palette.singleMistakeBg : AppDesign.dangerBg);
    final label = count == 1
        ? 'خطأ واحد'
        : '${AppTypography.toArabicDigits(count)} أخطاء';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.55), width: 0.9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.caption(
              color: fg,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ).copyWith(height: 1.2),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteBadge(MushafPalette palette) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: palette.ornamentBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: palette.noteHighlightBorder.withValues(alpha: 0.55),
          width: 0.9,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.sticky_note_2_outlined, size: 13.5, color: palette.ornament),
          const SizedBox(width: 4),
          Text(
            'ملاحظة',
            style: AppTypography.caption(
              color: palette.ornament,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ).copyWith(height: 1.2),
          ),
        ],
      ),
    );
  }
}

class _OrnateAyahBadge extends StatelessWidget {
  final int number;
  final Color color;
  final Color fillColor;

  const _OrnateAyahBadge({
    required this.number,
    required this.color,
    required this.fillColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 42,
      height: 42,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: 0.785398,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: color.withValues(alpha: 0.85),
                  width: 1.2,
                ),
              ),
            ),
          ),
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: color.withValues(alpha: 0.85),
                width: 1.2,
              ),
            ),
          ),
          Text(
            AppTypography.toArabicDigits(number),
            style: AppTypography.numberMedium(
              color: color,
              fontSize: number >= 100 ? 12 : 14,
              fontWeight: FontWeight.w700,
            ).copyWith(height: 1.1),
          ),
        ],
      ),
    );
  }
}