import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class PlatformStatusBanner extends StatelessWidget {
  const PlatformStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final platform = _platformLabel();
    final bluetooth = _isMobile() ? 'Bluetooth: Enabled' : 'Bluetooth: Mock';
    final health = _healthLabel();
    final background = _isMobile() ? 'Background Sync: Enabled' : 'Background Sync: Disabled';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.sage50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.sage200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Platform Status', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('Platform: $platform', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage700)),
          Text(health, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage700)),
          Text(bluetooth, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage700)),
          Text(background, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage700)),
        ],
      ),
    );
  }

  String _platformLabel() {
    if (kIsWeb) return 'Web';
    if (Platform.isAndroid) return 'Android';
    if (Platform.isIOS) return 'iOS';
    if (Platform.isWindows) return 'Windows';
    if (Platform.isMacOS) return 'macOS';
    if (Platform.isLinux) return 'Linux';
    return 'Unknown';
  }

  String _healthLabel() {
    if (kIsWeb) return 'Health: Mock';
    if (Platform.isAndroid) return 'Health: Health Connect / Google Fit';
    if (Platform.isIOS) return 'Health: HealthKit';
    return 'Health: Mock';
  }

  bool _isMobile() {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }
}
