import 'package:flutter_local_notifications/flutter_local_notifications.dart';

abstract final class GlowNotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> ensureInitialized() async {
    if (_initialized) return;
    try {
      const ios = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      await _plugin.initialize(
        settings: const InitializationSettings(iOS: ios, android: android),
      );
      await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      _initialized = true;
    } catch (_) {}
  }

  static Future<void> showWelcomeNotification(String firstName) async {
    try {
      await ensureInitialized();
      const details = NotificationDetails(
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
          presentList: true,
          presentBadge: true,
          presentSound: true,
        ),
        android: AndroidNotificationDetails(
          'glow_welcome',
          'Boas-vindas GLOW',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _plugin.show(
        id: 1001,
        title: 'Bem-vindo ao GLOW, $firstName!',
        body: 'Que bom ter você por aqui. Explore salões e agende seu horário.',
        notificationDetails: details,
      );
    } catch (_) {}
  }
}
