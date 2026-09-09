import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';

class SerpentineConnector extends StatelessWidget {
  final bool startFromLeft;
  final bool isCompleted;
  final bool isActive;
  final double height;

  const SerpentineConnector({
    super.key,
    required this.startFromLeft,
    required this.isCompleted,
    this.isActive = false,
    this.height = 96,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: TweenAnimationBuilder<double>(
        key: ValueKey('$startFromLeft-$isCompleted-$isActive'),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) {
          return RepaintBoundary(
            child: CustomPaint(
              painter: _ConnectorPainter(
                startFromLeft: startFromLeft,
                drawProgress: progress,
                isCompleted: isCompleted,
                isActive: isActive,
                baseColor: context.appColors.decorativeBorder,
                completedColors: <Color>[
                  context.colors.secondary,
                  context.colors.primary,
                ],
                activeColors: <Color>[
                  context.appColors.warning,
                  context.appColors.accentPink,
                ],
                lockedColors: <Color>[
                  context.appColors.roadmapConnectorLocked,
                  context.appColors.roadmapConnectorLockedEnd,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ConnectorPainter extends CustomPainter {
  final bool startFromLeft;
  final double drawProgress;
  final bool isCompleted;
  final bool isActive;
  final Color baseColor;
  final List<Color> completedColors;
  final List<Color> activeColors;
  final List<Color> lockedColors;

  const _ConnectorPainter({
    required this.startFromLeft,
    required this.drawProgress,
    required this.isCompleted,
    required this.isActive,
    required this.baseColor,
    required this.completedColors,
    required this.activeColors,
    required this.lockedColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildSmoothPath(size);
    final basePaint = Paint()
      ..color = baseColor
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, basePaint);

    final activeColor = isCompleted
        ? completedColors.first
        : isActive
        ? activeColors.first
        : lockedColors.first;
    final animatedPath = _extractPath(path, drawProgress);

    if (isCompleted || isActive) {
      canvas.drawPath(
        animatedPath,
        Paint()
          ..color = activeColor.withValues(alpha: 0.18)
          ..strokeWidth = 11
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
    }

    canvas.drawPath(
      animatedPath,
      Paint()
        ..shader = LinearGradient(
          colors: isCompleted
              ? completedColors
              : isActive
              ? activeColors
              : lockedColors,
        ).createShader(Offset.zero & size)
        ..strokeWidth = isCompleted || isActive ? 4 : 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  Path _buildSmoothPath(Size size) {
    const horizontalInset = 66.0;
    final startX = startFromLeft
        ? horizontalInset
        : size.width - horizontalInset;
    final endX = startFromLeft ? size.width - horizontalInset : horizontalInset;
    final direction = startFromLeft ? 1.0 : -1.0;

    return Path()
      ..moveTo(startX, 0)
      ..cubicTo(
        startX + direction * size.width * 0.18,
        size.height * 0.20,
        endX - direction * size.width * 0.18,
        size.height * 0.80,
        endX,
        size.height,
      );
  }

  Path _extractPath(Path path, double progress) {
    final result = Path();
    for (final metric in path.computeMetrics()) {
      result.addPath(
        metric.extractPath(0, metric.length * progress.clamp(0, 1)),
        Offset.zero,
      );
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant _ConnectorPainter oldDelegate) {
    return oldDelegate.startFromLeft != startFromLeft ||
        oldDelegate.drawProgress != drawProgress ||
        oldDelegate.isCompleted != isCompleted ||
        oldDelegate.isActive != isActive ||
        oldDelegate.baseColor != baseColor ||
        oldDelegate.completedColors != completedColors ||
        oldDelegate.activeColors != activeColors ||
        oldDelegate.lockedColors != lockedColors;
  }
}
