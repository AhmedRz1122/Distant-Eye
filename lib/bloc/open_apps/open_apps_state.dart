import 'package:equatable/equatable.dart';

import '../../models/open_app_window.dart';

class OpenAppsState extends Equatable {
  const OpenAppsState({this.apps = const []});

  final List<OpenAppWindow> apps;

  @override
  List<Object?> get props => [apps];
}
