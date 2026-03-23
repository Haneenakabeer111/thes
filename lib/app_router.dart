import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/widgets/app_shell.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/auth/presentation/auth_screen.dart';
import 'features/dashboard/presentation/dashboard_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'features/health_records/presentation/health_records_screen.dart';
import 'features/health_records/presentation/health_sync_log_screen.dart';
import 'features/health_records/presentation/diagnostics_screen.dart';
import 'features/ai_analysis/presentation/ai_analysis_screen.dart';
import 'features/reports/presentation/reports_screen.dart';
import 'features/medication/presentation/medication_screen.dart';
import 'features/lifestyle/presentation/lifestyle_screen.dart';
import 'features/emergency/presentation/emergency_screen.dart';
import 'features/insurance/presentation/insurance_screen.dart';
import 'features/admin/presentation/admin_screen.dart';
import 'features/admin/presentation/admin_users_screen.dart';
import 'features/admin/presentation/admin_reports_screen.dart';
import 'features/admin/presentation/admin_devices_screen.dart';
import 'features/bluetooth/presentation/bluetooth_screen.dart';
import 'features/notifications/presentation/notifications_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authController = ref.read(authControllerProvider.notifier);
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: GoRouterRefreshStream(authController.stream),
    redirect: (context, state) {
      final isInitialized = authState.isInitialized;
      final loggedIn = authState.user != null;
      final isAdmin = authState.user?.isAdmin ?? false;
      final isRoot = state.matchedLocation == '/';
      final isLogin = state.matchedLocation == '/login';
      final isAdminRoute = state.matchedLocation.startsWith('/admin');
      final isSharedRoute = state.matchedLocation == '/notifications';

      if (!isInitialized) {
        return isRoot ? '/login' : null;
      }

      if (!loggedIn && !isLogin) return '/login';
      if (loggedIn && (isLogin || isRoot)) {
        return isAdmin ? '/admin' : '/dashboard';
      }
      if (loggedIn && isAdminRoute && !isAdmin) return '/dashboard';
      if (loggedIn && isAdmin && !isAdminRoute && !isSharedRoute) return '/admin';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        redirect: (_, __) {
          if (authState.user == null) return '/login';
          return (authState.user?.isAdmin ?? false) ? '/admin' : '/dashboard';
        },
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const AuthScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen()),
          GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
          GoRoute(path: '/health-records', builder: (context, state) => const HealthRecordsScreen()),
          GoRoute(path: '/sync-log', builder: (context, state) => const HealthSyncLogScreen()),
          GoRoute(path: '/diagnostics', builder: (context, state) => const DiagnosticsScreen()),
          GoRoute(path: '/ai-analysis', builder: (context, state) => const AiAnalysisScreen()),
          GoRoute(path: '/reports', builder: (context, state) => const ReportsScreen()),
          GoRoute(path: '/medication', builder: (context, state) => const MedicationScreen()),
          GoRoute(path: '/lifestyle', builder: (context, state) => const LifestyleScreen()),
          GoRoute(path: '/emergency', builder: (context, state) => const EmergencyScreen()),
          GoRoute(path: '/insurance', builder: (context, state) => const InsuranceScreen()),
          GoRoute(path: '/admin', builder: (context, state) => const AdminScreen()),
          GoRoute(path: '/admin/users', builder: (context, state) => const AdminUsersScreen()),
          GoRoute(path: '/admin/reports', builder: (context, state) => const AdminReportsScreen()),
          GoRoute(path: '/admin/devices', builder: (context, state) => const AdminDevicesScreen()),
          GoRoute(path: '/notifications', builder: (context, state) => const NotificationsScreen()),
          GoRoute(path: '/devices', builder: (context, state) => const BluetoothScreen()),
        ],
      ),
    ],
  );
});

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
