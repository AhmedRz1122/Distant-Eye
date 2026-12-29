import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import '../theme/app_theme.dart';

class WindowDock extends StatefulWidget {
  const WindowDock({super.key});

  @override
  State<WindowDock> createState() => _WindowDockState();
}

class _WindowDockState extends State<WindowDock> {
  bool _maximized = false;
  ListenerId? _listenerId;

  Window? get _window => WindowManager.instance.getCurrent();

  @override
  void initState() {
    super.initState();
    _maximized = _window?.isMaximized ?? false;
    _listenerId = _window?.addListener(_onWindowEvent);
  }

  @override
  void dispose() {
    final listenerId = _listenerId;
    if (listenerId != null) {
      _window?.removeListener(listenerId);
    }
    super.dispose();
  }

  void _onWindowEvent(WindowEvent event) {
    if (event is WindowMaximizedEvent || event is WindowRestoredEvent) {
      final next = _window?.isMaximized ?? false;
      if (next != _maximized && mounted) {
        setState(() => _maximized = next);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: const BoxDecoration(
        color: Color(0xFF0B1020),
        border: Border(bottom: BorderSide(color: AppColors.stroke)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onPanStart: (_) => _window?.startDragging(),
              onDoubleTap: () {
                final window = _window;
                if (window == null) return;
                if (window.isMaximized) {
                  window.unmaximize();
                } else {
                  window.maximize();
                }
              },
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/icons/app_icon.png',
                      width: 18,
                      height: 18,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Distant Eye',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _CaptionButton(
            tooltip: 'Minimize',
            icon: Icons.remove,
            onPressed: () => _window?.minimize(),
          ),
          _CaptionButton(
            tooltip: _maximized ? 'Restore' : 'Maximize',
            icon: _maximized ? Icons.filter_none : Icons.crop_square,
            onPressed: () {
              final window = _window;
              if (window == null) return;
              if (window.isMaximized) {
                window.unmaximize();
              } else {
                window.maximize();
              }
            },
          ),
          _CaptionButton(
            tooltip: 'Close',
            icon: Icons.close,
            hoverColor: const Color(0xFFE81123),
            onPressed: () => _window?.close(),
          ),
        ],
      ),
    );
  }
}

class DesktopChrome extends StatelessWidget {
  const DesktopChrome({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DragToResizeArea(
      child: Material(
        color: AppColors.background,
        child: DefaultTextStyle(
          style: const TextStyle(
            color: AppColors.text,
            fontFamily: 'Segoe UI',
            decoration: TextDecoration.none,
          ),
          child: Column(
            children: [
              const WindowDock(),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _CaptionButton extends StatefulWidget {
  const _CaptionButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.hoverColor,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final Color? hoverColor;

  @override
  State<_CaptionButton> createState() => _CaptionButtonState();
}

class _CaptionButtonState extends State<_CaptionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final hover = widget.hoverColor ?? AppColors.surfaceHigh;
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 80),
            width: 46,
            height: 40,
            color: _hovered ? hover : Colors.transparent,
            alignment: Alignment.center,
            child: Icon(
              widget.icon,
              size: 14,
              color: _hovered && widget.hoverColor != null
                  ? Colors.white
                  : AppColors.text,
            ),
          ),
        ),
      ),
    );
  }
}
