import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/session/session_bloc.dart';
import '../bloc/session/session_event.dart';
import '../models/user_profile.dart';
import '../theme/app_theme.dart';
import '../widgets/lottie_stage.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  Eyewear _eyewear = Eyewear.myopiaGlasses;
  CorrectionStatus _correction = CorrectionStatus.fullyCorrected;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/splash.png'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                color: const Color(0x99070B16),
                padding: const EdgeInsets.all(36),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Spacer(),
                    Text(
                      'Distant Eye',
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                        decoration: TextDecoration.none,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Active screen-time monitoring with shorter breaks for spectacle wearers and a required 20-foot distance check.',
                      style: TextStyle(color: AppColors.text, fontSize: 16, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(36),
              child: ListView(
                children: [
                  const Center(
                    child: LottieStage(
                      asset: 'assets/animations/eye_blink.json',
                      size: 140,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Vision profile', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(
                    'These answers set your work interval. Glasses default to 15 minutes. Uncorrected or uncertain vision uses 12 minutes.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  Text('Eyewear', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  RadioGroup<Eyewear>(
                    groupValue: _eyewear,
                    onChanged: (next) => setState(() => _eyewear = next!),
                    child: Column(
                      children: [
                        for (final value in Eyewear.values)
                          RadioListTile<Eyewear>(
                            value: value,
                            title: Text(value.label),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Correction status', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  RadioGroup<CorrectionStatus>(
                    groupValue: _correction,
                    onChanged: (next) => setState(() => _correction = next!),
                    child: Column(
                      children: [
                        for (final value in CorrectionStatus.values)
                          RadioListTile<CorrectionStatus>(
                            value: value,
                            title: Text(value.label),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      final session = context.read<SessionBloc>();
                      session.add(
                        SessionProfileUpdated(
                          session.state.profile.copyWith(
                            eyewear: _eyewear,
                            correction: _correction,
                            onboardingComplete: true,
                          ),
                        ),
                      );
                    },
                    child: const Text('Start monitoring'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
