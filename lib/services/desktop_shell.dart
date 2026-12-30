import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart' hide Image;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

class DesktopShell {
  Window? window;
  TrayIcon? trayIcon;
  VoidCallback? onShow;
  VoidCallback? onStartBreak;
  VoidCallback? onQuit;

  Future<void> init() async {
    if (!(Platform.isWindows || Platform.isLinux)) return;

    window = WindowManager.instance.getCurrent();
    if (window != null) {
      window!
        ..title = 'Distant Eye'
        ..titleBarStyle = TitleBarStyle.hidden;
      _fitWindowToWorkArea(window!);
      window!.show();
      window!.addListener((event) {
        if (event is WindowCloseRequestedEvent && event.request.isCancelable) {
          event.request.cancel();
          window?.hide();
        }
        if (event is WindowRestoredEvent) {
          _keepWindowOnScreen(window);
        }
      });
    }

    await _initTray();
    presentFrames();
  }

  /// Windows can keep the first Flutter frames off-screen until a size
  /// message arrives. A one-pixel resize forces that present so the splash
  /// and dashboard actually appear.
  void presentFrames() {
    final current = window;
    if (current == null) return;
    final size = current.size;
    current.setSize(Size(size.width + 1, size.height).toNative(), false);
    current.setSize(Size(size.width, size.height).toNative(), false);
  }

  Future<void> _initTray() async {
    try {
      trayIcon = TrayIcon.create();
      if (trayIcon == null) return;

      final icon = await _loadTrayIcon();
      if (icon != null) {
        trayIcon!.icon = icon;
      }
      trayIcon!.setTooltip('Distant Eye');

      final menu = Menu.create();
      if (menu != null) {
        menu.addItem(_menuItem('Show Distant Eye', () {
          showWindow();
          onShow?.call();
        }));
        menu.addItem(_menuItem('Start a verified break', () {
          showWindow();
          onStartBreak?.call();
        }));
        menu.addSeparator();
        menu.addItem(_menuItem('Quit', () {
          onQuit?.call();
        }));
        trayIcon!.setContextMenu(menu);
        trayIcon!.setContextMenuTrigger(ContextMenuTrigger.rightClicked);
      }

      trayIcon!.addListener((event) {
        if (event is TrayIconClickedEvent) {
          showWindow();
          onShow?.call();
        }
      });
      trayIcon!.setVisible(true);
    } catch (error) {
      debugPrint('Tray init failed: $error');
    }
  }

  MenuItem _menuItem(String label, VoidCallback onTap) {
    final item = MenuItem.createWithLabelAndType(label, MenuItemType.normal)!;
    item.addListener((event) {
      if (event is MenuItemClickedEvent) onTap();
    });
    return item;
  }

  Future<Image?> _loadTrayIcon() async {
    final bundled = ImageAsset.fromAsset('assets/icons/tray_icon.png');
    if (bundled != null) return bundled;

    try {
      final bytes = await rootBundle.load('assets/icons/tray_icon.png');
      final dir = await getTemporaryDirectory();
      final file = File(p.join(dir.path, 'distant_eye_tray.png'));
      await file.writeAsBytes(bytes.buffer.asUint8List());
      return Image.fromFile(file.path);
    } catch (_) {
      return null;
    }
  }

  void _fitWindowToWorkArea(Window current) {
    final work = _workArea();
    final width = math.min(1180.0, math.max(860.0, work.width - 32));
    final height = math.min(720.0, math.max(560.0, work.height - 16));
    current.minimumSize = Size(
      math.min(980.0, width),
      math.min(600.0, height),
    ).toNative();
    current.setSize(Size(width, height).toNative(), false);
    current.position = Offset(
      work.left + (work.width - width) / 2,
      work.top + (work.height - height) / 2,
    ).toNative();
  }

  void _keepWindowOnScreen(Window? current) {
    if (current == null || current.isMaximized || current.isFullScreen) return;
    final work = _workArea();
    final bounds = current.bounds.toRect();
    var width = math.min(bounds.width, work.width);
    var height = math.min(bounds.height, work.height);
    var left = bounds.left;
    var top = bounds.top;
    if (left < work.left) left = work.left;
    if (top < work.top) top = work.top;
    if (left + width > work.right) left = work.right - width;
    if (top + height > work.bottom) top = work.bottom - height;
    if (width != bounds.width || height != bounds.height) {
      current.setSize(Size(width, height).toNative(), false);
    }
    if (left != bounds.left || top != bounds.top) {
      current.position = Offset(left, top).toNative();
    }
  }

  Rect _workArea() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) {
      return const Rect.fromLTWH(0, 0, 1280, 672);
    }
    final view = views.first;
    final scale = view.devicePixelRatio == 0 ? 1.0 : view.devicePixelRatio;
    final width = view.physicalSize.width / scale;
    final height = view.physicalSize.height / scale;
    // Leave the taskbar/dock band so the caption buttons stay on screen.
    return Rect.fromLTWH(0, 0, width, math.max(560.0, height - 48));
  }

  void showWindow() {
    window?.show();
    window?.focus();
  }

  void enterBreakMode() {
    final current = window;
    if (current == null) return;
    current.show();
    current.focus();
    current.isAlwaysOnTop = true;
    current.isFullScreen = true;
  }

  void exitBreakMode() {
    final current = window;
    if (current == null) return;
    current.isFullScreen = false;
    current.isAlwaysOnTop = false;
  }

  void quit() {
    trayIcon?.setVisible(false);
    window?.close();
  }
}
