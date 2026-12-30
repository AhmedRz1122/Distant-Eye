import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../di/injection.dart';
import '../models/open_app_window.dart';
import '../services/app_icon_service.dart';
import '../theme/app_theme.dart';

class OpenAppsPanel extends StatefulWidget {
  const OpenAppsPanel({
    super.key,
    required this.apps,
    required this.onOpen,
  });

  final List<OpenAppWindow> apps;
  final ValueChanged<OpenAppWindow> onOpen;

  @override
  State<OpenAppsPanel> createState() => _OpenAppsPanelState();
}

class _OpenAppsPanelState extends State<OpenAppsPanel> {
  final _icons = getIt<AppIconService>();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        child: SizedBox(
          height: 52,
          child: Row(
            children: [
              const Icon(Icons.desktop_windows_outlined, color: AppColors.accent, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: widget.apps.isEmpty
                    ? const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('No other open apps are visible right now.'),
                      )
                    : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.apps.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final app = widget.apps[index];
                          return _AppIconButton(
                            app: app,
                            icon: _icons.iconFor(app),
                            onTap: () => widget.onOpen(app),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppIconButton extends StatefulWidget {
  const _AppIconButton({
    required this.app,
    required this.icon,
    required this.onTap,
  });

  final OpenAppWindow app;
  final Uint8List? icon;
  final VoidCallback onTap;

  @override
  State<_AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<_AppIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    return Tooltip(
      message: app.displayName,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _hovered ? AppColors.surfaceHigh : const Color(0xFF0C1424),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: app.isForeground ? AppColors.accent : AppColors.stroke,
                width: app.isForeground ? 1.8 : 1,
              ),
              boxShadow: app.isForeground
                  ? [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.22),
                        blurRadius: 12,
                      ),
                    ]
                  : null,
            ),
            child: Opacity(
              opacity: app.isMinimized ? 0.55 : 1,
              child: widget.icon == null
                  ? const Icon(Icons.apps, color: AppColors.muted, size: 26)
                  : Image.memory(
                      widget.icon!,
                      width: 32,
                      height: 32,
                      filterQuality: FilterQuality.high,
                      gaplessPlayback: true,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
