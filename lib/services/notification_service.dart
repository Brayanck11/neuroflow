// lib/services/notification_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) {},
    );
  }

  static Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    await _plugin.cancelAll();

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local, now.year, now.month, now.day, hour, minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'neuroflow_daily',
        'Recordatorio Diario',
        channelDescription: 'Recordatorio para entrenar tu cerebro',
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(
          '¡Tu cerebro te espera! Completa el reto de hoy y mantén tu racha. 🔥',
        ),
      ),
    );

    await _plugin.zonedSchedule(
      0,
      '⚡ NeuroFlow — ¡Hora de entrenar!',
      '¡Tu cerebro te espera! Mantén tu racha activa. 🔥',
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  static Future<void> showInstant(String title, String body) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'neuroflow_instant',
        'Logros',
        channelDescription: 'Notificaciones de logros',
        importance: Importance.defaultImportance,
      ),
    );
    await _plugin.show(1, title, body, details);
  }
}
