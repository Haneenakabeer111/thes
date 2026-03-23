import 'dart:async';
import 'dart:math';

import 'package:flutter_blue_plus/flutter_blue_plus.dart' as fbp;

import '../models/wearable_reading.dart';
import 'bluetooth_service.dart';

class DeviceScanResult {
  final String id;
  final String name;
  final int signalStrength;
  final bool isMock;

  const DeviceScanResult({
    required this.id,
    required this.name,
    required this.signalStrength,
    this.isMock = false,
  });
}

class DeviceService {
  DeviceService(this._bluetoothService);

  final BluetoothService _bluetoothService;
  final StreamController<WearableReading> _readings = StreamController.broadcast();
  final StreamController<String> _status = StreamController.broadcast();
  final Random _random = Random();
  final Map<String, dynamic> _deviceHandles = <String, dynamic>{};

  StreamSubscription<WearableReading>? _nativeReadingsSub;
  StreamSubscription<String>? _nativeStatusSub;
  Timer? _mockReadingTimer;
  DeviceScanResult? _connectedDevice;
  WearableReading? _latestReading;
  bool _mockConnected = false;

  Stream<WearableReading> get readingsStream => _readings.stream;
  Stream<String> get statusStream => _status.stream;
  Stream<int?> get rssiStream => _bluetoothService.rssi;
  Stream<List<BleServiceInfo>> get servicesStream => _bluetoothService.services;
  Stream<fbp.BluetoothAdapterState> get adapterStateStream => _bluetoothService.adapterState;

  DeviceScanResult? get connectedDevice => _connectedDevice;

  Future<List<DeviceScanResult>> scanForDevices() async {
    _status.add('Scanning for nearby devices...');
    final started = await _bluetoothService.startScan();
    if (!started) {
      _status.add('Bluetooth unavailable. Loading mock devices.');
      return _mockDevices();
    }

    final results = await _bluetoothService.scanResults.first.timeout(
      const Duration(seconds: 9),
      onTimeout: () => const <fbp.ScanResult>[],
    );

    final devices = <DeviceScanResult>[];
    _deviceHandles.clear();
    for (final result in results) {
      final id = result.device.remoteId.str;
      _deviceHandles[id] = result.device;
      devices.add(
        DeviceScanResult(
          id: id,
          name: result.device.platformName.isNotEmpty ? result.device.platformName : 'Wearable Device',
          signalStrength: result.rssi,
        ),
      );
    }

    if (devices.isEmpty) {
      _status.add('No nearby devices detected. Loading mock devices.');
      return _mockDevices();
    }

    _status.add('Found ${devices.length} device(s).');
    return devices;
  }

  Future<void> connectDevice(DeviceScanResult device) async {
    _connectedDevice = device;
    _nativeReadingsSub?.cancel();
    _nativeStatusSub?.cancel();

    if (device.isMock || !_deviceHandles.containsKey(device.id)) {
      _mockConnected = true;
      _status.add('Connected to ${device.name} in mock mode.');
      _startMockReadingPump();
      return;
    }

    _mockConnected = false;
    await _bluetoothService.connect(_deviceHandles[device.id]);
    _nativeReadingsSub?.cancel();
    _nativeStatusSub?.cancel();
    _nativeReadingsSub = _bluetoothService.readings.listen((reading) {
      _latestReading = reading;
      _readings.add(reading);
    });
    _nativeStatusSub = _bluetoothService.status.listen(_status.add);
  }

  Future<void> disconnectDevice() async {
    final device = _connectedDevice;
    if (device == null) return;

    if (_mockConnected) {
      _mockReadingTimer?.cancel();
      _mockConnected = false;
      _connectedDevice = null;
      _nativeReadingsSub?.cancel();
      _nativeStatusSub?.cancel();
      _status.add('Mock device disconnected.');
      return;
    }

    final handle = _deviceHandles[device.id];
    if (handle != null) {
      await _bluetoothService.disconnect(handle);
    }
    _nativeReadingsSub?.cancel();
    _nativeStatusSub?.cancel();
    _connectedDevice = null;
    _status.add('Device disconnected.');
  }

  Future<WearableReading> fetchHealthData() async {
    if (_mockConnected || _connectedDevice == null) {
      final reading = _buildMockReading();
      _latestReading = reading;
      _readings.add(reading);
      return reading;
    }

    final reading = await _bluetoothService.readings.first.timeout(
      const Duration(seconds: 4),
      onTimeout: () => _latestReading ?? _buildMockReading(),
    );
    _latestReading = reading;
    _readings.add(reading);
    return reading;
  }

  void dispose() {
    _nativeReadingsSub?.cancel();
    _nativeStatusSub?.cancel();
    _mockReadingTimer?.cancel();
    _readings.close();
    _status.close();
  }

  void _startMockReadingPump() {
    _mockReadingTimer?.cancel();
    final reading = _buildMockReading();
    _latestReading = reading;
    _readings.add(reading);
    _mockReadingTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      final next = _buildMockReading();
      _latestReading = next;
      _readings.add(next);
    });
  }

  WearableReading _buildMockReading() {
    final now = DateTime.now();
    return WearableReading(
      heartRate: 68 + _random.nextInt(18),
      steps: 4200 + _random.nextInt(1800),
      bloodOxygen: 95 + _random.nextInt(4),
      timestamp: now,
    );
  }

  List<DeviceScanResult> _mockDevices() {
    return const [
      DeviceScanResult(
        id: 'mock-watch-1',
        name: 'Health Band Simulator',
        signalStrength: -42,
        isMock: true,
      ),
      DeviceScanResult(
        id: 'mock-watch-2',
        name: 'Cardio Watch Demo',
        signalStrength: -56,
        isMock: true,
      ),
    ];
  }
}
