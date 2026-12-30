# Distant Eye

Distant Eye is a dark-mode Flutter desktop app for Windows and Linux. It monitors active laptop and PC use and enforces eye-care breaks with a required 20-foot distance check.

The app uses BLoC for session, timer, and open-app state, with GetIt for dependency injection. Launch shows a splash screen with the Distant Eye logo, which is plated so it stays visible on both dark and light Windows backgrounds.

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

- `dist/DistantEye-1.1.0-windows-x64/distant_eye.exe`
- `dist/DistantEye-1.1.0-windows-x64.zip`

Packaging removes earlier `DistantEye-*-windows-x64` folders and zip files.

## Install or update on Windows

```powershell
powershell -ExecutionPolicy Bypass -File tool\install_windows.ps1
```

The installer:

- stops a running Distant Eye process
- removes the previous installed copy and older portable packages
- installs the new build to `%LOCALAPPDATA%\Programs\Distant Eye`
- recreates the Desktop and Start Menu shortcuts

The app also refreshes those shortcuts on launch. Settings includes **Add to desktop** if the shortcut is removed later.

## Linux bundle

Build on a Linux machine:

```bash
flutter build linux --release
```

The runnable bundle is `build/linux/x64/release/bundle/`. Keep the `distant_eye` binary next to `data/` and `lib/`.

## Practice mode

Settings includes Practice mode, which shortens the timers so a verified break can be tried without waiting a full work interval.
