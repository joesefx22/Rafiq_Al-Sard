import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/app_design.dart';
import '../core/typography.dart';
import '../utils/quran_helpers.dart';

/// Ornamental Islamic cartouche banner rendered before a surah's first ayah,
/// optionally followed by a centered Basmalah line.
class SurahHeaderBanner extends StatelessWidget {
  final String soraName;
  final MushafPalette palette;
  final bool showBasmalah;
  final double fontSize;

  const SurahHeaderBanner({
    super.key,
    required this.soraName,
    required this.palette,
    required this.showBasmalah,
    this.fontSize = 24.0,
  });

  static const String _basmalahText =
      'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  @override
  Widget build(BuildContext context) {
    final isParchment = palette.mode == MushafThemeMode.parchment;
    final titleColor =
        isParchment ? const Color(0xFF4E3411) : palette.ornament;

    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: CustomPaint(
              painter: _SurahBannerPainter(
                ornamentColor: palette.ornament,
                fillColor: palette.ornamentBg,
                accentColor: isParchment
                    ? const Color(0xFF157A57)
                    : AppDesign.emerald,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 42),
                  child: Text(
                    QuranHelpers.formatSurahTitle(soraName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.arabicTitle(
                      color: titleColor,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ).copyWith(height: 1.25),
                  ),
                ),
              ),
            ),
          ),
          if (showBasmalah) ...[
            const SizedBox(height: 6),
            Text(
              _basmalahText,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: AppTypography.quranAyah(
                color: palette.text,
                fontSize: (fontSize * 0.9).clamp(18.0, 28.0).toDouble(),
                height: 1.85,
              ),
            ),
            const SizedBox(height: 4),
          ] else
            const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _SurahBannerPainter extends CustomPainter {
  final Color ornamentColor;
  final Color fillColor;
  final Color accentColor;

  _SurahBannerPainter({
    required this.ornamentColor,
    required this.fillColor,
    required this.accentColor,
  });

  Path _buildCartouchePath(Rect rect, double tipInset) {
    final cy = rect.center.dy;
    final path = Path()
      ..moveTo(rect.left + tipInset, rect.top)
      ..lineTo(rect.right - tipInset, rect.top)
      ..quadraticBezierTo(
        rect.right - tipInset * 0.55,
        cy - rect.height * 0.34,
        rect.right,
        cy,
      )
      ..quadraticBezierTo(
        rect.right - tipInset * 0.55,
        cy + rect.height * 0.34,
        rect.right - tipInset,
        rect.bottom,
      )
      ..lineTo(rect.left + tipInset, rect.bottom)
      ..quadraticBezierTo(
        rect.left + tipInset * 0.55,
        cy + rect.height * 0.34,
        rect.left,
        cy,
      )
      ..quadraticBezierTo(
        rect.left + tipInset * 0.55,
        cy - rect.height * 0.34,
        rect.left + tipInset,
        rect.top,
      )
      ..close();
    return path;
  }

  void _drawRosette(Canvas canvas, Offset center, double radius) {
    final outer = Path();
    const points = 8;
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? radius : radius * 0.45;
      final angle = (i / (points * 2)) * 2 * math.pi - math.pi / 2;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        outer.moveTo(x, y);
      } else {
        outer.lineTo(x, y);
      }
    }
    outer.close();

    canvas.drawPath(
      outer,
      Paint()
        ..color = ornamentColor.withValues(alpha: 0.24)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      outer,
      Paint()
        ..color = ornamentColor.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
    canvas.drawCircle(
      center,
      radius * 0.22,
      Paint()..color = accentColor.withValues(alpha: 0.85),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final outerRect = Rect.fromLTWH(1, 2, size.width - 2, size.height - 4);
    final innerRect = Rect.fromLTWH(5.5, 6, size.width - 11, size.height - 12);

    final outerPath = _buildCartouchePath(outerRect, 20);
    final innerPath = _buildCartouchePath(innerRect, 16);

    // Subtle cartouche fill
    canvas.drawPath(
      outerPath,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );

    // Emerald side washes
    final sideWashPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(26, size.height / 2), 14, sideWashPaint);
    canvas.drawCircle(
      Offset(size.width - 26, size.height / 2),
      14,
      sideWashPaint,
    );

    // Outer & inner geometric gold borders
    canvas.drawPath(
      outerPath,
      Paint()
        ..color = ornamentColor.withValues(alpha: 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35,
    );
    canvas.drawPath(
      innerPath,
      Paint()
        ..color = ornamentColor.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85,
    );

    // Top & bottom center filigree ticks
    final midX = size.width / 2;
    final tickPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(midX, outerRect.top), 2.1, tickPaint);
    canvas.drawCircle(Offset(midX, outerRect.bottom), 2.1, tickPaint);

    // Side diamond rosettes
    _drawRosette(canvas, Offset(25, size.height / 2), 8.2);
    _drawRosette(canvas, Offset(size.width - 25, size.height / 2), 8.2);

    // Tiny flanking gold dots
    final dotPaint = Paint()..color = ornamentColor.withValues(alpha: 0.75);
    canvas.drawCircle(Offset(41, size.height / 2), 1.6, dotPaint);
    canvas.drawCircle(Offset(size.width - 41, size.height / 2), 1.6, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _SurahBannerPainter oldDelegate) {
    return oldDelegate.ornamentColor != ornamentColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.accentColor != accentColor;
  }
}
