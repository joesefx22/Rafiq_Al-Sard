import 'package:flutter/material.dart';
import '../../core/colors.dart';
import '../../core/typography.dart';
import '../../models/session.dart';
import '../../utils/duration_formatter.dart';
import '../../widgets/animated_button.dart';
import '../../widgets/premium_card.dart';

class SessionSummaryScreen extends StatelessWidget {
  final Session session;

  const SessionSummaryScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      appBar: AppBar(
        title: Text('تم إنهاء الجلسة', style: AppTypography.arabicTitle()),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_rounded, size: 80, color: AppColors.success),
              const SizedBox(height: 24),
              PremiumCard(
                padding: const EdgeInsets.all(20),
                margin: EdgeInsets.zero,
                child: Column(
                  children: [
                    _summaryRow('مدة الجلسة', DurationFormatter.format(Duration(seconds: session.durationSeconds))),
                    const Divider(color: AppColors.glassBorder),
                    _summaryRow('عدد الصفحات', '${session.pagesCount}'),
                    const Divider(color: AppColors.glassBorder),
                    _summaryRow('عدد الأجزاء', session.jozzCount.toStringAsFixed(2)),
                    const Divider(color: AppColors.glassBorder),
                    _summaryRow('الوقت لكل جزء', '${session.minutesPerJozz.toStringAsFixed(1)} دقيقة'),
                    const Divider(color: AppColors.glassBorder),
                    _summaryRow('عدد الأخطاء', '${session.mistakesCount}'),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              AnimatedButton(
                backgroundColor: AppColors.primaryAccent,
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                child: Text('العودة للرئيسية', style: AppTypography.arabicBody(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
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