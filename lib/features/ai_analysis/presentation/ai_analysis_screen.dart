import 'package:flutter/material.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/constants/app_colors.dart';

class AiAnalysisScreen extends StatelessWidget {
  const AiAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'AI Analysis',
            subtitle: 'Health trends, anomaly detection, and personalized insights.',
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Weekly Insights', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _insight('Sleep is trending 12% below your goal. Try winding down 30 minutes earlier.'),
                _insight('Heart rate variability improved compared to last week.'),
                _insight('Hydration is below target on Tue and Thu.'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Risk Snapshot', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _riskRow('Cardio health', 0.18),
                const SizedBox(height: 10),
                _riskRow('Stress index', 0.42),
                const SizedBox(height: 10),
                _riskRow('Recovery score', 0.75),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _insight(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.psychology, size: 18, color: AppColors.sage600),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(color: AppColors.sage700))),
        ],
      ),
    );
  }

  Widget _riskRow(String label, double value) {
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
        Expanded(
          flex: 2,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 10,
              backgroundColor: AppColors.sage100,
              color: AppColors.sage500,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text('${(value * 100).round()}%', style: const TextStyle(color: AppColors.sage600, fontSize: 12)),
      ],
    );
  }
}
