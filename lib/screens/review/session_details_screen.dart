import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../models/ayah.dart';
import '../../models/session.dart';
import '../../repositories/session_repository.dart';
import '../../utils/duration_formatter.dart';
import '../../utils/quran_helpers.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/premium_card.dart';
import '../session/session_screen.dart';

class SessionDetailsScreen extends ConsumerStatefulWidget {
  final Session session;
  final Future<List<Ayah>> Function(int sessionId)? mistakesLoader;
  final SessionRepository? sessionRepository;

  const SessionDetailsScreen({
    super.key,
    required this.session,
    this.mistakesLoader,
    this.sessionRepository,
  });

  @override
  ConsumerState<SessionDetailsScreen> createState() =>
      _SessionDetailsScreenState();
}

class _SessionDetailsScreenState extends ConsumerState<SessionDetailsScreen> {
  late final SessionRepository _sessionRepo;
  List<Ayah> _mistakeAyat = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _sessionRepo = widget.sessionRepository ?? SessionRepository();
    _loadMistakes();
  }

  Future<void> _loadMistakes() async {
    final sessionId = widget.session.id;
    if (sessionId == null) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      return;
    }

    try {
      final ayat = widget.mistakesLoader != null
          ? await widget.mistakesLoader!(sessionId)
          : await _sessionRepo.getSessionMistakeAyat(sessionId);
      if (!mounted) return;
      setState(() {
        _mistakeAyat = ayat;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _confirmDeleteSession() async {
    final sessionId = widget.session.id;
    if (sessionId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppDesign.surface,
        title: Text(
          'حذف الجلسة',
          style: AppTypography.arabicTitle(
            color: AppDesign.danger,
            fontSize: 18,
          ),
        ),
        content: Text(
          'هل أنت متأكد من حذف هذه الجلسة؟',
          style: AppTypography.arabicBody(
            color: AppDesign.textPrimary,
            fontSize: 14.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'إلغاء',
              style: AppTypography.arabicBody(
                color: AppDesign.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppDesign.dangerBg,
              foregroundColor: AppDesign.danger,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'حذف',
              style: AppTypography.arabicBody(
                color: AppDesign.danger,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await _sessionRepo.deleteSession(sessionId);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    final hasMistakes = s.mistakesCount > 0;
    final mistakePillColor = hasMistakes ? AppDesign.danger : AppDesign.emerald;
    final mistakePillBg =
        hasMistakes ? AppDesign.dangerBg : AppDesign.emeraldBg;
    final mistakePillLabel = hasMistakes
        ? (s.mistakesCount == 1 ? 'خطأ واحد' : '${s.mistakesCount} أخطاء')
        : 'بلا أخطاء';

    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text(
          'تفاصيل الجلسة',
          style: AppTypography.arabicTitle(color: AppDesign.gold, fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (s.id != null)
            IconButton(
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppDesign.danger,
              ),
              tooltip: 'حذف الجلسة',
              onPressed: _confirmDeleteSession,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDesign.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HeroCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(AppDesign.space20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        size: 16,
                        color: AppDesign.gold,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          DurationFormatter.formatDateTime(s.startedAt),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.arabicBody(
                            color: AppDesign.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: mistakePillBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: mistakePillColor.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          mistakePillLabel,
                          style: AppTypography.caption(
                            color: mistakePillColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(color: AppDesign.glassBorder, height: 1),
                  const SizedBox(height: 6),
                  _infoRow(
                    'المدة',
                    DurationFormatter.format(
                      Duration(seconds: s.durationSeconds),
                    ),
                    valueColor: AppDesign.gold,
                  ),
                  const Divider(color: AppDesign.glassBorder, height: 1),
                  _infoRow('الصفحات', '${s.startPage} → ${s.endPage}'),
                  const Divider(color: AppDesign.glassBorder, height: 1),
                  _infoRow('عدد الصفحات', '${s.pagesCount}'),
                  const Divider(color: AppDesign.glassBorder, height: 1),
                  _infoRow('عدد الأجزاء', s.jozzCount.toStringAsFixed(2)),
                  const Divider(color: AppDesign.glassBorder, height: 1),
                  _infoRow(
                    'الوقت لكل جزء',
                    '${s.minutesPerJozz.toStringAsFixed(1)} دقيقة',
                  ),
                  const Divider(color: AppDesign.glassBorder, height: 1),
                  _infoRow(
                    'عدد الأخطاء',
                    '${s.mistakesCount}',
                    valueColor: mistakePillColor,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDesign.space24),
            Row(
              children: [
                Icon(
                  hasMistakes
                      ? Icons.error_outline_rounded
                      : Icons.verified_rounded,
                  color: mistakePillColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'الأخطاء المسجلة',
                  style: AppTypography.arabicSubtitle(
                    color: mistakePillColor,
                    fontSize: 17,
                  ),
                ),
                const Spacer(),
                if (!_isLoading && _mistakeAyat.isNotEmpty)
                  Text(
                    '${_mistakeAyat.length} مواضع',
                    style: AppTypography.caption(
                      color: AppDesign.textSecondary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppDesign.space12),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: CircularProgressIndicator(color: AppDesign.gold),
                ),
              )
            else if (_mistakeAyat.isEmpty)
              PremiumCard(
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(AppDesign.space20),
                borderColor: AppDesign.emerald.withValues(alpha: 0.3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.verified_outlined,
                      color: AppDesign.emerald,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'لا توجد أخطاء في هذه الجلسة',
                      style: AppTypography.arabicBody(
                        color: AppDesign.textSecondary,
                        fontSize: 14.5,
                      ),
                    ),
                  ],
                ),
              )
            else
              ..._mistakeAyat.map(_buildMistakeAyahCard),
            const SizedBox(height: AppDesign.space16),
          ],
        ),
      ),
    );
  }

  Widget _buildMistakeAyahCard(Ayah ayah) {
    final cleanAyah = QuranHelpers.cleanAyahText(ayah.ayaText);
    final ayahWithMarker =
        '$cleanAyah${QuranHelpers.formatAyahEndMarker(ayah.ayaNo)}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SessionScreen(initialPage: ayah.page),
              ),
            );
          },
          borderRadius: BorderRadius.circular(AppDesign.radius16),
          child: PremiumCard(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(AppDesign.space16),
            borderColor: AppDesign.danger.withValues(alpha: 0.35),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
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
                        QuranHelpers.formatSurahTitle(ayah.soraName),
                        style: AppTypography.caption(
                          color: AppDesign.gold,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppDesign.dangerBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppDesign.danger.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        'آية ${ayah.ayaNo}',
                        style: AppTypography.caption(
                          color: AppDesign.danger,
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
                        'ص ${ayah.page}',
                        style: AppTypography.caption(
                          color: AppDesign.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(color: AppDesign.glassBorder, height: 1),
                const SizedBox(height: 12),
                Text(
                  ayahWithMarker,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: AppTypography.quranAyah(
                    color: AppDesign.textPrimary,
                    fontSize: 20,
                    height: 1.9,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.caption(
              color: AppDesign.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.arabicBody(
                color: valueColor ?? AppDesign.textPrimary,
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
