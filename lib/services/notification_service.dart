/*import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await notificationsPlugin.initialize(settings);
  }

  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'canal_importante',
          'Notificaciones Generales',
          importance: Importance.high,
          priority: Priority.high,
        );
    const NotificationDetails generalNotificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await notificationsPlugin.show(0, title, body, generalNotificationDetails);
  }
}
*/
