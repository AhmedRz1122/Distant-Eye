import 'package:material_ui/material_ui.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 42});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/icons/app_icon.png',
      width: size,
      height: size,
      filterQuality: FilterQuality.high,
    );
  }
}
