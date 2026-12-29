# Distant Eye

Distant Eye is a dark-mode Flutter desktop app for Windows and Linux. It monitors active laptop and PC use and enforces eye-care breaks with a required 20-foot distance check.

## Safety rules

- Standard users: 20 minutes of work, then a 20-second distance break
- Spectacle or contact-lens wearers: 15-minute work interval
- Uncorrected or uncertain vision: 12-minute interval and more frequent blink reminders
- Extended break: 15 minutes after 2 hours of continuous work
- Breaks require confirmation that the user is looking at an object 20 feet (6 meters) away
- Posture reminders cover screen height and progressive-lens head tilt
- Blue-light glasses are not recommended

## Run from source

```powershell
flutter pub get
flutter run -d windows
```

On Linux:

```bash
flutter run -d linux
```

## Downloadable Windows build

The portable package is the desktop equivalent of an APK: unzip it and run `distant_eye.exe`. Flutter does not need to be installed.

```powershell
powershell -ExecutionPolicy Bypass -File tool\package_windows.ps1
```

Output:

- `dist/DistantEye-1.0.0-windows-x64/distant_eye.exe`
- `dist/DistantEye-1.0.0-windows-x64.zip`

The executable uses the Distant Eye launcher icon.

## Linux bundle

Build on a Linux machine:

```bash
flutter build linux --release
```

The runnable bundle is `build/linux/x64/release/bundle/`. Keep the `distant_eye` binary next to `data/` and `lib/`.

## Practice mode

Settings includes Practice mode, which shortens the timers so a verified break can be tried without waiting a full work interval.
