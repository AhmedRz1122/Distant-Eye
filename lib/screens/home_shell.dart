import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/open_apps/open_apps_cubit.dart';
import '../bloc/session/session_bloc.dart';
import '../bloc/session/session_event.dart';
import '../bloc/session/session_state.dart';
import '../di/injection.dart';
import '../models/session_phase.dart';
import '../services/desktop_shell.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import 'break_overlay.dart';
import 'dashboard_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  bool _breakMode = false;

  @override
  void initState() {
    super.initState();
    context.read<OpenAppsCubit>().start();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionBloc, SessionState>(
      builder: (context, session) {
        final inBreak =
            session.isBreakPhase && session.phase != SessionPhase.preBreak;
        if (inBreak != _breakMode) {
          _breakMode = inBreak;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final shell = getIt<DesktopShell>();
            if (inBreak) {
              shell.enterBreakMode();
            } else {
              shell.exitBreakMode();
            }
          });
        }

        return Stack(
          children: [
            Scaffold(
              body: Row(
                children: [
                  NavigationRail(
                    selectedIndex: _index,
                    onDestinationSelected: (value) => setState(() => _index = value),
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 24),
                      child: AppLogo(size: 42),
                    ),
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.visibility_outlined),
                        selectedIcon: Icon(Icons.visibility),
                        label: Text('Monitor'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.insights_outlined),
                        selectedIcon: Icon(Icons.insights),
                        label: Text('History'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.tune),
                        label: Text('Settings'),
                      ),
                    ],
                  ),
                  const VerticalDivider(width: 1, color: AppColors.stroke),
                  Expanded(
                    child: switch (_index) {
                      0 => const DashboardScreen(),
                      1 => const StatsScreen(),
                      _ => const SettingsScreen(),
                    },
                  ),
                ],
              ),
            ),
            if (session.reminder != null && !inBreak)
              Positioned(
                right: 24,
                bottom: 24,
                child: _ReminderBanner(
                  title: session.reminder!.title,
                  body: session.reminder!.body,
                  onClose: () => context
                      .read<SessionBloc>()
                      .add(const SessionReminderDismissed()),
                ),
              ),
            if (inBreak) const BreakOverlay(),
          ],
        );
      },
    );
  }
}

class _ReminderBanner extends StatelessWidget {
  const _ReminderBanner({
    required this.title,
    required this.body,
    required this.onClose,
  });

  final String title;
  final String body;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceHigh,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 340,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.stroke),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(body, style: Theme.of(context).textTheme.bodyMedium),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: onClose, child: const Text('Dismiss')),
            ),
          ],
        ),
      ),
    );
  }
}
