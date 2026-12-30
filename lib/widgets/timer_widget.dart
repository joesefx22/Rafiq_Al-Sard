import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/app_design.dart';
import '../core/typography.dart';
import '../providers/session_provider.dart';
import '../utils/duration_formatter.dart';

class TimerWidget extends ConsumerWidget {
  const TimerWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final elapsedSeconds = ref.watch(
      sessionProvider.select((s) => s.elapsedSeconds),
    );
    final isPaused = ref.watch(
      sessionProvider.select((s) => s.isPaused),
    );

    final accentColor = isPaused ? AppDesign.warning : AppDesign.gold;
    final bgColor = isPaused
        ? AppDesign.warning.withValues(alpha: 0.16)
        : AppDesign.surfaceLight.withValues(alpha: 0.72);
    final borderColor = isPaused
        ? AppDesign.warning.withValues(alpha: 0.65)
        : AppDesign.gold.withValues(alpha: 0.4);

    return Tooltip(
      message: isPaused ? 'اضغط للاستئناف' : 'اضغط للإيقاف المؤقت',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => ref.read(sessionProvider.notifier).togglePause(),
          child: AnimatedContainer(
            duration: AppDesign.fastDuration,
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  size: 16,
                  color: accentColor,
                ),
                const SizedBox(width: 4),
                Text(
                  DurationFormatter.format(Duration(seconds: elapsedSeconds)),
                  style: AppTypography.numberMedium(
                    color: accentColor,
                    fontSize: 15,
                  ).copyWith(
                    letterSpacing: 0.6,
                    height: 1.1,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (isPaused) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    decoration: BoxDecoration(
                      color: AppDesign.warning.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'متوقف',
                      style: AppTypography.caption(
                        color: AppDesign.warning,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ).copyWith(height: 1.1),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}