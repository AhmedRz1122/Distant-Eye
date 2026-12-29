import 'package:flutter/widgets.dart';
import 'package:lottie/lottie.dart';

import 'animated_eye.dart';

class LottieStage extends StatelessWidget {
  const LottieStage({
    super.key,
    required this.asset,
    this.size = 180,
    this.fallbackLookFar = false,
  });

  final String asset;
  final double size;
  final bool fallbackLookFar;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Lottie.asset(
        asset,
        fit: BoxFit.contain,
        repeat: true,
        errorBuilder: (context, error, stackTrace) {
          return AnimatedEye(size: size, lookFar: fallbackLookFar);
        },
      ),
    );
  }
}
