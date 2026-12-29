import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';

class AnimatedEye extends StatefulWidget {
  const AnimatedEye({
    super.key,
    this.size = 180,
    this.lookFar = false,
  });

  final double size;
  final bool lookFar;

  @override
  State<AnimatedEye> createState() => _AnimatedEyeState();
}

class _AnimatedEyeState extends State<AnimatedEye>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          size: Size.square(widget.size),
          painter: _EyePainter(
            t: _controller.value,
            lookFar: widget.lookFar,
          ),
        );
      },
    );
  }
}

class _EyePainter extends CustomPainter {
  _EyePainter({required this.t, required this.lookFar});

  final double t;
  final bool lookFar;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final blink = _blinkAmount(t);
    final eyeHeight = size.height * 0.34 * (1 - blink);
    final eyeWidth = size.width * 0.78;

    final glow = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);
    canvas.drawCircle(center, size.width * 0.38, glow);

    final outline = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final fill = Paint()..color = const Color(0xFF102033);
    final eyeRect = Rect.fromCenter(
      center: center,
      width: eyeWidth,
      height: math.max(eyeHeight, 4),
    );
    canvas.drawOval(eyeRect, fill);
    canvas.drawOval(eyeRect, outline);

    if (blink < 0.85) {
      final irisRadius = size.width * (lookFar ? 0.11 : 0.15);
      final pupilShift = lookFar ? 0.0 : math.sin(t * math.pi * 2) * 8;
      final irisCenter = center.translate(pupilShift, 0);
      canvas.drawCircle(
        irisCenter,
        irisRadius,
        Paint()..color = AppColors.accent,
      );
      canvas.drawCircle(
        irisCenter,
        irisRadius * 0.45,
        Paint()..color = const Color(0xFF04151A),
      );
      canvas.drawCircle(
        irisCenter.translate(-irisRadius * 0.28, -irisRadius * 0.28),
        irisRadius * 0.16,
        Paint()..color = const Color(0xCCFFFFFF),
      );
    }
  }

  double _blinkAmount(double t) {
    if (t > 0.90 && t < 0.98) {
      final local = (t - 0.90) / 0.08;
      return local < 0.5 ? local * 2 : (1 - local) * 2;
    }
    return 0;
  }

  @override
  bool shouldRepaint(covariant _EyePainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.lookFar != lookFar;
}
