import 'package:flutter/material.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/constants/app_colors.dart';

class InsuranceScreen extends StatelessWidget {
  const InsuranceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Insurance',
            subtitle: 'Policies, coverage, and claim history.',
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Active Policy', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _infoRow('Provider', 'Aegis Health Secure'),
                _infoRow('Plan', 'Platinum Plus'),
                _infoRow('Coverage', r'$250,000'),
                _infoRow('Renewal Date', 'Aug 15, 2026'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recent Claims', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _claimTile('Lab work reimbursement', 'Processed', 'Jan 28, 2026'),
                const SizedBox(height: 10),
                _claimTile('Physiotherapy sessions', 'In review', 'Dec 10, 2025'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            color: const Color(0xFFF8FBFA),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Claim submission flow can be connected next.')),
                    );
                  },
                  icon: const Icon(Icons.add_card_outlined),
                  label: const Text('New Claim'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Policy document preview prepared.')),
                    );
                  },
                  icon: const Icon(Icons.description_outlined),
                  label: const Text('Policy PDF'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: AppColors.sage600))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _claimTile(String title, String status, String date) {
    return Row(
      children: [
        const Icon(Icons.receipt_long, color: AppColors.sage600),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(date, style: const TextStyle(color: AppColors.sage600, fontSize: 12)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.sage100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(status, style: const TextStyle(color: AppColors.sage700, fontSize: 12)),
        ),
      ],
    );
  }
}
