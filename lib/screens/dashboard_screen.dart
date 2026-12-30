import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/open_apps/open_apps_cubit.dart';
import '../bloc/open_apps/open_apps_state.dart';
import '../bloc/session/session_bloc.dart';
import '../bloc/session/session_event.dart';
import '../bloc/session/session_state.dart';
import '../models/session_phase.dart';
import '../theme/app_theme.dart';
import '../widgets/monitor_companion.dart';
import '../widgets/open_apps_panel.dart';
import '../widgets/timer_ring.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionBloc, SessionState>(
      builder: (context, session) {
        final today = session.today;
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Engagement monitor', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(session.profile.intervalReason, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 12),
              BlocBuilder<OpenAppsCubit, OpenAppsState>(
                builder: (context, openApps) {
                  return OpenAppsPanel(
                    apps: openApps.apps,
                    onOpen: context.read<OpenAppsCubit>().focus,
                  );
                },
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                          child: Column(
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    MonitorCompanion(phase: session.phase, size: 156),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Center(
                                        child: TimerRing(
                                          size: 210,
                                          progress: session.phase == SessionPhase.idle
                                              ? 0
                                              : session.workProgress,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                _clock(session.workRemaining),
                                                style: const TextStyle(
                                                  fontSize: 32,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.text,
                                                  decoration: TextDecoration.none,
                                                ),
                                              ),
                                              Text(_phaseLabel(session.phase)),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                alignment: WrapAlignment.center,
                                children: [
                                  if (session.phase == SessionPhase.idle)
                                    FilledButton(
                                      onPressed: () => context
                                          .read<SessionBloc>()
                                          .add(const SessionStarted()),
                                      child: const Text('Start monitoring'),
                                    ),
                                  if (session.phase == SessionPhase.working ||
                                      session.phase == SessionPhase.preBreak)
                                    FilledButton(
                                      onPressed: () => context
                                          .read<SessionBloc>()
                                          .add(const SessionPaused()),
                                      child: const Text('Pause'),
                                    ),
                                  if (session.phase == SessionPhase.paused ||
                                      session.phase == SessionPhase.away)
                                    FilledButton(
                                      onPressed: () => context
                                          .read<SessionBloc>()
                                          .add(const SessionResumed()),
                                      child: const Text('Resume'),
                                    ),
                                  OutlinedButton(
                                    onPressed: () => context
                                        .read<SessionBloc>()
                                        .add(const SessionPracticeBreakStarted()),
                                    child: const Text('Take a verified break'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 4,
                      child: ListView(
                        children: [
                          _StatTile(
                            label: 'Active engagement today',
                            value: _duration(today.activeSeconds),
                          ),
                          _StatTile(
                            label: 'Verified breaks',
                            value: '${today.breaksCompleted}',
                          ),
                          _StatTile(
                            label: 'Skipped breaks',
                            value: '${today.breaksSkipped}',
                          ),
                          _StatTile(
                            label: 'Compliance',
                            value: '${(today.complianceRate * 100).round()}%',
                          ),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Safety rules in use', style: Theme.of(context).textTheme.titleLarge),
                                  const SizedBox(height: 6),
                                  Text('Work interval: ${session.profile.workIntervalSeconds ~/ 60} min'),
                                  Text('Short break: ${session.profile.effectiveShortBreakSeconds} sec with distance check'),
                                  const Text('Extended break: 15 min after 2 hours'),
                                  const Text('Screen distance target: 50 cm or more'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _clock(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remain = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remain';
  }

  String _duration(int seconds) {
    if (seconds < 3600) {
      final minutes = seconds ~/ 60;
      final remain = seconds % 60;
      return '${minutes}m ${remain}s';
    }
    return '${(seconds / 3600).toStringAsFixed(1)} h';
  }

  String _phaseLabel(SessionPhase phase) => switch (phase) {
        SessionPhase.idle => 'Ready',
        SessionPhase.working => 'Watching screen time',
        SessionPhase.paused => 'Paused',
        SessionPhase.away => 'Paused while you are away',
        SessionPhase.preBreak => 'Break starting',
        SessionPhase.distanceCheck => 'Distance check',
        SessionPhase.shortBreak => 'Short break',
        SessionPhase.longBreak => 'Long break',
      };
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        visualDensity: VisualDensity.compact,
        title: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        trailing: Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.accent,
            decoration: TextDecoration.none,
          ),
        ),
      ),
    );
  }
}
