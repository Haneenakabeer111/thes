import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationsService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _plugin.initialize(settings);
  }

  Future<void> showAbnormalHeartRate(int bpm) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'health_alerts',
        'Health Alerts',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(
      1,
      'Abnormal Heart Rate',
      'Your heart rate is $bpm bpm. Consider resting or contacting help.',
      details,
    );
  }
}

final notificationsProvider = Provider<NotificationsService>((ref) => NotificationsService());
