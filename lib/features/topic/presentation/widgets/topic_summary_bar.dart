import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';
import 'package:quiz_master/features/topic/domain/entities/topic.dart';

class TopicSummaryBar extends StatelessWidget {
  final Topic topic;

  const TopicSummaryBar({super.key, required this.topic});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: context.appColors.surfaceRaised.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.appColors.decorativeBorder),
        ),
        child: Row(
          children: [
            _MiniCircularProgress(
              value: topic.progress,
              percentage: topic.progressPercentage,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${topic.completedCount}/${topic.chapters.length} chapters',
                    style: context.textTheme.titleSmall?.copyWith(
                      color: context.appColors.onDecorative,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    topic.currentChapter == null
                        ? 'Roadmap completed'
                        : 'Next: ${topic.currentChapter!.title}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.appColors.onDecorativeMuted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: context.appColors.warning.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${topic.estimatedHours}h',
                style: context.textTheme.labelMedium?.copyWith(
                  color: context.appColors.warning,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniCircularProgress extends StatelessWidget {
  final double value;
  final int percentage;

  const _MiniCircularProgress({required this.value, required this.percentage});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: CustomPaint(
        painter: _CircularProgressPainter(
          value: value,
          trackColor: context.appColors.decorativeBorder,
          progressColors: <Color>[
            context.colors.secondary,
            context.colors.primary,
            context.appColors.warning,
          ],
        ),
        child: Center(
          child: Text(
            '$percentage%',
            style: context.textTheme.labelSmall?.copyWith(
              color: context.appColors.onDecorative,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class _CircularProgressPainter extends CustomPainter {
  final double value;
  final Color trackColor;
  final List<Color> progressColors;

  const _CircularProgressPainter({
    required this.value,
    required this.trackColor,
    required this.progressColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 4;
    final track = Paint()
      ..color = trackColor
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;
    final progress = Paint()
      ..shader = SweepGradient(
        colors: progressColors,
      ).createShader(Offset.zero & size)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(center, radius, track);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * value.clamp(0, 1),
      false,
      progress,
    );
  }

  @override
  bool shouldRepaint(covariant _CircularProgressPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColors != progressColors;
  }
}
