import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

class ExpiryRing extends StatelessWidget {
  const ExpiryRing({
    super.key,
    required this.daysLeft,
    this.size = 56,
    this.strokeWidth = 6,
    this.maxDays = 14,
  });

  final int daysLeft;
  final double size;
  final double strokeWidth;
  final int maxDays;

  static Color colorFor(int daysLeft) {
    if (daysLeft < 0) return AppColors.expired;
    if (daysLeft <= AppConstants.expiringSoonDays) return AppColors.expiringSoon;
    return AppColors.fresh;
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFor(daysLeft);
    final double progress =
        daysLeft < 0 ? 1.0 : (daysLeft / maxDays).clamp(0.05, 1.0).toDouble();
    final expired = daysLeft < 0;
    final showCaption = size >= 48;

    return Semantics(
      label: expired ? 'Expired' : '$daysLeft days left',
      child: SizedBox(
        width: size,
        height: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: progress),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => CustomPaint(
            painter: _RingPainter(
              progress: value,
              color: color,
              strokeWidth: strokeWidth,
            ),
            child: child,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  expired ? '!' : '$daysLeft',
                  style: TextStyle(
                    fontSize: size * 0.3,
                    fontWeight: FontWeight.bold,
                    color: color,
                    height: 1,
                  ),
                ),
                if (showCaption)
                  Text(
                    expired ? 'expired' : (daysLeft == 1 ? 'day' : 'days'),
                    style: TextStyle(fontSize: size * 0.14, color: color),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..color = color.withAlpha(40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.strokeWidth != strokeWidth;
}
