import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';

class MedicationScreen extends StatefulWidget {
  const MedicationScreen({super.key});

  @override
  State<MedicationScreen> createState() => _MedicationScreenState();
}

class _MedicationScreenState extends State<MedicationScreen> {
  final Set<String> _completedMeds = <String>{};

  @override
  Widget build(BuildContext context) {
    final meds = [
      {'name': 'Vitamin D', 'dose': '1 tablet', 'time': '8:00 AM'},
      {'name': 'Omega-3', 'dose': '1 capsule', 'time': '1:00 PM'},
      {'name': 'Blood Pressure Med', 'dose': '1 tablet', 'time': '9:00 PM'},
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Medication & Appointments',
            subtitle: 'Track your prescriptions and upcoming visits.',
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Today\'s Medication', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                for (final med in meds) ...[
                  _pillTile(context, med['name']!, med['dose']!, med['time']!),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Appointments', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _appointmentTile(context, 'Dental Cleaning', 'Mar 18, 2026', '9:30 AM'),
                const SizedBox(height: 10),
                _appointmentTile(context, 'Cardiologist', 'Apr 2, 2026', '11:00 AM'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pillTile(BuildContext context, String name, String dose, String time) {
    final completed = _completedMeds.contains(name);

    return Row(
      children: [
        Icon(
          completed ? Icons.check_circle : Icons.medication_outlined,
          color: completed ? AppColors.emerald500 : AppColors.sage600,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  decoration: completed ? TextDecoration.lineThrough : null,
                ),
              ),
              Text('$dose · $time', style: const TextStyle(color: AppColors.sage600, fontSize: 12)),
            ],
          ),
        ),
        TextButton(
          onPressed: () {
            setState(() {
              if (completed) {
                _completedMeds.remove(name);
              } else {
                _completedMeds.add(name);
              }
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(completed ? '$name marked as pending.' : '$name marked as taken.')),
            );
          },
          child: Text(completed ? 'Undo' : 'Taken'),
        ),
      ],
    );
  }

  Widget _appointmentTile(BuildContext context, String title, String date, String time) {
    return Row(
      children: [
        const Icon(Icons.calendar_today, color: AppColors.sage600),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('$date · $time', style: const TextStyle(color: AppColors.sage600, fontSize: 12)),
            ],
          ),
        ),
        TextButton(
          onPressed: () {
            showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(title),
                content: Text('Appointment scheduled for $date at $time.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                  FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.go('/reports');
                    },
                    child: const Text('Open Reports'),
                  ),
                ],
              ),
            );
          },
          child: const Text('View'),
        ),
      ],
    );
  }
}
