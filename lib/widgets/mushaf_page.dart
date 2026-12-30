import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../core/app_design.dart';
import '../core/typography.dart';
import '../models/ayah.dart';
import '../utils/quran_helpers.dart';
import 'surah_header_banner.dart';

class _MushafSection {
  final bool startsSurah;
  final int sora;
  final String soraName;
  final bool showBasmalah;
  final List<Ayah> ayat;

  const _MushafSection({
    required this.startsSurah,
    required this.sora,
    required this.soraName,
    required this.showBasmalah,
    required this.ayat,
  });
}

/// Authentic framed Mushaf page widget supporting `parchment`, `night`, and
/// `amoled` themes with high-contrast mistake/note highlighting and properly
/// managed [TapGestureRecognizer] instances.
class MushafPage extends StatefulWidget {
  final int pageNumber;
  final List<Ayah> pageAyat;
  final Map<int, int> mistakeCounts;
  final Map<int, bool> hasNoteMap;
  final MushafThemeMode themeMode;
  final double fontSize;
  final ValueChanged<Ayah> onAyahTap;

  const MushafPage({
    super.key,
    required this.pageNumber,
    required this.pageAyat,
    required this.mistakeCounts,
    required this.hasNoteMap,
    this.themeMode = MushafThemeMode.parchment,
    this.fontSize = 24.0,
    required this.onAyahTap,
  });

  @override
  State<MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<MushafPage> {
  final Map<int, TapGestureRecognizer> _recognizers = {};

  @override
  void initState() {
    super.initState();
    _syncRecognizers();
  }

  @override
  void didUpdateWidget(covariant MushafPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncRecognizers();
  }

  void _syncRecognizers() {
    final activeIds = widget.pageAyat.map((a) => a.id).toSet();
    final staleIds =
        _recognizers.keys.where((id) => !activeIds.contains(id)).toList();
    for (final id in staleIds) {
      _recognizers.remove(id)?.dispose();
    }

    for (final ayah in widget.pageAyat) {
      final recognizer = _recognizers.putIfAbsent(
        ayah.id,
        TapGestureRecognizer.new,
      );
      recognizer.onTap = () => widget.onAyahTap(ayah);
    }
  }

  @override
  void dispose() {
    for (final recognizer in _recognizers.values) {
      recognizer.dispose();
    }
    _recognizers.clear();
    super.dispose();
  }

  List<_MushafSection> _buildSections() {
    final sections = <_MushafSection>[];
    List<Ayah> currentAyat = [];
    bool currentStartsSurah = false;
    int currentSora = 0;
    String currentSoraName = '';
    bool currentShowBasmalah = false;

    void flush() {
      if (currentAyat.isEmpty) return;
      sections.add(
        _MushafSection(
          startsSurah: currentStartsSurah,
          sora: currentSora,
          soraName: currentSoraName,
          showBasmalah: currentShowBasmalah,
          ayat: currentAyat,
        ),
      );
    }

    for (final ayah in widget.pageAyat) {
      if (ayah.ayaNo == 1) {
        flush();
        currentStartsSurah = true;
        currentSora = ayah.sora;
        currentSoraName = ayah.soraName;
        // Skip Basmalah on Surah 1 (Al-Fatiha: already Ayah 1), Surah 9
        // (At-Tawbah: has no Basmalah), and whenever ayaText already starts
        // with Basmalah.
        currentShowBasmalah = ayah.sora != 1 &&
            ayah.sora != 9 &&
            !QuranHelpers.startsWithBasmalah(ayah.ayaText);
        currentAyat = [ayah];
      } else {
        if (currentAyat.isEmpty) {
          currentStartsSurah = false;
          currentSora = ayah.sora;
          currentSoraName = ayah.soraName;
          currentShowBasmalah = false;
        }
        currentAyat.add(ayah);
      }
    }
    flush();
    return sections;
  }

  String _headerSurahNames() {
    final seen = <String>{};
    final names = <String>[];
    for (final ayah in widget.pageAyat) {
      final clean = ayah.soraName.trim();
      if (clean.isNotEmpty && seen.add(clean)) {
        names.add(clean);
      }
    }
    if (names.isEmpty) return '';
    if (names.length == 1) {
      return QuranHelpers.formatSurahTitle(names.first);
    }
    return names.join(' • ');
  }

  LinearGradient _paperGradient(MushafPalette palette) {
    switch (palette.mode) {
      case MushafThemeMode.parchment:
        return LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            const Color(0xFFFFFCF3),
            palette.background,
            palette.frameBackground,
          ],
        );
      case MushafThemeMode.night:
        return const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF141E36),
            Color(0xFF0E1528),
            Color(0xFF0A1020),
          ],
        );
      case MushafThemeMode.amoled:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF040508),
            Color(0xFF000000),
            Color(0xFF020305),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppDesign.mushafPalette(widget.themeMode);
    final isParchment = palette.mode == MushafThemeMode.parchment;
    final jozz = widget.pageAyat.isNotEmpty ? widget.pageAyat.first.jozz : 1;
    final sections = _buildSections();

    return Container(
      margin: const EdgeInsets.fromLTRB(10, 8, 10, 6),
      decoration: BoxDecoration(
        gradient: _paperGradient(palette),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: palette.border,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isParchment ? 0.28 : 0.55),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
          if (!isParchment)
            BoxShadow(
              color: AppDesign.gold.withValues(alpha: 0.08),
              blurRadius: 14,
              spreadRadius: 1,
            ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: palette.border.withValues(alpha: 0.45),
            width: 0.85,
          ),
        ),
        child: CustomPaint(
          painter: _MushafCornerOrnamentsPainter(
            color: palette.ornament.withValues(alpha: isParchment ? 0.7 : 0.55),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Column(
              children: [
                _buildTopBar(palette, jozz),
                _buildOrnamentalDivider(palette),
                Expanded(
                  child: ClipRect(
                    child: SingleChildScrollView(
                      key: const ValueKey('mushaf_page_scroll'),
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(top: 6, bottom: 20),
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: sections
                              .map((section) => _buildSection(section, palette))
                              .toList(),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _buildBottomPageOrnament(palette),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(MushafPalette palette, int jozz) {
    final surahHeader = _headerSurahNames();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Row(
          children: [
            // Right side in RTL: Surah name(s)
            Expanded(
              child: Text(
                surahHeader,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: AppTypography.arabicBody(
                  color: palette.secondaryText,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ).copyWith(height: 1.2),
              ),
            ),
            const SizedBox(width: 10),
            // Left side in RTL: Juz indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2.5),
              decoration: BoxDecoration(
                color: palette.ornamentBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: palette.border.withValues(alpha: 0.45),
                  width: 0.7,
                ),
              ),
              child: Text(
                'الجزء ${AppTypography.toArabicDigits(jozz)}',
                style: AppTypography.caption(
                  color: palette.ornament,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ).copyWith(height: 1.2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrnamentalDivider(MushafPalette palette) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 0.8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    palette.border.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Transform.rotate(
              angle: 0.785398,
              child: Container(
                width: 5.5,
                height: 5.5,
                decoration: BoxDecoration(
                  color: palette.ornament.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 0.8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    palette.border.withValues(alpha: 0.55),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(_MushafSection section, MushafPalette palette) {
    final spans = <InlineSpan>[];

    for (final ayah in section.ayat) {
      final errors = widget.mistakeCounts[ayah.id] ?? 0;
      final hasNote = widget.hasNoteMap[ayah.id] ?? false;
      final recognizer = _recognizers[ayah.id];

      final cleanedText = QuranHelpers.cleanAyahText(ayah.ayaText);
      final alreadyHasEndSymbol = QuranHelpers.hasAyahEndSymbol(ayah.ayaText);

      Color textColor = palette.text;
      Color? bgColor;
      TextDecoration decoration = TextDecoration.none;
      Color? decorationColor;
      double? decorationThickness;

      if (errors == 1) {
        bgColor = palette.singleMistakeBg;
        textColor = palette.singleMistakeText;
        decoration = TextDecoration.underline;
        decorationColor = palette.singleMistakeText.withValues(alpha: 0.65);
        decorationThickness = 1.4;
      } else if (errors >= 2) {
        bgColor = palette.repeatedMistakeBg;
        textColor = palette.repeatedMistakeText;
        decoration = TextDecoration.underline;
        decorationColor = palette.repeatedMistakeText.withValues(alpha: 0.72);
        decorationThickness = 1.6;
      } else if (hasNote) {
        bgColor = palette.noteHighlightBg;
        textColor = palette.text;
      }

      final baseStyle = AppTypography.quranAyah(
        color: textColor,
        fontSize: widget.fontSize,
        height: 2.15,
      ).copyWith(
        backgroundColor: bgColor,
        decoration: decoration,
        decorationColor: decorationColor,
        decorationThickness: decorationThickness,
      );

      // Ayah body leaf span (recognizer attached directly to every leaf span).
      spans.add(
        TextSpan(
          text: alreadyHasEndSymbol ? '$cleanedText ' : cleanedText,
          style: baseStyle,
          recognizer: recognizer,
        ),
      );

      // Ornate end marker leaf span if source text does not already include one.
      if (!alreadyHasEndSymbol) {
        spans.add(
          TextSpan(
            text: QuranHelpers.formatAyahEndMarker(ayah.ayaNo),
            style: AppTypography.quranAyah(
              color: palette.verseNumber,
              fontSize: (widget.fontSize * 0.88).clamp(16.0, 28.0).toDouble(),
              height: 2.15,
            ).copyWith(
              backgroundColor: bgColor,
              decoration: TextDecoration.none,
            ),
            recognizer: recognizer,
          ),
        );
      }

      // Subtle gold indicator dot right next to the ayah marker when noted.
      if (hasNote) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: GestureDetector(
              onTap: () => widget.onAyahTap(ayah),
              child: Container(
                margin: const EdgeInsets.only(left: 4, bottom: 8),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: palette.noteHighlightBorder,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color:
                          palette.noteHighlightBorder.withValues(alpha: 0.45),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (section.startsSurah)
          SurahHeaderBanner(
            soraName: section.soraName,
            palette: palette,
            showBasmalah: section.showBasmalah,
            fontSize: widget.fontSize,
          ),
        Text.rich(
          TextSpan(children: spans),
          textAlign: TextAlign.justify,
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }

  Widget _buildBottomPageOrnament(MushafPalette palette) {
    return Container(
      key: const ValueKey('mushaf_page_footer'),
      padding: const EdgeInsets.only(top: 4, bottom: 2),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 0.8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    palette.border.withValues(alpha: 0.55),
                  ],
                ),
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 10),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
            decoration: BoxDecoration(
              color: palette.ornamentBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: palette.border.withValues(alpha: 0.7),
                width: 0.9,
              ),
            ),
            child: Text(
              AppTypography.toArabicDigits(widget.pageNumber),
              style: AppTypography.numberMedium(
                color: palette.ornament,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ).copyWith(height: 1.1),
            ),
          ),
          Expanded(
            child: Container(
              height: 0.8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    palette.border.withValues(alpha: 0.55),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MushafCornerOrnamentsPainter extends CustomPainter {
  final Color color;

  _MushafCornerOrnamentsPainter({required this.color});

  void _drawCorner(
    Canvas canvas,
    Offset origin,
    double dx,
    double dy,
  ) {
    const len = 14.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(origin.dx + dx * len, origin.dy)
      ..lineTo(origin.dx, origin.dy)
      ..lineTo(origin.dx, origin.dy + dy * len);
    canvas.drawPath(path, paint);

    canvas.drawCircle(
      Offset(origin.dx + dx * 4.5, origin.dy + dy * 4.5),
      1.6,
      Paint()..color = color,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    const inset = 6.0;
    _drawCorner(canvas, const Offset(inset, inset), 1, 1);
    _drawCorner(canvas, Offset(size.width - inset, inset), -1, 1);
    _drawCorner(canvas, Offset(inset, size.height - inset), 1, -1);
    _drawCorner(
      canvas,
      Offset(size.width - inset, size.height - inset),
      -1,
      -1,
    );
  }

  @override
  bool shouldRepaint(covariant _MushafCornerOrnamentsPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
