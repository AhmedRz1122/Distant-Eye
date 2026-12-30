import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/open_app_window.dart';
import '../../services/open_apps_service.dart';
import 'open_apps_state.dart';

class OpenAppsCubit extends Cubit<OpenAppsState> {
  OpenAppsCubit(this._openApps) : super(const OpenAppsState());

  final OpenAppsService _openApps;
  Timer? _refresh;

  void start() {
    reload();
    _refresh ??= Timer.periodic(const Duration(seconds: 2), (_) => reload());
  }

  void reload() {
    try {
      emit(OpenAppsState(apps: _openApps.listOpenApps()));
    } catch (_) {
      emit(const OpenAppsState());
    }
  }

  void focus(OpenAppWindow app) => _openApps.focus(app);

  @override
  Future<void> close() {
    _refresh?.cancel();
    return super.close();
  }
}
