import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../auth/presentation/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Profile',
            subtitle: 'Personal details, medical history, and emergency contacts.',
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.sage200,
                  child: Text(user?.initials ?? 'U', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? 'Guest User', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(user?.email ?? 'guest@example.com', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600)),
                      const SizedBox(height: 4),
                      Text(user?.phone ?? '+1 555 123 4567', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600)),
                    ],
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            color: const Color(0xFFF7FBF8),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile editing can be connected to a form next.')),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Profile'),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.go('/emergency'),
                  icon: const Icon(Icons.contact_phone_outlined),
                  label: const Text('Emergency'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Medical History', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _bullet('Blood type: O+'),
                _bullet('Allergies: Penicillin'),
                _bullet('Chronic conditions: None reported'),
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
                _contactCard(context, 'Jane Doe', 'Spouse', '+1 555 221 8899'),
                const SizedBox(height: 10),
                _contactCard(context, 'Dr. Asha Rao', 'Primary Physician', '+1 555 991 1212'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: AppColors.sage600)),
          Expanded(child: Text(text, style: const TextStyle(color: AppColors.sage700))),
        ],
      ),
    );
  }

  Widget _contactCard(BuildContext context, String name, String relation, String phone) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.sage50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.sage200),
      ),
      child: Row(
        children: [
          const Icon(Icons.person_pin_circle, color: AppColors.sage600),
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
                SnackBar(content: Text('Prepared call action for $name at $phone.')),
              );
            },
            child: const Text('Call'),
          ),
        ],
      ),
    );
  }
}
