import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

import '../models/open_app_window.dart';

class AppIconService {
  final Map<String, Uint8List?> _cache = {};

  Uint8List? iconFor(OpenAppWindow app) {
    final key = app.processPath.isNotEmpty ? app.processPath : 'hwnd:${app.handle}';
    if (_cache.containsKey(key)) return _cache[key];
    final bytes = Platform.isWindows ? _windowsIcon(app) : null;
    _cache[key] = bytes;
    return bytes;
  }

  Uint8List? _windowsIcon(OpenAppWindow app) {
    final hwnd = HWND(Pointer.fromAddress(app.handle));
    final windowIcon = _windowIcon(hwnd);
    if (windowIcon != null) {
      final png = _iconToPng(windowIcon, destroy: false);
      if (png != null) return png;
    }
    if (app.processPath.isEmpty) return null;
    return _fileIcon(app.processPath);
  }

  HICON? _windowIcon(HWND hwnd) {
    for (final size in [ICON_BIG, ICON_SMALL2, ICON_SMALL]) {
      final result = SendMessage(hwnd, WM_GETICON, WPARAM(size), null).value;
      if (result != 0) return HICON(Pointer.fromAddress(result));
    }
    final classIcon = GetClassLongPtr(hwnd, GCLP_HICON).value;
    if (classIcon != 0) return HICON(Pointer.fromAddress(classIcon));
    final classSmall = GetClassLongPtr(hwnd, GCLP_HICONSM).value;
    if (classSmall != 0) return HICON(Pointer.fromAddress(classSmall));
    return null;
  }

  Uint8List? _fileIcon(String path) {
    final pathPtr = path.toNativeUtf16();
    final info = calloc<SHFILEINFO>();
    try {
      final result = SHGetFileInfo(
        PCWSTR(pathPtr),
        FILE_ATTRIBUTE_NORMAL,
        info,
        sizeOf<SHFILEINFO>(),
        SHGFI_ICON | SHGFI_LARGEICON,
      );
      if (result == 0 || !info.ref.hIcon.isValid) return null;
      return _iconToPng(info.ref.hIcon, destroy: true);
    } finally {
      calloc.free(pathPtr);
      calloc.free(info);
    }
  }

  Uint8List? _iconToPng(HICON icon, {required bool destroy}) {
    final info = calloc<ICONINFO>();
    try {
      if (!GetIconInfo(icon, info).value) return null;
      final color = info.ref.hbmColor;
      final mask = info.ref.hbmMask;
      final bitmap = calloc<BITMAP>();
      try {
        final source = color.address != 0 ? color : mask;
        if (GetObject(HGDIOBJ(source), sizeOf<BITMAP>(), bitmap) == 0) {
          return null;
        }
        final width = bitmap.ref.bmWidth;
        final height = color.address != 0
            ? bitmap.ref.bmHeight
            : (bitmap.ref.bmHeight ~/ 2);
        if (width <= 0 || height <= 0) return null;
        final pixels = _drawIcon(icon, width, height);
        if (pixels == null) return null;
        return encodePngRgba(width, height, pixels);
      } finally {
        calloc.free(bitmap);
        if (color.address != 0) DeleteObject(HGDIOBJ(color));
        if (mask.address != 0) DeleteObject(HGDIOBJ(mask));
      }
    } finally {
      calloc.free(info);
      if (destroy) DestroyIcon(icon);
    }
  }

  Uint8List? _drawIcon(HICON icon, int width, int height) {
    final screen = GetDC(null);
    final hdc = CreateCompatibleDC(screen);
    final bmi = calloc<BITMAPINFO>();
    final bitsPtr = calloc<Pointer>();
    HBITMAP? dib;
    try {
      bmi.ref.bmiHeader
        ..biSize = sizeOf<BITMAPINFOHEADER>()
        ..biWidth = width
        ..biHeight = -height
        ..biPlanes = 1
        ..biBitCount = 32
        ..biCompression = BI_RGB;
      dib = CreateDIBSection(hdc, bmi, DIB_RGB_COLORS, bitsPtr, null, 0).value;
      if (dib.address == 0 || bitsPtr.value == nullptr) return null;
      final previous = SelectObject(hdc, HGDIOBJ(dib));
      final bits = bitsPtr.value.cast<Uint8>();
      final byteCount = width * height * 4;
      bits.asTypedList(byteCount).fillRange(0, byteCount, 0);
      DrawIcon(hdc, 0, 0, icon);
      final raw = Uint8List.fromList(bits.asTypedList(byteCount));
      SelectObject(hdc, previous);
      var hasAlpha = false;
      for (var i = 0; i < raw.length; i += 4) {
        final b = raw[i];
        final g = raw[i + 1];
        final r = raw[i + 2];
        final a = raw[i + 3];
        raw[i] = r;
        raw[i + 1] = g;
        raw[i + 2] = b;
        raw[i + 3] = a;
        if (a != 0) hasAlpha = true;
      }
      if (!hasAlpha) {
        for (var i = 0; i < raw.length; i += 4) {
          final visible = raw[i] != 0 || raw[i + 1] != 0 || raw[i + 2] != 0;
          raw[i + 3] = visible ? 255 : 0;
        }
      }
      return raw;
    } finally {
      if (dib != null && dib.address != 0) DeleteObject(HGDIOBJ(dib));
      calloc.free(bitsPtr);
      calloc.free(bmi);
      DeleteDC(hdc);
      ReleaseDC(null, screen);
    }
  }
}

Uint8List encodePngRgba(int width, int height, Uint8List rgba) {
  final raw = BytesBuilder(copy: false);
  for (var y = 0; y < height; y++) {
    raw.addByte(0);
    raw.add(rgba.sublist(y * width * 4, (y + 1) * width * 4));
  }
  final compressed = ZLibCodec().encode(raw.takeBytes());
  final out = BytesBuilder(copy: false)
    ..add(const [137, 80, 78, 71, 13, 10, 26, 10]);
  final ihdr = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8)
    ..setUint8(9, 6)
    ..setUint8(10, 0)
    ..setUint8(11, 0)
    ..setUint8(12, 0);
  _chunk(out, 'IHDR', ihdr.buffer.asUint8List());
  _chunk(out, 'IDAT', Uint8List.fromList(compressed));
  _chunk(out, 'IEND', Uint8List(0));
  return out.takeBytes();
}

void _chunk(BytesBuilder out, String type, Uint8List data) {
  final typeBytes = Uint8List.fromList(type.codeUnits);
  final length = ByteData(4)..setUint32(0, data.length);
  out.add(length.buffer.asUint8List());
  out.add(typeBytes);
  out.add(data);
  final crcInput = Uint8List(typeBytes.length + data.length)
    ..setAll(0, typeBytes)
    ..setAll(typeBytes.length, data);
  final crc = ByteData(4)..setUint32(0, _crc32(crcInput));
  out.add(crc.buffer.asUint8List());
}

int _crc32(Uint8List data) {
  var crc = 0xffffffff;
  for (final byte in data) {
    crc ^= byte;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 1) != 0 ? (0xedb88320 ^ (crc >> 1)) : (crc >> 1);
    }
  }
  return crc ^ 0xffffffff;
}
