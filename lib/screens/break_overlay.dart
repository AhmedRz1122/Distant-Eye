import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/session/session_bloc.dart';
import '../bloc/session/session_event.dart';
import '../bloc/session/session_state.dart';
import '../models/session_phase.dart';
import '../theme/app_theme.dart';
import '../widgets/lottie_stage.dart';

class BreakOverlay extends StatelessWidget {
  const BreakOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionBloc, SessionState>(
      builder: (context, session) {
        final checking = session.phase == SessionPhase.distanceCheck;
        final longBreak =
            session.phase == SessionPhase.longBreak || session.pendingLongBreak;
        final seconds = checking
            ? session.profile.effectiveShortBreakSeconds
            : session.breakRemaining;

        return Material(
          color: const Color(0xF2070B16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset('assets/images/horizon.png', fit: BoxFit.cover),
              Container(color: const Color(0xCC070B16)),
              Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    const Spacer(),
                    LottieStage(
                      asset: checking
                          ? 'assets/animations/relax.json'
                          : 'assets/animations/breath.json',
                      size: 220,
                      fallbackLookFar: true,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      checking
                          ? 'Distance check required'
                          : longBreak
                              ? 'Extended rest'
                              : 'Look far away',
                      style: Theme.of(context).textTheme.headlineLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Text(
                        checking
                            ? 'Find a window, doorway, or object about 20 feet (6 meters) away. The countdown starts only after you confirm you are looking there. A nearby phone does not count.'
                            : 'Keep your gaze on that distant object. Soften your focus and blink slowly until the timer ends.',
                        style: Theme.of(context).textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      checking ? '20 seconds after confirmation' : _format(seconds),
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 28),
                    if (checking)
                      FilledButton(
                        onPressed: () => context
                            .read<SessionBloc>()
                            .add(const SessionDistanceConfirmed()),
                        child: const Text('I am looking at an object 20 feet away'),
                      )
                    else
                      Text(
                        'Stay with the distant view until the countdown finishes.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => _confirmSkip(context),
                      child: const Text(
                        'Skip this break',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmSkip(BuildContext context) async {
    final skip = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Skip the verified break?'),
          content: const Text(
            'Dismissing the rest without looking into the distance counts as a skipped break.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Keep resting'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Skip'),
            ),
          ],
        );
      },
    );
    if (skip == true && context.mounted) {
      context.read<SessionBloc>().add(const SessionBreakSkipped());
    }
  }

  String _format(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remain = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remain';
  }
}
