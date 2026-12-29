import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';

import '../models/session_phase.dart';
import '../theme/app_theme.dart';

class MonitorCompanion extends StatefulWidget {
  const MonitorCompanion({
    super.key,
    required this.phase,
    this.size = 148,
  });

  final SessionPhase phase;
  final double size;

  @override
  State<MonitorCompanion> createState() => _MonitorCompanionState();
}

class _MonitorCompanionState extends State<MonitorCompanion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _reacting = false;
  String _speech = '';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _speech = _phaseSpeech(widget.phase);
  }

  @override
  void didUpdateWidget(covariant MonitorCompanion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.phase != widget.phase && !_reacting) {
      _speech = _phaseSpeech(widget.phase);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onTap() async {
    setState(() {
      _reacting = true;
      _speech = _tapSpeech(widget.phase);
    });
    if (_controller.duration != null) {
      await _controller.forward(from: 0);
      if (mounted) _controller.repeat();
    }
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _reacting = false;
      _speech = _phaseSpeech(widget.phase);
    });
  }

  @override
  Widget build(BuildContext context) {
    final paused = widget.phase == SessionPhase.paused || widget.phase == SessionPhase.away;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedOpacity(
          duration: const Duration(milliseconds: 180),
          opacity: _speech.isEmpty ? 0 : 1,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 180),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.stroke),
            ),
            child: Text(
              _speech,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 12,
                height: 1.3,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: _onTap,
            child: Opacity(
              opacity: paused ? 0.72 : 1,
              child: Lottie.asset(
                'assets/animations/companion.json',
                controller: _controller,
                width: widget.size,
                height: widget.size,
                fit: BoxFit.contain,
                onLoaded: (composition) {
                  _controller
                    ..duration = composition.duration
                    ..repeat();
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _phaseSpeech(SessionPhase phase) => switch (phase) {
        SessionPhase.idle => 'Tap me, then start monitoring.',
        SessionPhase.working => 'I am keeping time with you.',
        SessionPhase.paused => 'Paused. Rest your eyes.',
        SessionPhase.away => 'I will wait until you return.',
        SessionPhase.preBreak => 'A distance break is starting.',
        SessionPhase.distanceCheck => 'Look 20 feet away with me.',
        SessionPhase.shortBreak => 'Blink and look far away.',
        SessionPhase.longBreak => 'Stand up and relax.',
      };

  String _tapSpeech(SessionPhase phase) => switch (phase) {
        SessionPhase.working => 'Blink twice, then sit back.',
        SessionPhase.idle => 'Hello. I watch the screen with you.',
        _ => 'Keep at least 50 cm from the screen.',
      };
}
