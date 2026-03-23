import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:workmanager/workmanager.dart';
import 'app_router.dart';
import 'core/theme/app_theme.dart';
import 'services/notifications_service.dart';

const String backgroundSyncTask = 'background_health_sync';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    // TODO: Hook into native background fetch to pull health data when supported.
    return Future.value(true);
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('auth_box');
  await Hive.openBox('health_box');

  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: true);
    await Workmanager().registerPeriodicTask(
      'health_sync',
      backgroundSyncTask,
      frequency: const Duration(hours: 1),
      initialDelay: const Duration(minutes: 15),
    );
  }

  final notifications = NotificationsService();
  await notifications.init();

  runApp(
    ProviderScope(
      overrides: [
        notificationsProvider.overrideWithValue(notifications),
      ],
      child: const HealthApp(),
    ),
  );
}

class HealthApp extends ConsumerWidget {
  const HealthApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'All-in-One Health',
      theme: AppTheme.light(),
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
