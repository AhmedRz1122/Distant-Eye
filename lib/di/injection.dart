import 'package:get_it/get_it.dart';

import '../bloc/open_apps/open_apps_cubit.dart';
import '../bloc/session/session_bloc.dart';
import '../services/app_icon_service.dart';
import '../services/desktop_shell.dart';
import '../services/idle_monitor.dart';
import '../services/notification_service.dart';
import '../services/open_apps_service.dart';
import '../services/shortcut_service.dart';
import '../services/startup_service.dart';
import '../services/storage_service.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  if (getIt.isRegistered<StorageService>()) return;

  getIt
    ..registerLazySingleton(StorageService.new)
    ..registerLazySingleton(NotificationService.new)
    ..registerLazySingleton(IdleMonitor.new)
    ..registerLazySingleton(StartupService.new)
    ..registerLazySingleton(DesktopShell.new)
    ..registerLazySingleton(OpenAppsService.new)
    ..registerLazySingleton(AppIconService.new)
    ..registerLazySingleton(ShortcutService.new)
    ..registerLazySingleton(
      () => SessionBloc(
        storage: getIt(),
        notifications: getIt(),
        idleMonitor: getIt(),
      ),
    )
    ..registerFactory(() => OpenAppsCubit(getIt()));
}
