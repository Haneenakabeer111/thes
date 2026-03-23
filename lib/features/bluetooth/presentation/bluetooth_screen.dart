import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../services/device_service.dart';
import 'device_controller.dart';

class BluetoothScreen extends ConsumerWidget {
  const BluetoothScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceState = ref.watch(deviceControllerProvider);
    final deviceService = ref.watch(deviceServiceProvider);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            title: 'Smartwatch Devices',
            subtitle: 'Scan, connect, and stream live vitals from Bluetooth wearables.',
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Connection Status',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                StreamBuilder(
                  stream: deviceService.adapterStateStream,
                  builder: (context, snapshot) {
                    final state = snapshot.data;
                    return Text(
                      'Bluetooth: ${state?.name ?? 'Unknown'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
                    );
                  },
                ),
                const SizedBox(height: 6),
                Text(
                  deviceState.status,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
                ),
                const SizedBox(height: 6),
                Text(
                  'Signal: ${deviceState.rssi == null ? '--' : '${deviceState.rssi} dBm'}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
                ),
                if (deviceState.connectedDeviceName != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Connected device: ${deviceState.connectedDeviceName}${deviceState.isMockMode ? ' (mock)' : ''}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
                  ),
                ],
                if (deviceState.error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    deviceState.error!,
                    style: const TextStyle(color: AppColors.danger, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.watch, color: AppColors.sage600),
                        const SizedBox(width: 8),
                        Text(
                          'Bluetooth Scan',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: deviceState.isScanning
                          ? null
                          : () async {
                              await ref.read(deviceControllerProvider.notifier).scanDevices();
                              final refreshedState = ref.read(deviceControllerProvider);
                              if (refreshedState.error != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(refreshedState.error!)),
                                );
                              }
                            },
                      icon: const Icon(Icons.search),
                      label: Text(deviceState.isScanning ? 'Scanning...' : 'Scan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.sage600,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (deviceState.devices.isEmpty)
                  Text(
                    'No devices yet. Tap Scan to discover nearby wearables.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
                  )
                else
                  Column(
                    children: [
                      for (final device in deviceState.devices)
                        _DeviceTile(device: device),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Live Bluetooth Reading',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: deviceState.isConnected
                          ? () => ref.read(deviceControllerProvider.notifier).refreshHealthData()
                          : null,
                      child: const Text('Refresh'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Heart rate: ${deviceState.latestReading?.heartRate ?? '--'} bpm'),
                Text('Steps: ${deviceState.latestReading?.steps ?? '--'}'),
                Text('Blood oxygen: ${deviceState.latestReading?.bloodOxygen ?? '--'}%'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Service Discovery',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                if (deviceState.services.isEmpty)
                  Text(
                    deviceState.isMockMode
                        ? 'Mock mode is active. Service discovery is skipped.'
                        : 'No services loaded. Connect a device first.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
                  )
                else
                  Column(
                    children: [
                      for (final service in deviceState.services)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Service: ${service.uuid}',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 6),
                              for (final characteristic in service.characteristics)
                                Text(
                                  '• ${characteristic.uuid} (${characteristic.properties})',
                                  style: const TextStyle(fontSize: 12),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                if (deviceState.isConnected) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await ref.read(deviceControllerProvider.notifier).disconnectDevice();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Device disconnected.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.link_off),
                    label: const Text('Disconnect'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pairing Help',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Text(
                  'If your watch does not connect, pair it first in Android Bluetooth settings. Some watches only expose data to their official app.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mi Fitness / Health Connect',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Text(
                  'Redmi watches often sync via Mi Fitness. Enable Health Connect in Mi Fitness -> Profile -> Third-party data.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.sage600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceTile extends ConsumerWidget {
  const _DeviceTile({required this.device});

  final DeviceScanResult device;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deviceControllerProvider);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.watch, color: AppColors.sage600),
      title: Text(device.name),
      subtitle: Text('${device.id} · RSSI ${device.signalStrength}${device.isMock ? ' · Mock' : ''}'),
      trailing: TextButton(
        onPressed: state.isConnecting
            ? null
            : () async {
                await ref.read(deviceControllerProvider.notifier).connectDevice(device);
                final refreshedState = ref.read(deviceControllerProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(refreshedState.error ?? 'Connected to ${device.name}')),
                  );
                }
              },
        child: Text(state.isConnecting ? 'Connecting...' : 'Connect'),
      ),
    );
  }
}
