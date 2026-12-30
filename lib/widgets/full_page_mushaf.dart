import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../core/app_design.dart';
import '../core/typography.dart';
import '../models/ayah.dart';
import '../utils/quran_helpers.dart';
import 'surah_header_banner.dart';

class _FullPageSection {
  final bool startsSurah;
  final int sora;
  final String soraName;
  final bool showBasmalah;
  final List<Ayah> ayat;

  const _FullPageSection({
    required this.startsSurah,
    required this.sora,
    required this.soraName,
    required this.showBasmalah,
    required this.ayat,
  });
}

class _FitCacheKey {
  final int pageNumber;
  final int ayatCount;
  final int firstId;
  final int lastId;
  final int widthPx;
  final int heightPx;
  final String notedIdsKey;

  const _FitCacheKey({
    required this.pageNumber,
    required this.ayatCount,
    required this.firstId,
    required this.lastId,
    required this.widthPx,
    required this.heightPx,
    required this.notedIdsKey,
  });

  @override
  bool operator ==(Object other) {
    return other is _FitCacheKey &&
        other.pageNumber == pageNumber &&
        other.ayatCount == ayatCount &&
        other.firstId == firstId &&
        other.lastId == lastId &&
        other.widthPx == widthPx &&
        other.heightPx == heightPx &&
        other.notedIdsKey == notedIdsKey;
  }

  @override
  int get hashCode => Object.hash(
        pageNumber,
        ayatCount,
        firstId,
        lastId,
        widthPx,
        heightPx,
        notedIdsKey,
      );
}

class _FitResult {
  final double fontSize;
  final double lineHeight;

  const _FitResult({
    required this.fontSize,
    required this.lineHeight,
  });
}

/// Full-page 15-line Madinah-style Mushaf widget that dynamically fits the
/// entire page inside the available viewport with ZERO vertical scrolling.
class FullPageMushaf extends StatefulWidget {
  final int pageNumber;
  final List<Ayah> pageAyat;
  final Map<int, int> mistakeCounts;
  final Map<int, bool> hasNoteMap;
  final MushafThemeMode themeMode;
  final ValueChanged<Ayah> onAyahTap;

  const FullPageMushaf({
    super.key,
    required this.pageNumber,
    required this.pageAyat,
    required this.mistakeCounts,
    required this.hasNoteMap,
    this.themeMode = MushafThemeMode.parchment,
    required this.onAyahTap,
  });

  @override
  State<FullPageMushaf> createState() => _FullPageMushafState();
}

class _FullPageMushafState extends State<FullPageMushaf> {
  static const double _minFontSize = 11.0;
  static const double _maxFontSize = 30.0;
  static const double _noteDotWidth = 8.5;
  static const double _noteDotHeight = 9.5;
  static const int _binarySearchSteps = 12;

  final Map<int, TapGestureRecognizer> _recognizers = {};
  _FitCacheKey? _cachedKey;
  _FitResult? _cachedFit;

  @override
  void initState() {
    super.initState();
    _syncRecognizers();
  }

  @override
  void didUpdateWidget(covariant FullPageMushaf oldWidget) {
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

  double _lineHeightFor(double fs) {
    return (1.58 + ((fs - _minFontSize) / (_maxFontSize - _minFontSize)) * 0.24)
        .clamp(1.58, 1.82);
  }

  List<_FullPageSection> _buildSections() {
    final sections = <_FullPageSection>[];
    List<Ayah> currentAyat = [];
    bool currentStartsSurah = false;
    int currentSora = 0;
    String currentSoraName = '';
    bool currentShowBasmalah = false;

    void flush() {
      if (currentAyat.isEmpty) return;
      sections.add(
        _FullPageSection(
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

  String _notedIdsKey() {
    final ids = widget.pageAyat
        .where((a) => widget.hasNoteMap[a.id] ?? false)
        .map((a) => a.id);
    return ids.join(',');
  }

  double _measureTotalHeight(
    List<_FullPageSection> sections,
    double fontSize,
    double maxWidth,
    double bannerHeight,
  ) {
    final measureWidth = (maxWidth - 0.5).clamp(1.0, double.infinity);
    final lineHeight = _lineHeightFor(fontSize);
    final markerFontSize = (fontSize * 0.88).clamp(9.5, 26.0).toDouble();
    double totalHeight = 0.0;

    for (final section in sections) {
      if (section.startsSurah) {
        totalHeight += SurahHeaderBanner.compactTopPadding +
            bannerHeight +
            SurahHeaderBanner.compactBottomPadding +
            (section.showBasmalah
                ? SurahHeaderBanner.compactBasmalahGap * 2
                : SurahHeaderBanner.compactBasmalahGap);

        if (section.showBasmalah) {
          final basmalahPainter = TextPainter(
            text: TextSpan(
              text: SurahHeaderBanner.basmalahText,
              style: AppTypography.quranAyah(
                fontSize: SurahHeaderBanner.compactBasmalahFontSize(fontSize),
                height: SurahHeaderBanner.compactBasmalahLineHeight,
              ),
            ),
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            textScaler: TextScaler.noScaling,
          );
          basmalahPainter.layout(maxWidth: measureWidth);
          totalHeight += basmalahPainter.height;
          basmalahPainter.dispose();
        }
      }

      final baseStyle = AppTypography.quranAyah(
        fontSize: fontSize,
        height: lineHeight,
      );
      final markerStyle = AppTypography.quranAyah(
        fontSize: markerFontSize,
        height: lineHeight,
      );

      final spans = <InlineSpan>[];
      final placeholderDims = <PlaceholderDimensions>[];

      for (final ayah in section.ayat) {
        final hasNote = widget.hasNoteMap[ayah.id] ?? false;
        final cleanedText = QuranHelpers.cleanAyahText(ayah.ayaText);
        final alreadyHasEndSymbol = QuranHelpers.hasAyahEndSymbol(ayah.ayaText);

        spans.add(
          TextSpan(
            text: alreadyHasEndSymbol ? '$cleanedText ' : cleanedText,
            style: baseStyle,
          ),
        );

        if (!alreadyHasEndSymbol) {
          spans.add(
            TextSpan(
              text: QuranHelpers.formatAyahEndMarker(ayah.ayaNo),
              style: markerStyle,
            ),
          );
        }

        if (hasNote) {
          spans.add(
            const WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: SizedBox(width: _noteDotWidth, height: _noteDotHeight),
            ),
          );
          placeholderDims.add(
            const PlaceholderDimensions(
              size: Size(_noteDotWidth, _noteDotHeight),
              alignment: PlaceholderAlignment.middle,
            ),
          );
        }
      }

      final tp = TextPainter(
        text: TextSpan(children: spans),
        textAlign: TextAlign.justify,
        textDirection: TextDirection.rtl,
        textScaler: TextScaler.noScaling,
      );
      if (placeholderDims.isNotEmpty) {
        tp.setPlaceholderDimensions(placeholderDims);
      }
      tp.layout(minWidth: measureWidth, maxWidth: measureWidth);
      totalHeight += tp.height + 0.5;
      tp.dispose();
    }

    return totalHeight;
  }

  _FitResult _computeBestFit({
    required List<_FullPageSection> sections,
    required double availableWidth,
    required double availableHeight,
    required double bannerHeight,
  }) {
    final key = _FitCacheKey(
      pageNumber: widget.pageNumber,
      ayatCount: widget.pageAyat.length,
      firstId: widget.pageAyat.isNotEmpty ? widget.pageAyat.first.id : -1,
      lastId: widget.pageAyat.isNotEmpty ? widget.pageAyat.last.id : -1,
      widthPx: availableWidth.floor(),
      heightPx: availableHeight.floor(),
      notedIdsKey: _notedIdsKey(),
    );

    if (_cachedKey == key && _cachedFit != null) {
      return _cachedFit!;
    }

    final safeTargetHeight = (availableHeight - 8.0).clamp(1.0, double.infinity);

    double bestFontSize = _minFontSize;
    final minHeight = _measureTotalHeight(
      sections,
      _minFontSize,
      availableWidth,
      bannerHeight,
    );

    if (minHeight <= safeTargetHeight) {
      double low = _minFontSize;
      double high = _maxFontSize;
      for (int i = 0; i < _binarySearchSteps; i++) {
        final mid = (low + high) / 2.0;
        final measured = _measureTotalHeight(
          sections,
          mid,
          availableWidth,
          bannerHeight,
        );
        if (measured <= safeTargetHeight) {
          bestFontSize = mid;
          low = mid;
        } else {
          high = mid;
        }
      }
    }

    final result = _FitResult(
      fontSize: bestFontSize,
      lineHeight: _lineHeightFor(bestFontSize),
    );
    _cachedKey = key;
    _cachedFit = result;
    return result;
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
    final surahBannerCount = sections.where((s) => s.startsSurah).length;
    final bannerHeight = surahBannerCount >= 2 ? 30.0 : 34.0;

    return Container(
      margin: const EdgeInsets.fromLTRB(10, 6, 10, 6),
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
          painter: _FullPageCornerOrnamentsPainter(
            color: palette.ornament.withValues(alpha: isParchment ? 0.7 : 0.55),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Column(
              children: [
                _buildTopBar(palette, jozz),
                _buildOrnamentalDivider(palette),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final availableWidth = constraints.maxWidth;
                      final availableHeight = constraints.maxHeight;
                      if (availableWidth <= 0 || availableHeight <= 0) {
                        return const SizedBox.shrink();
                      }

                      final fit = _computeBestFit(
                        sections: sections,
                        availableWidth: availableWidth,
                        availableHeight: availableHeight,
                        bannerHeight: bannerHeight,
                      );

                      final contentColumn = Directionality(
                        textDirection: TextDirection.rtl,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: sections
                              .map(
                                (section) => _buildSection(
                                  section,
                                  palette,
                                  fit,
                                  bannerHeight,
                                ),
                              )
                              .toList(),
                        ),
                      );

                      return SizedBox(
                        width: availableWidth,
                        height: availableHeight,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.center,
                            child: SizedBox(
                              width: availableWidth,
                              child: contentColumn,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),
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
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        child: Row(
          children: [
            Expanded(
              child: Text(
                surahHeader,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: AppTypography.arabicBody(
                  color: palette.secondaryText,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ).copyWith(height: 1.2),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
                  fontSize: 11.5,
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
      padding: const EdgeInsets.symmetric(vertical: 4),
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

  Widget _buildSection(
    _FullPageSection section,
    MushafPalette palette,
    _FitResult fit,
    double bannerHeight,
  ) {
    final spans = <InlineSpan>[];
    final markerFontSize = (fit.fontSize * 0.88).clamp(9.5, 26.0).toDouble();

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
        fontSize: fit.fontSize,
        height: fit.lineHeight,
      ).copyWith(
        backgroundColor: bgColor,
        decoration: decoration,
        decorationColor: decorationColor,
        decorationThickness: decorationThickness,
      );

      spans.add(
        TextSpan(
          text: alreadyHasEndSymbol ? '$cleanedText ' : cleanedText,
          style: baseStyle,
          recognizer: recognizer,
        ),
      );

      if (!alreadyHasEndSymbol) {
        spans.add(
          TextSpan(
            text: QuranHelpers.formatAyahEndMarker(ayah.ayaNo),
            style: AppTypography.quranAyah(
              color: palette.verseNumber,
              fontSize: markerFontSize,
              height: fit.lineHeight,
            ).copyWith(
              backgroundColor: bgColor,
              decoration: TextDecoration.none,
            ),
            recognizer: recognizer,
          ),
        );
      }

      if (hasNote) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: GestureDetector(
              onTap: () => widget.onAyahTap(ayah),
              child: Container(
                margin: const EdgeInsets.only(left: 3, bottom: 4),
                width: 5.5,
                height: 5.5,
                decoration: BoxDecoration(
                  color: palette.noteHighlightBorder,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color:
                          palette.noteHighlightBorder.withValues(alpha: 0.45),
                      blurRadius: 3.5,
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
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (section.startsSurah)
          SurahHeaderBanner(
            soraName: section.soraName,
            palette: palette,
            showBasmalah: section.showBasmalah,
            fontSize: fit.fontSize,
            compact: true,
            bannerHeight: bannerHeight,
          ),
        Text.rich(
          TextSpan(children: spans),
          textAlign: TextAlign.justify,
          textDirection: TextDirection.rtl,
          textScaler: TextScaler.noScaling,
        ),
      ],
    );
  }

  Widget _buildBottomPageOrnament(MushafPalette palette) {
    return Container(
      key: const ValueKey('full_page_mushaf_footer'),
      padding: const EdgeInsets.only(top: 2, bottom: 1),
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
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2.5),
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
                fontSize: 13.5,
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

class _FullPageCornerOrnamentsPainter extends CustomPainter {
  final Color color;

  _FullPageCornerOrnamentsPainter({required this.color});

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
  bool shouldRepaint(covariant _FullPageCornerOrnamentsPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
