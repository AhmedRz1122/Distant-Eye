import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLogo(size: 148),
              SizedBox(height: 22),
              Text(
                'Distant Eye',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  letterSpacing: -0.4,
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Look farther. Rest your eyes.',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.muted,
                  decoration: TextDecoration.none,
                ),
              ),
              SizedBox(height: 28),
              SizedBox(
                width: 168,
                child: ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(99)),
                  child: LinearProgressIndicator(
                    minHeight: 4,
                    backgroundColor: AppColors.surfaceHigh,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
