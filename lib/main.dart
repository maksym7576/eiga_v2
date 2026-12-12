import 'package:eiga_v2/navigators/router.dart';
import 'package:eiga_v2/providers/service_providers.dart';
import 'package:eiga_v2/services/app_config_service.dart';
import 'package:eiga_v2/services/app_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final appStorage = await AppStorageService.init();

  runApp(ProviderScope(
      overrides: [
        appStorageServiceProvider.overrideWithValue(appStorage),
      ],
      child: const MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appConfigService = ref.watch(appConfigServiceProvider);
    final landingCompleted = appConfigService.hasCompletedStartup;

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: createAppRouter(landingCompleted: landingCompleted),
    );
  }
}
