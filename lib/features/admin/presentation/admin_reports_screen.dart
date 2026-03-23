import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const reports = [
      ('Cardio Risk Assessment', 'Awaiting clinical approval', 'High priority'),
      ('Sleep Recovery Report', 'Queued for release', 'Normal'),
      ('Monthly Health Summary', 'Pending verification', 'Normal'),
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Report Approval',
            subtitle: 'Approve, hold, or escalate reports before users can access them.',
          ),
          const SizedBox(height: 16),
          for (final report in reports) ...[
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(report.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      _priorityBadge(report.$3),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(report.$2, style: const TextStyle(color: AppColors.sage600)),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${report.$1} approved.')),
                          );
                        },
                        style: FilledButton.styleFrom(backgroundColor: AppColors.sage700),
                        child: const Text('Approve'),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${report.$1} placed on hold.')),
                          );
                        },
                        child: const Text('Hold'),
                      ),
                      TextButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${report.$1} escalated for review.')),
                          );
                        },
                        child: const Text('Escalate'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _priorityBadge(String label) {
    final danger = label.toLowerCase().contains('high');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: danger ? AppColors.danger.withOpacity(0.12) : AppColors.sage100,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: danger ? AppColors.danger : AppColors.sage700,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
