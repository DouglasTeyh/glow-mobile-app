import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationLog {
  final int id;
  final String title;
  final String body;
  final DateTime? scheduledDate;

  const NotificationLog({
    required this.id,
    required this.title,
    required this.body,
    this.scheduledDate,
  });
}

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin;
  final List<NotificationLog> sentNotifications = [];
  final List<NotificationLog> scheduledNotifications = [];
  bool _initialized = false;

  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
        macOS: darwinSettings,
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (_) {}
  }

  Future<void> showBookingConfirmation({
    required String salonName,
    required String serviceName,
    required String dateTime,
    required bool isDeposit,
    required String amount,
  }) async {
    final title = 'GLOW • Agendamento Confirmado';
    final paymentStatus = isDeposit
        ? 'Sinal 20% Anti-No-Show (R\$ $amount)'
        : 'Pagamento Integral 100% (R\$ $amount)';
    final body = '$serviceName em $salonName às $dateTime. Status: $paymentStatus.';
    final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    sentNotifications.add(NotificationLog(
      id: id,
      title: title,
      body: body,
    ));

    try {
      const androidDetails = AndroidNotificationDetails(
        'glow_bookings',
        'GLOW Agendamentos',
        importance: Importance.max,
        priority: Priority.high,
      );
      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      const details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
        macOS: darwinDetails,
      );
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (_) {}
  }

  Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    sentNotifications.add(NotificationLog(
      id: id,
      title: title,
      body: body,
    ));

    try {
      const androidDetails = AndroidNotificationDetails(
        'glow_alerts',
        'GLOW Notificações',
        importance: Importance.max,
        priority: Priority.high,
      );
      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      const details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
        macOS: darwinDetails,
      );
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: details,
      );
    } catch (_) {}
  }

  Future<void> scheduleAppointmentReminder({
    required int id,
    required String salonName,
    required String serviceName,
    required DateTime appointmentTime,
  }) async {
    final reminderTime = appointmentTime.subtract(const Duration(hours: 2));
    final title = 'GLOW • Lembrete de Agendamento';
    final body =
        'Seu agendamento de $serviceName em $salonName é em 2 horas. Cancelamentos após esse prazo retêm a garantia anti-no-show.';

    scheduledNotifications.add(NotificationLog(
      id: id,
      title: title,
      body: body,
      scheduledDate: reminderTime,
    ));

    if (reminderTime.isBefore(DateTime.now())) return;

    try {
      await initialize();
      final tzTime = tz.TZDateTime.from(reminderTime, tz.local);
      const androidDetails = AndroidNotificationDetails(
        'glow_reminders',
        'GLOW Lembretes',
        importance: Importance.high,
        priority: Priority.high,
      );
      const darwinDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );
      const details = NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
        macOS: darwinDetails,
      );
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzTime,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (_) {}
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService();
  service.initialize();
  return service;
});
