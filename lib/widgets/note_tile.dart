import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/colors.dart';
import '../core/typography.dart';
import '../models/note.dart';
import '../repositories/quran_repository.dart';
import 'premium_card.dart';

class NoteTile extends ConsumerWidget {
  final Note note;
  final VoidCallback onTap;

  const NoteTile({
    super.key,
    required this.note,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quranRepo = QuranRepository();

    return FutureBuilder<String>(
      future: _fetchSoraName(quranRepo),
      builder: (context, snapshot) {
        final soraName = snapshot.data ?? '';

        return GestureDetector(
          onTap: onTap,
          child: PremiumCard(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            padding: const EdgeInsets.all(12),
            borderRadius: BorderRadius.circular(14),
            borderColor: AppColors.noteHighlightFg.withOpacity(0.3),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (soraName.isNotEmpty)
                        Text(
                          '$soraName • ${note.ayahId}',
                          style: AppTypography.caption(
                            color: AppColors.mutedText,
                          ),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        note.content,
                        textAlign: TextAlign.right,
                        style: AppTypography.arabicBody(
                          color: AppColors.warmWhite,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.arrow_forward_ios,
                    color: AppColors.mutedText, size: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<String> _fetchSoraName(QuranRepository repo) async {
    final ayah = await repo.getAyah(note.ayahId);
    return ayah?.soraName ?? '';
  }
}