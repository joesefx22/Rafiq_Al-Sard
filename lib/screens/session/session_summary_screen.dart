import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../models/session.dart';
import '../../utils/duration_formatter.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/premium_card.dart';

class SessionSummaryScreen extends StatelessWidget {
  final Session session;
  const SessionSummaryScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    final isPerfect = session.mistakesCount == 0;
    final formattedDuration = DurationFormatter.format(
      Duration(seconds: session.durationSeconds),
    );

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppDesign.bgDeep,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDesign.space20,
              vertical: AppDesign.space24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppDesign.space12),

                // Celebration header
                HeroCard(
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDesign.space20,
                    vertical: AppDesign.space28,
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              (isPerfect ? AppDesign.emerald : AppDesign.gold)
                                  .withValues(alpha: 0.3),
                              Colors.transparent,
                            ],
                          ),
                          border: Border.all(
                            color: (isPerfect
                                    ? AppDesign.emerald
                                    : AppDesign.gold)
                                .withValues(alpha: 0.6),
                            width: 1.8,
                          ),
                        ),
                        child: Icon(
                          isPerfect
                              ? Icons.verified_rounded
                              : Icons.auto_awesome_rounded,
                          size: 44,
                          color: isPerfect ? AppDesign.emerald : AppDesign.gold,
                        ),
                      )
                          .animate()
                          .scale(
                            begin: const Offset(0.5, 0.5),
                            end: const Offset(1.0, 1.0),
                            duration: 500.ms,
                            curve: Curves.easeOutBack,
                          )
                          .fadeIn(duration: 350.ms),
                      const SizedBox(height: AppDesign.space16),
                      Text(
                        'تقبّل الله منك!',
                        style: AppTypography.arabicTitle(
                          color: AppDesign.gold,
                          fontSize: 26,
                        ),
                      )
                          .animate(delay: 120.ms)
                          .slideY(begin: 0.25, end: 0, duration: 350.ms)
                          .fadeIn(),
                      const SizedBox(height: 6),
                      Text(
                        'من صفحة ${AppTypography.toArabicDigits(session.startPage)} إلى صفحة ${AppTypography.toArabicDigits(session.endPage)}',
                        style: AppTypography.arabicBody(
                          color: AppDesign.textSecondary,
                          fontSize: 15,
                        ),
                      ).animate(delay: 200.ms).fadeIn(),
                      if (isPerfect) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppDesign.emeraldBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppDesign.emerald.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 17,
                                color: AppDesign.emerald,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'جلسة متقنة بلا أخطاء',
                                style: AppTypography.caption(
                                  color: AppDesign.emerald,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ).animate(delay: 260.ms).fadeIn().scale(
                              begin: const Offset(0.9, 0.9),
                              end: const Offset(1.0, 1.0),
                            ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: AppDesign.space20),

                // 2-column stat grid
                Row(
                  children: [
                    Expanded(
                      child: _statTile(
                        icon: Icons.timer_rounded,
                        label: 'مدة الجلسة',
                        value: formattedDuration,
                        color: AppDesign.gold,
                        isCompactNumber: true,
                      ).animate(delay: 180.ms).slideY(begin: 0.2, end: 0).fadeIn(),
                    ),
                    const SizedBox(width: AppDesign.space12),
                    Expanded(
                      child: _statTile(
                        icon: Icons.menu_book_rounded,
                        label: 'عدد الصفحات',
                        value: AppTypography.toArabicDigits(session.pagesCount),
                        color: AppDesign.softBlue,
                      ).animate(delay: 240.ms).slideY(begin: 0.2, end: 0).fadeIn(),
                    ),
                  ],
                ),
                const SizedBox(height: AppDesign.space12),
                Row(
                  children: [
                    Expanded(
                      child: _statTile(
                        icon: Icons.layers_rounded,
                        label: 'عدد الأجزاء',
                        value: session.jozzCount.toStringAsFixed(2),
                        color: AppDesign.emerald,
                      ).animate(delay: 300.ms).slideY(begin: 0.2, end: 0).fadeIn(),
                    ),
                    const SizedBox(width: AppDesign.space12),
                    Expanded(
                      child: _statTile(
                        icon: Icons.speed_rounded,
                        label: 'الوتيرة (د/جزء)',
                        value: session.minutesPerJozz.toStringAsFixed(1),
                        color: AppDesign.gold,
                      ).animate(delay: 360.ms).slideY(begin: 0.2, end: 0).fadeIn(),
                    ),
                  ],
                ),

                const SizedBox(height: AppDesign.space12),

                // Highlighted mistakes card
                PremiumCard(
                  margin: EdgeInsets.zero,
                  borderColor: (isPerfect ? AppDesign.emerald : AppDesign.danger)
                      .withValues(alpha: 0.42),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isPerfect
                              ? AppDesign.emeraldBg
                              : AppDesign.dangerBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          isPerfect
                              ? Icons.check_circle_rounded
                              : Icons.error_outline_rounded,
                          color: isPerfect ? AppDesign.emerald : AppDesign.danger,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'الأخطاء المسجلة',
                              style: AppTypography.caption(
                                color: AppDesign.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              isPerfect
                                  ? 'ممتاز! لم تُسجّل أي أخطاء'
                                  : 'تم حفظ المواضع للمراجعة في قسم الأخطاء',
                              style: AppTypography.caption(
                                color: isPerfect
                                    ? AppDesign.emerald
                                    : AppDesign.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        AppTypography.toArabicDigits(session.mistakesCount),
                        style: AppTypography.numberLarge(
                          color: isPerfect ? AppDesign.emerald : AppDesign.danger,
                          fontSize: 28,
                        ),
                      ),
                    ],
                  ),
                ).animate(delay: 420.ms).slideY(begin: 0.15, end: 0).fadeIn(),

                const SizedBox(height: AppDesign.space32),

                // Back to Home CTA
                AnimatedButton(
                  backgroundColor: AppDesign.gold,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  borderRadius: BorderRadius.circular(AppDesign.radius14),
                  onPressed: () =>
                      Navigator.popUntil(context, (route) => route.isFirst),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.home_rounded,
                        color: AppDesign.bgDeep,
                        size: 22,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'العودة للرئيسية',
                        style: AppTypography.arabicBody(
                          color: AppDesign.bgDeep,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ).animate(delay: 480.ms).fadeIn(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statTile({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    bool isCompactNumber = false,
  }) {
    return PremiumCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      borderColor: color.withValues(alpha: 0.28),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: AppTypography.numberLarge(
              color: AppDesign.textPrimary,
              fontSize: isCompactNumber ? 20 : 26,
            ).copyWith(
              fontFeatures:
                  isCompactNumber ? const [FontFeature.tabularFigures()] : null,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.caption(
              color: AppDesign.textSecondary,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}