import 'package:flutter/material.dart';
import '../../core/app_design.dart';
import '../../core/typography.dart';
import '../../models/session.dart';
import '../../utils/duration_formatter.dart';
import '../../widgets/hero_card.dart';
import '../../widgets/animated_button.dart'; // تم استبدال subtle_button

class SessionSummaryScreen extends StatelessWidget {
  final Session session;
  const SessionSummaryScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppDesign.bgDeep,
      appBar: AppBar(
        title: Text('تم إنهاء الجلسة', style: AppTypography.arabicTitle(color: AppDesign.gold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDesign.space24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_rounded, size: 80, color: AppDesign.success),
              const SizedBox(height: AppDesign.space24),
              HeroCard(
                child: Column(
                  children: [
                    _summaryRow('مدة الجلسة', DurationFormatter.format(Duration(seconds: session.durationSeconds))),
                    const Divider(color: AppDesign.glassBorder),
                    _summaryRow('عدد الصفحات', '${session.pagesCount}'),
                    const Divider(color: AppDesign.glassBorder),
                    _summaryRow('عدد الأجزاء', session.jozzCount.toStringAsFixed(2)),
                    const Divider(color: AppDesign.glassBorder),
                    _summaryRow('الوقت لكل جزء', '${session.minutesPerJozz.toStringAsFixed(1)} دقيقة'),
                    const Divider(color: AppDesign.glassBorder),
                    _summaryRow('عدد الأخطاء', '${session.mistakesCount}'),
                  ],
                ),
              ),
              const SizedBox(height: AppDesign.space32),
              AnimatedButton(
                backgroundColor: AppDesign.gold,
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                child: Text('العودة للرئيسية', style: AppTypography.arabicBody(color: AppDesign.bgDeep)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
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