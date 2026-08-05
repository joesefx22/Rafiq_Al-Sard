import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';
import '../../models/session.dart';
import '../../repositories/session_repository.dart';
import '../../repositories/quran_repository.dart';
import '../../utils/duration_formatter.dart';
import '../../widgets/premium_card.dart';

class SessionDetailsScreen extends ConsumerStatefulWidget {
  final Session session;

  const SessionDetailsScreen({super.key, required this.session});

  @override
  ConsumerState<SessionDetailsScreen> createState() => _SessionDetailsScreenState();
}

class _SessionDetailsScreenState extends ConsumerState<SessionDetailsScreen> {
  final SessionRepository _sessionRepo = SessionRepository();
  final QuranRepository _quranRepo = QuranRepository();
  List<String> mistakesText = [];

  @override
  void initState() {
    super.initState();
    _loadMistakes();
  }

  Future<void> _loadMistakes() async {
    final ids = await _sessionRepo.getSessionMistakes(widget.session.id!);
    List<String> texts = [];
    for (final id in ids) {
      final ayah = await _quranRepo.getAyah(id);
      if (ayah != null) {
        texts.add('${ayah.soraName} - ${ayah.ayaNo}: ${ayah.ayaText}');
      }
    }
    setState(() => mistakesText = texts);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(
        title: Text('تفاصيل الجلسة ${widget.session.id}', style: AppTypography.arabicTitle()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            PremiumCard(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  _infoRow('المدة', DurationFormatter.format(Duration(seconds: widget.session.durationSeconds))),
                  const Divider(color: AppColors.glassBorder),
                  _infoRow('الصفحات', '${widget.session.startPage} → ${widget.session.endPage}'),
                  const Divider(color: AppColors.glassBorder),
                  _infoRow('عدد الصفحات', '${widget.session.pagesCount}'),
                  const Divider(color: AppColors.glassBorder),
                  _infoRow('عدد الأجزاء', widget.session.jozzCount.toStringAsFixed(2)),
                  const Divider(color: AppColors.glassBorder),
                  _infoRow('الوقت لكل جزء', '${widget.session.minutesPerJozz.toStringAsFixed(1)} دقيقة'),
                  const Divider(color: AppColors.glassBorder),
                  _infoRow('عدد الأخطاء', '${widget.session.mistakesCount}'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('الأخطاء المسجلة:', style: AppTypography.arabicTitle(color: AppColors.singleMistakeFg)),
            const SizedBox(height: 12),
            ...mistakesText.map((text) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.glassBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Text(text, textAlign: TextAlign.right, style: AppTypography.quranAyah().copyWith(fontSize: 18, height: 1.6)),
            )),
            if (mistakesText.isEmpty) Text('لا توجد أخطاء في هذه الجلسة', style: AppTypography.caption()),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(value, style: AppTypography.arabicBody()),
          Text(label, style: AppTypography.caption()),
        ],
      ),
    );
  }
}