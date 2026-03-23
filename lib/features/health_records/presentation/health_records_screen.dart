import 'package:flutter/material.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/constants/app_colors.dart';

class HealthRecordsScreen extends StatelessWidget {
  const HealthRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final records = [
      {'title': 'Complete Blood Count', 'date': 'Feb 10, 2026', 'status': 'Pending review'},
      {'title': 'Lipid Profile', 'date': 'Jan 12, 2026', 'status': 'Normal'},
      {'title': 'MRI Scan - Knee', 'date': 'Dec 28, 2025', 'status': 'Follow-up recommended'},
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Health Records',
            subtitle: 'Lab reports, prescriptions, and medical files in one place.',
          ),
          const SizedBox(height: 16),
          if (records.isEmpty)
            GlassCard(
              child: Text(
                'No health records stored yet. Sync data or upload reports to populate this space.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
              ),
            ),
          for (final record in records) ...[
            GlassCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.sage100,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.description_outlined, color: AppColors.sage600),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(record['title']!, style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(record['date']!, style: const TextStyle(color: AppColors.sage600, fontSize: 12)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(record['status']!, style: const TextStyle(color: AppColors.sage700, fontSize: 12)),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          showDialog<void>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(record['title']!),
                              content: Text(
                                'Date: ${record['date']}\nStatus: ${record['status']}\n\nThis record is available in the local health records summary.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: const Text('View'),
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
            child: Text(
              'Tip: use Diagnostics and Sync Log to confirm whether new health data has already reached local storage.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
            ),
          ),
        ],
      ),
    );
  }
}
