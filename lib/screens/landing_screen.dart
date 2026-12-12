import 'package:eiga_v2/app/app_configs.dart';
import 'package:eiga_v2/navigators/router.dart';
import 'package:eiga_v2/providers/service_providers.dart';
import 'package:eiga_v2/screens/landing_sub_screens/create_profile_sub_screen.dart';
import 'package:eiga_v2/screens/landing_sub_screens/localization_sub_screen.dart';
import 'package:eiga_v2/screens/landing_sub_screens/processing_cards_sub_screen.dart';
import 'package:eiga_v2/screens/landing_sub_screens/welcome_sub_screen.dart';
import 'package:eiga_v2/widgets/backgrounds/aurora_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class LandingScreen extends HookConsumerWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentStep = useState(0);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AuroraBackground(),
          if (currentStep.value == 0)
            LocalizationSubScreen(
              key: const ValueKey(0),
              onNext: (selectedLang) {
                currentStep.value = 1;
              },
            )
          else if (currentStep.value == 1)
            WelcomeSubScreen(
              key: const ValueKey(1),
              onBack: () => currentStep.value = 0,
              onNext: () => currentStep.value = 2,
            )
          else if (currentStep.value == 2)
            CreateProfileSubScreen(
              key: const ValueKey(2),
              onBack: () => currentStep.value = 1,
              onNext: () => currentStep.value = 3,
            )
          else if (currentStep.value == 3)
            ProcessingCardsSubScreen(
              key: const ValueKey(3),
              onBack: () => currentStep.value = 2,
              onNext: () async {
                await ref.read(appConfigServiceProvider).set(AppConfigs.hasCompletedStartup, true);
                if (context.mounted) {
                  context.go(AppRoutes.home);
                }
              },
            ),
        ],
      ),
    );
  }
}
