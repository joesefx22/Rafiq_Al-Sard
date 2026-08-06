import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../models/ayah.dart';
import '../core/app_design.dart';
import '../core/typography.dart';

class MushafPage extends StatelessWidget {
  final List<Ayah> pageAyat;
  final Map<int, int> mistakeCounts;
  final Map<int, bool> hasNoteMap;
  final Function(Ayah) onAyahTap;

  const MushafPage({
    super.key,
    required this.pageAyat,
    required this.mistakeCounts,
    required this.hasNoteMap,
    required this.onAyahTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF8EE),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppDesign.gold.withOpacity(0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppDesign.gold.withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Text.rich(
            TextSpan(
              children: pageAyat.map((ayah) {
                final errors = mistakeCounts[ayah.id] ?? 0;
                Color? bgColor;
                if (errors == 1) bgColor = AppDesign.dangerBg;
                else if (errors >= 2) bgColor = AppDesign.repeatedDangerBg;

                return TextSpan(
                  text: '${ayah.ayaText} ',
                  style: AppTypography.quranAyah().copyWith(
                    color: bgColor != null ? Colors.white : Colors.black87,
                    backgroundColor: bgColor,
                    height: 2.1,
                  ),
                  recognizer: TapGestureRecognizer()..onTap = () => onAyahTap(ayah),
                );
              }).toList(),
            ),
            textAlign: TextAlign.justify,
          ),
        ),
      ),
    );
  }
}