// mistake_tile.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/app_design.dart';
import '../core/typography.dart';
import '../models/mistake.dart';
import '../repositories/quran_repository.dart';
import 'premium_card.dart';

class MistakeTile extends ConsumerWidget {
  final Mistake mistake;
  final VoidCallback onTap;
  const MistakeTile({super.key, required this.mistake, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quranRepo = QuranRepository();
    return FutureBuilder<Map<String, String>>(
      future: _fetchDetails(quranRepo),
      builder: (context, snapshot) {
        final soraName = snapshot.data?['sora_name'] ?? '';
        final ayaText = snapshot.data?['aya_text'] ?? '';
        final ayaNo = snapshot.data?['aya_no'] ?? '';
        final bgColor = mistake.totalErrors == 1 ? AppDesign.dangerBg : (mistake.totalErrors >= 2 ? AppDesign.repeatedDangerBg : Colors.transparent);
        final borderColor = mistake.totalErrors == 1 ? AppDesign.danger : AppDesign.repeatedDanger;

        return GestureDetector(
          onTap: onTap,
          child: PremiumCard(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            padding: const EdgeInsets.all(12),
            borderRadius: BorderRadius.circular(14),
            borderColor: mistake.totalErrors > 0 ? borderColor.withOpacity(0.4) : null,
            child: Stack(
              children: [
                if (bgColor != Colors.transparent)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (soraName.isNotEmpty)
                            Text('$soraName • $ayaNo', style: AppTypography.caption(color: AppDesign.textSecondary)),
                          const SizedBox(height: 6),
                          Text(ayaText, textAlign: TextAlign.right, maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: AppTypography.quranAyah(color: AppDesign.textPrimary).copyWith(fontSize: 20, height: 1.6)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: mistake.totalErrors == 1 ? AppDesign.dangerBg : AppDesign.repeatedDangerBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: mistake.totalErrors == 1 ? AppDesign.danger : AppDesign.repeatedDanger),
                      ),
                      child: Text('${mistake.totalErrors}',
                          style: AppTypography.caption(color: mistake.totalErrors == 1 ? AppDesign.danger : AppDesign.repeatedDanger)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<Map<String, String>> _fetchDetails(QuranRepository repo) async {
    final ayah = await repo.getAyah(mistake.ayahId);
    if (ayah != null) return {'sora_name': ayah.soraName, 'aya_text': ayah.ayaText, 'aya_no': ayah.ayaNo.toString()};
    return {};
  }
}