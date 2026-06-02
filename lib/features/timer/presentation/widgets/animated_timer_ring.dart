import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/session.dart';

class AnimatedTimerRing extends StatelessWidget {
  final int remainingSeconds;
  final int totalSeconds;
  final bool isRunning;
  final SessionType sessionType;

  const AnimatedTimerRing({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.isRunning,
    required this.sessionType,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalSeconds > 0 ? remainingSeconds / totalSeconds : 1.0;
    final size = MediaQuery.of(context).size.width * 0.7;
    final color = _getSessionTypeColor(sessionType);

    const ringStrokeWidth = 20.0;

    // The progress ring. When running we add a subtle shimmer; otherwise it's
    // drawn statically so it always shows the full ring without any wobble.
    Widget progressRing = CustomPaint(
      size: Size(size, size),
      painter: _RingPainter(
        progress: progress.clamp(0.0, 1.0),
        color: color,
        strokeWidth: ringStrokeWidth,
        useGradient: true,
      ),
    );

    if (isRunning) {
      progressRing = progressRing
          .animate(onPlay: (controller) => controller.repeat())
          .shimmer(
            duration: 2000.ms,
            color: Colors.white.withValues(alpha: 0.3),
          );
    }

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background track (full circle, faint).
          CustomPaint(
            size: Size(size, size),
            painter: _RingPainter(
              progress: 1.0,
              color: color.withValues(alpha: 0.12),
              strokeWidth: ringStrokeWidth,
            ),
          ),

          // Progress arc.
          progressRing,

          // Pulsing radial-gradient fill when running - sized to fill the
          // inside of the ring so the glow spans the whole circle.
          if (isRunning)
            Container(
              width: size - ringStrokeWidth,
              height: size - ringStrokeWidth,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    color.withValues(alpha: 0.28),
                    color.withValues(alpha: 0.10),
                    color.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.6, 1.0],
                ),
              ),
            )
                .animate(
                  onPlay: (controller) => controller.repeat(reverse: true),
                )
                .scale(
                  begin: const Offset(0.95, 0.95),
                  end: const Offset(1.0, 1.0),
                  duration: 1500.ms,
                  curve: Curves.easeInOut,
                ),

          // Center icon.
          Icon(
            _getSessionTypeIcon(sessionType),
            size: 80,
            color: color.withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }

  Color _getSessionTypeColor(SessionType type) {
    switch (type) {
      case SessionType.focus:
        return AppColors.focusColor;
      case SessionType.shortBreak:
        return AppColors.shortBreakColor;
      case SessionType.longBreak:
        return AppColors.longBreakColor;
    }
  }

  IconData _getSessionTypeIcon(SessionType type) {
    switch (type) {
      case SessionType.focus:
        return Icons.psychology_outlined;
      case SessionType.shortBreak:
        return Icons.coffee_outlined;
      case SessionType.longBreak:
        return Icons.spa_outlined;
    }
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  /// When true, the stroke is painted with a sweep gradient running along the
  /// whole arc (so the gradient effect covers the entire visible ring).
  final bool useGradient;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
    this.useGradient = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    const startAngle = -pi / 2;
    final sweepAngle = 2 * pi * progress;

    final paint = Paint()
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (useGradient) {
      // Sweep gradient that spans exactly the drawn arc, so the gradient is
      // always distributed across the full length of the visible ring.
      paint.shader = SweepGradient(
        startAngle: 0,
        endAngle: progress >= 1.0 ? 2 * pi : sweepAngle,
        colors: [
          color.withValues(alpha: 0.55),
          color,
          Color.lerp(color, Colors.white, 0.35) ?? color,
        ],
        stops: const [0.0, 0.5, 1.0],
        transform: const GradientRotation(-pi / 2),
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    } else {
      paint.color = color;
    }

    // A full ring is drawn as a complete circle so the round stroke cap doesn't
    // leave a visible gap; partial progress uses an arc from the top.
    if (progress >= 1.0) {
      canvas.drawCircle(center, radius, paint);
      return;
    }

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.useGradient != useGradient ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
