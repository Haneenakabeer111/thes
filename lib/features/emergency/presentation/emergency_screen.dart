import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/constants/app_colors.dart';
import '../../auth/presentation/auth_controller.dart';

class EmergencyScreen extends ConsumerWidget {
  const EmergencyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Emergency Support',
            subtitle: 'Critical information and quick actions.',
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Emergency Alert', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Text(
                  'Press the button below to notify your emergency contacts and share your latest vitals.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final userLabel = user?.name ?? 'this user';
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Emergency alert queued for $userLabel and linked contacts.'),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.danger,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Icon(Icons.sos),
                    label: const Text('Send Emergency Alert'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Emergency Contacts', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _contactTile(context, 'Jane Doe', 'Spouse', '+1 555 221 8899'),
                const SizedBox(height: 10),
                _contactTile(context, 'Dr. Asha Rao', 'Physician', '+1 555 991 1212'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactTile(BuildContext context, String name, String relation, String phone) {
    return Row(
      children: [
        const Icon(Icons.person_pin, color: AppColors.sage600),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(relation, style: const TextStyle(color: AppColors.sage600, fontSize: 12)),
            ],
          ),
        ),
        TextButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Prepared emergency call to $name at $phone.')),
            );
          },
          child: const Text('Call'),
        ),
      ],
    );
  }
}
