import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reports = [
      {'title': 'Monthly Health Summary', 'date': 'Feb 2026', 'status': 'Generated'},
      {'title': 'Sleep & Recovery Report', 'date': 'Jan 2026', 'status': 'Ready'},
      {'title': 'Cardio Risk Assessment', 'date': 'Dec 2025', 'status': 'Review'},
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Health Reports',
            subtitle: 'Automated reports with downloadable insights.',
          ),
          const SizedBox(height: 16),
          if (reports.isEmpty)
            GlassCard(
              child: Text(
                'No reports available yet. Generate a sync from the dashboard to create one.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
              ),
            ),
          for (final report in reports) ...[
            GlassCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.sage100,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.bar_chart_outlined, color: AppColors.sage600),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(report['title']!, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(report['date']!, style: const TextStyle(color: AppColors.sage600, fontSize: 12)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(report['status']!, style: const TextStyle(color: AppColors.sage700, fontSize: 12)),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          showModalBottomSheet<void>(
                            context: context,
                            showDragHandle: true,
                            builder: (context) => Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    report['title']!,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 8),
                                  Text('Status: ${report['status']}'),
                                  Text('Report date: ${report['date']}'),
                                  const SizedBox(height: 12),
                                  const Text('Summary: Automated report prepared successfully and ready for patient review.'),
                                  const SizedBox(height: 16),
                                  Wrap(
                                    spacing: 10,
                                    children: [
                                      FilledButton(
                                        onPressed: () => Navigator.of(context).pop(),
                                        child: const Text('Done'),
                                      ),
                                      OutlinedButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                          context.go('/health-records');
                                        },
                                        child: const Text('Open Records'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        child: const Text('Open'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          GlassCard(
            color: const Color(0xFFF8FBFA),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: () => context.go('/dashboard'),
                  icon: const Icon(Icons.sync),
                  label: const Text('Back To Dashboard'),
                ),
                OutlinedButton.icon(
                  onPressed: () => context.go('/health-records'),
                  icon: const Icon(Icons.folder_open_outlined),
                  label: const Text('Health Records'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
