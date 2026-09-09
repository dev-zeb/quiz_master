import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_durations.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';

class AppHubBackground extends StatefulWidget {
  final Widget child;

  const AppHubBackground({super.key, required this.child});

  @override
  State<AppHubBackground> createState() => _AppHubBackgroundState();
}

class _AppHubBackgroundState extends State<AppHubBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.hubBackgroundCycle,
    );

    unawaited(_controller.repeat());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appColors = context.appColors;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          return CustomPaint(
            painter: _HubBackgroundPainter(
              progress: _controller.value,
              isDark: isDark,
              gradientColors: appColors.hubGradient,
              blueGlow: appColors.ambientBlue,
              pinkGlow: appColors.ambientPink,
              gridColor: appColors.backgroundGrid,
            ),
            child: child,
          );
        },
      ),
    );
  }
}

class AppSkillTreeBackground extends StatefulWidget {
  final Widget child;

  const AppSkillTreeBackground({super.key, required this.child});

  @override
  State<AppSkillTreeBackground> createState() {
    return _AppSkillTreeBackgroundState();
  }
}

class _AppSkillTreeBackgroundState extends State<AppSkillTreeBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.roadmapBackgroundCycle,
    );

    unawaited(_controller.repeat());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appColors = context.appColors;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          return CustomPaint(
            painter: _SkillTreeBackgroundPainter(
              progress: _controller.value,
              isDark: isDark,
              gradientColors: appColors.detailGradient,
              glowColor: appColors.ambientBlue,
              particleColor: appColors.backgroundGrid,
            ),
            child: child,
          );
        },
      ),
    );
  }
}

class _HubBackgroundPainter extends CustomPainter {
  static const double _gridGap = 38;
  static const double _darkGridAlpha = 0.035;
  static const double _lightGridAlpha = 0.055;
  static const double _darkGlowAlpha = 0.12;
  static const double _lightGlowAlpha = 0.10;

  final double progress;
  final bool isDark;
  final List<Color> gradientColors;
  final Color blueGlow;
  final Color pinkGlow;
  final Color gridColor;

  const _HubBackgroundPainter({
    required this.progress,
    required this.isDark,
    required this.gradientColors,
    required this.blueGlow,
    required this.pinkGlow,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ).createShader(rect),
    );

    _drawAmbientGlows(canvas, size);
    _drawGrid(canvas, size);
  }

  void _drawAmbientGlows(Canvas canvas, Size size) {
    final glows =
        <({double x, double y, Color color, double radius, double phase})>[
          (x: 0.15, y: 0.12, color: blueGlow, radius: 0.22, phase: 0),
          (x: 0.80, y: 0.18, color: pinkGlow, radius: 0.18, phase: 0.16),
          (x: 0.30, y: 0.42, color: blueGlow, radius: 0.13, phase: 0.31),
          (x: 0.86, y: 0.52, color: pinkGlow, radius: 0.14, phase: 0.47),
          (x: 0.16, y: 0.72, color: pinkGlow, radius: 0.16, phase: 0.63),
          (x: 0.64, y: 0.84, color: blueGlow, radius: 0.17, phase: 0.81),
        ];

    for (final glow in glows) {
      final wave = progress * math.pi * 2 + glow.phase * math.pi * 2;

      final center = Offset(
        size.width * (glow.x + math.sin(wave) * 0.022),
        size.height * (glow.y + math.cos(wave) * 0.022),
      );

      final radius = size.width * glow.radius;

      final paint = Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            glow.color.withValues(
              alpha: isDark ? _darkGlowAlpha : _lightGlowAlpha,
            ),
            glow.color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));

      canvas.drawCircle(center, radius, paint);
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = gridColor.withValues(
        alpha: isDark ? _darkGridAlpha : _lightGridAlpha,
      )
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += _gridGap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y < size.height; y += _gridGap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HubBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isDark != isDark ||
        oldDelegate.gradientColors != gradientColors ||
        oldDelegate.blueGlow != blueGlow ||
        oldDelegate.pinkGlow != pinkGlow ||
        oldDelegate.gridColor != gridColor;
  }
}

class _SkillTreeBackgroundPainter extends CustomPainter {
  final double progress;
  final bool isDark;
  final List<Color> gradientColors;
  final Color glowColor;
  final Color particleColor;

  const _SkillTreeBackgroundPainter({
    required this.progress,
    required this.isDark,
    required this.gradientColors,
    required this.glowColor,
    required this.particleColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ).createShader(rect),
    );

    final glowCenter = Offset(size.width * 0.18, size.height * 0.12);

    final glowRadius = size.width * 0.46;

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          glowColor.withValues(alpha: isDark ? 0.13 : 0.09),
          glowColor.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius));

    canvas.drawCircle(glowCenter, glowRadius, glowPaint);

    final particlePaint = Paint()
      ..color = particleColor.withValues(alpha: isDark ? 0.10 : 0.09);

    for (var i = 0; i < 26; i++) {
      final x = (i * 73.0) % size.width;
      final drift = ((progress + i * 0.071) % 1) * size.height;
      final y = (drift + i * 37.0) % size.height;
      final radius = 0.8 + (i % 3) * 0.45;

      canvas.drawCircle(Offset(x, y), radius, particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SkillTreeBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isDark != isDark ||
        oldDelegate.gradientColors != gradientColors ||
        oldDelegate.glowColor != glowColor ||
        oldDelegate.particleColor != particleColor;
  }
}
