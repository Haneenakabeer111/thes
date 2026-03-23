import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';
import '../data/health_repository.dart';
import '../../../services/notifications_service.dart';
import '../../../services/health_connect_service.dart';
import '../../../core/widgets/platform_status_banner.dart';
import 'widgets/alert_card.dart';
import 'widgets/appointment_card.dart';
import 'widgets/health_chart.dart';
import 'widgets/metric_card.dart';

final _lastHeartAlertProvider = StateProvider<DateTime?>((ref) => null);
final _stepsDebugRefresh = StateProvider<int>((ref) => 0);

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(healthMetricsStreamProvider);
    ref.watch(_stepsDebugRefresh);

    ref.listen<AsyncValue>(healthMetricsStreamProvider, (previous, next) async {
      final data = next.valueOrNull;
      if (data == null) return;
      final lastAlert = ref.read(_lastHeartAlertProvider);
      final now = DateTime.now();
      final tooHigh = data.heartRate >= 120;
      final tooLow = data.heartRate <= 45;
      final cooldownPassed = lastAlert == null || now.difference(lastAlert).inMinutes >= 10;

      if ((tooHigh || tooLow) && cooldownPassed) {
        ref.read(_lastHeartAlertProvider.notifier).state = now;
        await ref.read(notificationsProvider).showAbnormalHeartRate(data.heartRate);
      }
    });

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Welcome back',
            subtitle: 'Here is your health overview for today',
          ),
          const SizedBox(height: 12),
          GlassCard(
            color: const Color(0xFFF7FBF8),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: () => context.go('/profile'),
                  icon: const Icon(Icons.person_outline),
                  label: const Text('Profile'),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.go('/reports'),
                  icon: const Icon(Icons.bar_chart_outlined),
                  label: const Text('Reports'),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.go('/medication'),
                  icon: const Icon(Icons.medication_outlined),
                  label: const Text('Medication'),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.go('/health-records'),
                  icon: const Icon(Icons.folder_open_outlined),
                  label: const Text('Records'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const PlatformStatusBanner(),
          const SizedBox(height: 16),
          metricsAsync.when(
            data: (metrics) => Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: 260,
                  child: MetricCard(
                    label: "Today's Steps",
                    value: metrics.steps.toString(),
                    target: '10,000',
                    icon: Icons.directions_walk,
                  ),
                ),
                SizedBox(
                  width: 260,
                  child: MetricCard(
                    label: 'Avg Heart Rate',
                    value: '${metrics.heartRate} bpm',
                    target: 'Normal',
                    icon: Icons.favorite_border,
                  ),
                ),
                SizedBox(
                  width: 260,
                  child: MetricCard(
                    label: 'Calories Burned',
                    value: '${metrics.calories} kcal',
                    target: '2,000',
                    icon: Icons.local_fire_department_outlined,
                  ),
                ),
              ],
            ),
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Unable to load live metrics right now.',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$error',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => ref.read(healthRepositoryProvider).refreshNow(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 900;
              final activityCard = GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Weekly Activity',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 220,
                      child: HealthChart(steps: const [5200, 6800, 4500, 8200, 9100, 6500, 4800]),
                    ),
                  ],
                ),
              );

              final alertsCard = GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                        const SizedBox(width: 6),
                        Text(
                          'Health Alerts',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const AlertCard(
                      text: 'Lab report due: Complete blood count scheduled for tomorrow.',
                      type: AlertType.warning,
                    ),
                    const SizedBox(height: 10),
                    const AlertCard(
                      text: 'Medication reminder: Take Vitamin D with breakfast.',
                      type: AlertType.info,
                    ),
                    const SizedBox(height: 10),
                    const AlertCard(
                      text: 'Vaccination status: Up to date.',
                      type: AlertType.success,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => context.go('/notifications'),
                        icon: const Icon(Icons.notifications_active_outlined),
                        label: const Text('Open Notifications'),
                      ),
                    ),
                  ],
                ),
              );

              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: activityCard),
                    const SizedBox(width: 16),
                    Expanded(child: alertsCard),
                  ],
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  activityCard,
                  const SizedBox(height: 16),
                  alertsCard,
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          if (!kIsWeb && Platform.isAndroid)
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Health Connect Debug',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => ref.read(_stepsDebugRefresh.notifier).state++,
                        child: const Text('Check Steps'),
                      ),
                    ],
                  ),
                  FutureBuilder(
                    future: ref.read(healthRepositoryProvider).stepsSummary(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text('Checking Health Connect...'),
                        );
                      }
                      final summary = snapshot.data!;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Steps total: ${summary.total} · Points: ${summary.points}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'If total is 0, Health Connect is not providing steps to this app.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
                  ),
                ],
              ),
            ),
          if (!kIsWeb && Platform.isAndroid) const SizedBox(height: 24),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Integrations',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    if (!kIsWeb && Platform.isAndroid)
                      OutlinedButton.icon(
                        onPressed: () async {
                          final ok = await ref.read(healthConnectProvider).openHealthConnectSettings();
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Health Connect not available. Please install it from Play Store.')),
                            );
                          }
                        },
                        icon: const Icon(Icons.health_and_safety_outlined),
                        label: const Text('Health Connect'),
                      ),
                    if (!kIsWeb && Platform.isAndroid)
                      OutlinedButton.icon(
                        onPressed: () async {
                          final ok = await ref.read(healthConnectProvider).openGoogleFit();
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Google Fit not available. Please install it from Play Store.')),
                            );
                          }
                        },
                        icon: const Icon(Icons.directions_run),
                        label: const Text('Google Fit'),
                      ),
                    OutlinedButton.icon(
                      onPressed: () => context.go('/devices'),
                      icon: const Icon(Icons.watch),
                      label: const Text('Bluetooth Devices'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await ref.read(healthRepositoryProvider).requestPermissions();
                        await ref.read(healthRepositoryProvider).refreshNow();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Sync requested.')),
                          );
                        }
                      },
                      icon: const Icon(Icons.sync),
                      label: const Text('Sync Now'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Use Health Connect/Google Fit for synced data, or connect a Bluetooth wearable for live readings.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today, color: AppColors.sage600),
                    const SizedBox(width: 8),
                    Text(
                      'Upcoming Appointments',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppointmentCard(
                  title: 'Dr. Smith - General Checkup',
                  date: 'Feb 5, 2026',
                  time: '10:00 AM',
                  onView: () {
                    showDialog<void>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Appointment Details'),
                        content: const Text(
                          'General checkup with Dr. Smith.\n\nBring your latest medication list and fasting lab report.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Close'),
                          ),
                          FilledButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              context.go('/profile');
                            },
                            child: const Text('Open Profile'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                AppointmentCard(
                  title: 'Lab: Blood Work',
                  date: 'Feb 6, 2026',
                  time: '8:30 AM',
                  onView: () => context.go('/reports'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
