import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/session/session_bloc.dart';
import '../bloc/session/session_event.dart';
import '../bloc/session/session_state.dart';
import '../di/injection.dart';
import '../models/user_profile.dart';
import '../services/shortcut_service.dart';
import '../services/startup_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SessionBloc, SessionState>(
      builder: (context, session) {
        final profile = session.profile;
        return ListView(
          padding: const EdgeInsets.all(28),
          children: [
            Text('Settings', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Vision profile', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<Eyewear>(
                      initialValue: profile.eyewear,
                      decoration: const InputDecoration(labelText: 'Eyewear'),
                      items: [
                        for (final value in Eyewear.values)
                          DropdownMenuItem(value: value, child: Text(value.label)),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          context.read<SessionBloc>().add(
                                SessionProfileUpdated(
                                  profile.copyWith(eyewear: value),
                                ),
                              );
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<CorrectionStatus>(
                      initialValue: profile.correction,
                      decoration: const InputDecoration(labelText: 'Correction status'),
                      items: [
                        for (final value in CorrectionStatus.values)
                          DropdownMenuItem(value: value, child: Text(value.label)),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          context.read<SessionBloc>().add(
                                SessionProfileUpdated(
                                  profile.copyWith(correction: value),
                                ),
                              );
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(profile.intervalReason),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Blink reminders'),
                    subtitle: const Text('Non-blocking reminder every 5 to 8 minutes'),
                    value: profile.blinkReminders,
                    onChanged: (value) => context.read<SessionBloc>().add(
                          SessionProfileUpdated(
                            profile.copyWith(blinkReminders: value),
                          ),
                        ),
                  ),
                  SwitchListTile(
                    title: const Text('Posture and glasses reminders'),
                    subtitle: const Text('Every 30 minutes, including lens-specific guidance'),
                    value: profile.postureReminders,
                    onChanged: (value) => context.read<SessionBloc>().add(
                          SessionProfileUpdated(
                            profile.copyWith(postureReminders: value),
                          ),
                        ),
                  ),
                  SwitchListTile(
                    title: const Text('Smart pause'),
                    subtitle: const Text('Pause when the laptop or PC is idle'),
                    value: profile.smartPause,
                    onChanged: (value) => context.read<SessionBloc>().add(
                          SessionProfileUpdated(
                            profile.copyWith(smartPause: value),
                          ),
                        ),
                  ),
                  SwitchListTile(
                    title: const Text('Launch at login'),
                    value: profile.launchAtLogin,
                    onChanged: (value) async {
                      await getIt<StartupService>().setEnabled(value);
                      if (!context.mounted) return;
                      context.read<SessionBloc>().add(
                            SessionProfileUpdated(
                              profile.copyWith(launchAtLogin: value),
                            ),
                          );
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Practice mode'),
                    subtitle: const Text('Short timers so you can try a verified break quickly'),
                    value: profile.practiceMode,
                    onChanged: (value) => context.read<SessionBloc>().add(
                          SessionProfileUpdated(
                            profile.copyWith(practiceMode: value),
                          ),
                        ),
                  ),
                  ListTile(
                    title: const Text('Short break length'),
                    subtitle: Text('${profile.shortBreakSeconds} seconds'),
                    trailing: SizedBox(
                      width: 180,
                      child: Slider(
                        min: 20,
                        max: 30,
                        divisions: 10,
                        value: profile.shortBreakSeconds.toDouble(),
                        onChanged: (value) => context.read<SessionBloc>().add(
                              SessionProfileUpdated(
                                profile.copyWith(shortBreakSeconds: value.round()),
                              ),
                            ),
                      ),
                    ),
                  ),
                  ListTile(
                    title: const Text('Desktop shortcut'),
                    subtitle: const Text('Keep Distant Eye on the desktop for frequent access'),
                    trailing: FilledButton(
                      onPressed: () async {
                        await getIt<ShortcutService>().ensureShortcuts();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Desktop shortcut is ready.'),
                          ),
                        );
                      },
                      child: const Text('Add to desktop'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text(
                  'Distant Eye does not recommend blue-light glasses. Break timing, viewing distance, blinking, and posture are the safety rules used here.',
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
