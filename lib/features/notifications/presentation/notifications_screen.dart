import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../auth/presentation/auth_controller.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final isAdmin = user?.isAdmin ?? false;

    final notifications = isAdmin
        ? const [
            (
              'Admin login detected',
              'A privileged session was opened for thesmiya@gmail.com.',
              'Just now',
              AppColors.info,
            ),
            (
              'Report approval pending',
              'Three reports are waiting for admin approval.',
              '12 min ago',
              AppColors.warning,
            ),
            (
              'Device sync incident',
              'One wearable integration requires manual review.',
              '24 min ago',
              AppColors.danger,
            ),
          ]
        : const [
            (
              'Health sync completed',
              'Your latest metrics were synced successfully.',
              'Just now',
              AppColors.emerald500,
            ),
            (
              'Medication reminder',
              'Remember to take your evening medication.',
              '20 min ago',
              AppColors.warning,
            ),
            (
              'Report available',
              'A new monthly health summary is ready to review.',
              '1 hr ago',
              AppColors.info,
            ),
          ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: isAdmin ? 'Admin Notifications' : 'Notifications Center',
            subtitle: isAdmin
                ? 'Operational alerts, approvals, and platform events.'
                : 'Health reminders, sync updates, and report alerts.',
          ),
          const SizedBox(height: 16),
          for (final item in notifications) ...[
            GlassCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: item.$4,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.$1,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Text(
                              item.$3,
                              style: const TextStyle(color: AppColors.sage600, fontSize: 12),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.$2,
                          style: const TextStyle(color: AppColors.sage700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          GlassCard(
            color: const Color(0xFFF8FBFA),
            child: Text(
              isAdmin
                  ? 'Admin notifications summarize approvals, device issues, and privileged activity.'
                  : 'Your notifications summarize health reminders, new reports, and sync activity.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
            ),
          ),
        ],
      ),
    );
  }
}
