import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';
import 'package:quiz_master/features/topic/domain/entities/chapter.dart';

class ChapterNodeWidget extends StatefulWidget {
  final Chapter chapter;
  final VoidCallback? onTap;

  const ChapterNodeWidget({super.key, required this.chapter, this.onTap});

  @override
  State<ChapterNodeWidget> createState() => _ChapterNodeWidgetState();
}

class _ChapterNodeWidgetState extends State<ChapterNodeWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ringController;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant ChapterNodeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chapter.status != widget.chapter.status) {
      _syncAnimation();
    }
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  void _syncAnimation() {
    if (widget.chapter.status == ChapterStatus.inProgress ||
        widget.chapter.status == ChapterStatus.notStarted) {
      _ringController.repeat();
    } else {
      _ringController.stop();
      _ringController.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.chapter.status;
    final isLocked = status == ChapterStatus.locked;

    return RepaintBoundary(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1,
          duration: const Duration(milliseconds: 120),
          child: Opacity(
            opacity: isLocked ? 0.48 : 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SkillOrb(
                  status: status,
                  ringAnimation: _ringController,
                  pulseAnimation: _ringController,
                ),
                const SizedBox(height: 9),
                SizedBox(
                  width: 132,
                  child: Text(
                    widget.chapter.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                      color: isLocked
                          ? context.appColors.mutedText
                          : context.appColors.onDecorative,
                    ),
                  ),
                ),
                if (widget.chapter.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  SizedBox(
                    width: 132,
                    child: Text(
                      widget.chapter.subtitle,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.15,
                        color: isLocked
                            ? context.appColors.roadmapLockedIcon
                            : context.appColors.onDecorativeMuted,
                      ),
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

class _SkillOrb extends StatelessWidget {
  final ChapterStatus status;
  final Animation<double> ringAnimation;
  final Animation<double> pulseAnimation;

  const _SkillOrb({
    required this.status,
    required this.ringAnimation,
    required this.pulseAnimation,
  });

  @override
  Widget build(BuildContext context) {
    final palette = _NodePalette.fromStatus(status, context.appColors);
    final isCompleted = status == ChapterStatus.completed;
    final isInProgress = status == ChapterStatus.inProgress;
    final isAvailable = status == ChapterStatus.notStarted;

    return SizedBox(
      width: 86,
      height: 86,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isAvailable)
            AnimatedBuilder(
              animation: pulseAnimation,
              builder: (context, _) {
                final pulse =
                    0.5 + math.sin(pulseAnimation.value * math.pi * 2) * 0.5;
                return Container(
                  width: 72 + pulse * 8,
                  height: 72 + pulse * 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.glow.withValues(alpha: 0.08 + pulse * 0.08),
                    boxShadow: [
                      BoxShadow(
                        color: palette.glow.withValues(
                          alpha: 0.22 + pulse * 0.1,
                        ),
                        blurRadius: 18 + pulse * 12,
                        spreadRadius: pulse * 2,
                      ),
                    ],
                  ),
                );
              },
            ),
          if (isInProgress)
            AnimatedBuilder(
              animation: ringAnimation,
              builder: (context, _) {
                return CustomPaint(
                  size: const Size.square(84),
                  painter: _ProgressRingPainter(
                    progress: ringAnimation.value,
                    trackColor: context.appColors.decorativeBorder,
                    warning: context.appColors.warning,
                    accent: context.appColors.accentPink,
                  ),
                );
              },
            )
          else
            CustomPaint(
              size: const Size.square(84),
              painter: _StaticRingPainter(
                color: palette.border,
                isCompleted: isCompleted,
              ),
            ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [palette.top, palette.bottom],
              ),
              border: Border.all(
                color: palette.border.withValues(alpha: 0.95),
                width: isCompleted ? 3 : 2,
              ),
              boxShadow: [
                if (isCompleted)
                  BoxShadow(
                    color: context.appColors.warning.withValues(alpha: 0.32),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
              ],
            ),
            child: Icon(
              _iconForStatus(status),
              color: palette.icon,
              size: isCompleted ? 32 : 29,
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconForStatus(ChapterStatus status) {
    return switch (status) {
      ChapterStatus.locked => Icons.lock_outline_rounded,
      ChapterStatus.notStarted => Icons.play_arrow_rounded,
      ChapterStatus.inProgress => Icons.bolt_rounded,
      ChapterStatus.completed => Icons.check_rounded,
    };
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color warning;
  final Color accent;

  _ProgressRingPainter({
    required this.progress,
    required this.trackColor,
    required this.warning,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = size.shortestSide / 2 - 5;

    final track = Paint()
      ..color = trackColor
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);

    final startAngle = -math.pi / 2 + progress * math.pi * 2;
    final sweepAngle = math.pi * 1.35;
    final ring = Paint()
      ..shader = SweepGradient(
        colors: <Color>[
          warning.withValues(alpha: 0),
          warning,
          accent,
          warning.withValues(alpha: 0),
        ],
      ).createShader(rect)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      ring,
    );
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.warning != warning ||
        oldDelegate.accent != accent;
  }
}

class _StaticRingPainter extends CustomPainter {
  final Color color;
  final bool isCompleted;

  _StaticRingPainter({required this.color, required this.isCompleted});

  @override
  void paint(Canvas canvas, Size size) {
    final center = (Offset.zero & size).center;
    final paint = Paint()
      ..color = color.withValues(alpha: isCompleted ? 0.85 : 0.22)
      ..strokeWidth = isCompleted ? 5 : 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, size.shortestSide / 2 - 5, paint);
  }

  @override
  bool shouldRepaint(covariant _StaticRingPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.isCompleted != isCompleted;
  }
}

class _NodePalette {
  final Color top;
  final Color bottom;
  final Color border;
  final Color icon;
  final Color glow;

  const _NodePalette({
    required this.top,
    required this.bottom,
    required this.border,
    required this.icon,
    required this.glow,
  });

  factory _NodePalette.fromStatus(
    ChapterStatus status,
    AppSemanticColors colors,
  ) {
    return switch (status) {
      ChapterStatus.locked => _NodePalette(
        top: colors.roadmapLockedTop,
        bottom: colors.roadmapLockedBottom,
        border: colors.roadmapLockedBorder,
        icon: colors.roadmapLockedIcon,
        glow: colors.roadmapLockedBorder,
      ),
      ChapterStatus.notStarted => _NodePalette(
        top: colors.roadmapCurrentTop,
        bottom: colors.roadmapCurrentBottom,
        border: colors.info,
        icon: colors.onDecorative,
        glow: colors.info,
      ),
      ChapterStatus.inProgress => _NodePalette(
        top: colors.roadmapQuizTop,
        bottom: colors.roadmapQuizBottom,
        border: colors.warning,
        icon: colors.onDecorative,
        glow: colors.warning,
      ),
      ChapterStatus.completed => _NodePalette(
        top: colors.roadmapCompletedTop,
        bottom: colors.roadmapCompletedBottom,
        border: colors.roadmapCompletedBorder,
        icon: colors.roadmapCompletedIcon,
        glow: colors.warning,
      ),
    };
  }
}
