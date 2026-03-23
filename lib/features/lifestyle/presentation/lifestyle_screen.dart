import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';

class LifestyleScreen extends StatefulWidget {
  const LifestyleScreen({super.key});

  @override
  State<LifestyleScreen> createState() => _LifestyleScreenState();
}

class _LifestyleScreenState extends State<LifestyleScreen> {
  final Set<String> _completedTasks = <String>{};

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Lifestyle & Wellness',
            subtitle: 'Daily habits, fitness goals, and mindfulness.',
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daily Goals', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _goalRow('Steps', '8,000 / 10,000', 0.8),
                const SizedBox(height: 10),
                _goalRow('Water intake', '1.7L / 2.5L', 0.68),
                const SizedBox(height: 10),
                _goalRow('Mindful minutes', '12 / 20', 0.6),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Wellness Planner', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _taskTile('Morning stretch', '8:00 AM'),
                const SizedBox(height: 10),
                _taskTile('Lunch walk', '1:00 PM'),
                const SizedBox(height: 10),
                _taskTile('Sleep routine', '10:00 PM'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalRow(String label, String value, double progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(value, style: const TextStyle(color: AppColors.sage600, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppColors.sage100,
            color: AppColors.sage500,
          ),
        ),
      ],
    );
  }

  Widget _taskTile(String task, String time) {
    final completed = _completedTasks.contains(task);

    return Row(
      children: [
        Icon(
          completed ? Icons.check_circle : Icons.check_circle_outline,
          color: completed ? AppColors.emerald500 : AppColors.sage600,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            task,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              decoration: completed ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
        Text(time, style: const TextStyle(color: AppColors.sage600, fontSize: 12)),
        const SizedBox(width: 8),
        TextButton(
          onPressed: () {
            setState(() {
              if (completed) {
                _completedTasks.remove(task);
              } else {
                _completedTasks.add(task);
              }
            });
          },
          child: Text(completed ? 'Undo' : 'Done'),
        ),
      ],
    );
  }
}
