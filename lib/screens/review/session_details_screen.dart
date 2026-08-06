import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_design.dart';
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
      if (ayah != null) texts.add('${ayah.soraName} - ${ayah.ayaNo}: ${ayah.ayaText}');
    }
    setState(() => mistakesText = texts);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text('تفاصيل الجلسة ${widget.session.id}', style: AppTypography.arabicTitle(color: AppDesign.gold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDesign.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            PremiumCard(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  _infoRow('المدة', DurationFormatter.format(Duration(seconds: widget.session.durationSeconds))),
                  const Divider(color: AppDesign.glassBorder),
                  _infoRow('الصفحات', '${widget.session.startPage} → ${widget.session.endPage}'),
                  const Divider(color: AppDesign.glassBorder),
                  _infoRow('عدد الصفحات', '${widget.session.pagesCount}'),
                  const Divider(color: AppDesign.glassBorder),
                  _infoRow('عدد الأجزاء', widget.session.jozzCount.toStringAsFixed(2)),
                  const Divider(color: AppDesign.glassBorder),
                  _infoRow('الوقت لكل جزء', '${widget.session.minutesPerJozz.toStringAsFixed(1)} دقيقة'),
                  const Divider(color: AppDesign.glassBorder),
                  _infoRow('عدد الأخطاء', '${widget.session.mistakesCount}'),
                ],
              ),
            ),
            const SizedBox(height: AppDesign.space24),
            Text('الأخطاء المسجلة:', style: AppTypography.arabicTitle(color: AppDesign.danger)),
            const SizedBox(height: AppDesign.space12),
            ...mistakesText.map((text) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppDesign.surface,
                borderRadius: BorderRadius.circular(AppDesign.radius12),
                border: Border.all(color: AppDesign.glassBorder),
              ),
              child: Text(text, textAlign: TextAlign.right,
                  style: AppTypography.quranAyah(color: AppDesign.textPrimary).copyWith(fontSize: 18, height: 1.6)),
            )),
            if (mistakesText.isEmpty)
              Text('لا توجد أخطاء في هذه الجلسة', style: AppTypography.caption(color: AppDesign.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDesign.space12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(value, style: AppTypography.arabicBody(color: AppDesign.textPrimary)),
          Text(label, style: AppTypography.caption(color: AppDesign.textSecondary)),
        ],
      ),
    );
  }
}