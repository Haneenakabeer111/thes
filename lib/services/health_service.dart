import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import 'package:hive/hive.dart';
import 'package:permission_handler/permission_handler.dart';
import '../features/dashboard/domain/health_metrics.dart';

class HealthService {
  final Health _health = Health();
  final StreamController<HealthMetrics> _controller = StreamController.broadcast();
  Timer? _timer;
  HealthMetrics? _lastMetrics;
  bool _isSyncing = false;

  static const Duration _syncInterval = Duration(seconds: 30);

  Stream<HealthMetrics> get metricsStream => _controller.stream;

  Future<void> start() async {
    if (_timer != null) return;
    if (_isMobilePlatform()) {
      await _requestPermissions();
    }
    _timer = Timer.periodic(_syncInterval, (_) => _emitMetrics());
    _emitMetrics();
  }

  Future<void> _requestPermissions() async {
    await [
      Permission.activityRecognition,
      Permission.sensors,
    ].request();

    final types = [
      HealthDataType.HEART_RATE,
      HealthDataType.STEPS,
      HealthDataType.ACTIVE_ENERGY_BURNED,
      HealthDataType.BLOOD_OXYGEN,
    ];

    try {
      await _health.requestAuthorization(types);
    } catch (_) {
      // Permission errors fall back to mock data.
    }
  }

  Future<void> _emitMetrics() async {
    if (_isSyncing) return;
    _isSyncing = true;
    final now = DateTime.now();
    final random = Random();

    int steps = _lastMetrics?.steps ?? 0;
    int heartRate = _lastMetrics?.heartRate ?? (65 + random.nextInt(25));
    int calories = _lastMetrics?.calories ?? (1400 + random.nextInt(400));
    int bloodOxygen = _lastMetrics?.bloodOxygen ?? (95 + random.nextInt(4));

    try {
      try {
        if (_isMobilePlatform()) {
          final end = now;
          final start = now.subtract(const Duration(minutes: 30));
          final stepsStart = _startOfDay(now);
          final data = await _health.getHealthDataFromTypes(
            types: [
              HealthDataType.HEART_RATE,
              HealthDataType.STEPS,
              HealthDataType.ACTIVE_ENERGY_BURNED,
              HealthDataType.BLOOD_OXYGEN,
            ],
            startTime: start,
            endTime: end,
          );
          final stepData = await _health.getHealthDataFromTypes(
            types: [HealthDataType.STEPS],
            startTime: stepsStart,
            endTime: end,
          );

          if (data.isNotEmpty) {
            for (final point in data) {
              switch (point.type) {
                case HealthDataType.HEART_RATE:
                  heartRate = (point.value as num).round();
                  break;
                case HealthDataType.STEPS:
                  steps = (point.value as num).round();
                  break;
                case HealthDataType.ACTIVE_ENERGY_BURNED:
                  calories = (point.value as num).round();
                  break;
                case HealthDataType.BLOOD_OXYGEN:
                  bloodOxygen = ((point.value as num) * 100).round();
                  break;
                default:
                  break;
              }
            }
          } else {
            steps = _lastMetrics?.steps ?? steps;
          }

          if (stepData.isNotEmpty) {
            int totalSteps = 0;
            for (final point in stepData) {
              if (point.value is num) {
                totalSteps += (point.value as num).round();
              }
            }
            if (totalSteps > 0) {
              steps = totalSteps;
            }
          }
        }
      } catch (_) {
        // Keep mock data on failure.
      }

      final metrics = HealthMetrics(
        heartRate: heartRate,
        steps: steps,
        calories: calories,
        bloodOxygen: bloodOxygen,
        updatedAt: now,
      );

      _lastMetrics = metrics;
      await _cacheMetrics(metrics);
      _controller.add(metrics);
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _cacheMetrics(HealthMetrics metrics) async {
    final box = await Hive.openBox('health_box');
    await box.put('latest', {
      'heartRate': metrics.heartRate,
      'steps': metrics.steps,
      'calories': metrics.calories,
      'bloodOxygen': metrics.bloodOxygen,
      'updatedAt': metrics.updatedAt.toIso8601String(),
    });

    final logs = (box.get('sync_log', defaultValue: <String>[]) as List).cast<String>();
    logs.insert(0, 'Live sync @ ${metrics.updatedAt.toIso8601String()}');
    if (logs.length > 20) {
      logs.removeRange(20, logs.length);
    }
    await box.put('sync_log', logs);
  }

  Future<HealthMetrics?> loadCachedMetrics() async {
    final box = await Hive.openBox('health_box');
    final raw = box.get('latest');
    if (raw == null) return null;
    final map = raw as Map;
    return HealthMetrics(
      heartRate: map['heartRate'] as int,
      steps: map['steps'] as int,
      calories: map['calories'] as int,
      bloodOxygen: map['bloodOxygen'] as int?,
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  void dispose() {
    _timer?.cancel();
    _controller.close();
  }

  Future<void> requestPermissions() async {
    if (_isMobilePlatform()) {
      await _requestPermissions();
    }
  }

  Future<void> refreshNow() async {
    await _emitMetrics();
  }

  DateTime _startOfDay(DateTime now) {
    return DateTime(now.year, now.month, now.day);
  }

  bool _isMobilePlatform() {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  Future<StepsSummary> fetchStepsSummary() async {
    final now = DateTime.now();
    final from = _startOfDay(now);
    if (!_isMobilePlatform()) {
      return StepsSummary(total: 0, points: 0, from: from, to: now);
    }
    try {
      final stepData = await _health.getHealthDataFromTypes(
        types: [HealthDataType.STEPS],
        startTime: from,
        endTime: now,
      );
      int total = 0;
      for (final point in stepData) {
        if (point.value is num) {
          total += (point.value as num).round();
        }
      }
      return StepsSummary(total: total, points: stepData.length, from: from, to: now);
    } catch (_) {
      return StepsSummary(total: 0, points: 0, from: from, to: now);
    }
  }

  Future<List<String>> fetchRawStepPoints() async {
    final now = DateTime.now();
    final from = _startOfDay(now);
    if (!_isMobilePlatform()) return [];
    try {
      final stepData = await _health.getHealthDataFromTypes(
        types: [HealthDataType.STEPS],
        startTime: from,
        endTime: now,
      );
      return stepData
          .where((point) => point.value is num)
          .map((point) {
            final value = (point.value as num).round();
            return '${point.dateFrom.toIso8601String()} → ${point.dateTo.toIso8601String()} : $value steps';
          })
          .toList();
    } catch (_) {
      return [];
    }
  }
}

class StepsSummary {
  final int total;
  final int points;
  final DateTime from;
  final DateTime to;

  StepsSummary({
    required this.total,
    required this.points,
    required this.from,
    required this.to,
  });
}
