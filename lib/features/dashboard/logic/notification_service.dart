import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:ai_health_app/data/models/daily_summary.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  static Future<void> showSugarLimitAlert(DailySummary summary) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'sugar_limit',
        'Batas Gula',
        channelDescription: 'Notifikasi batas konsumsi gula harian',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    final consumed = summary.totalGulaGram.toStringAsFixed(1);
    final limit = summary.batasGulaGram.toStringAsFixed(1);
    await _plugin.show(
      1,
      'Batas Gula Terlampaui!',
      'Kamu sudah mengonsumsi ${consumed}g gula hari ini (batas: ${limit}g)',
      details,
    );
  }
}
