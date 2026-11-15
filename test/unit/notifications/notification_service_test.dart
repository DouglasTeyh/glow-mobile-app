import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/notifications/notification_service.dart';

void main() {
  group('NotificationService (RF15)', () {
    test('showBookingConfirmation registra notificacao imediata com sinal 20%', () async {
      final service = NotificationService();
      await service.showBookingConfirmation(
        salonName: 'Studio Noir',
        serviceName: 'Corte Degradê',
        dateTime: '03/11 às 14:00',
        isDeposit: true,
        amount: '15,00',
      );

      expect(service.sentNotifications.length, 1);
      final notif = service.sentNotifications.first;
      expect(notif.title, 'GLOW • Agendamento Confirmado');
      expect(notif.body, contains('Studio Noir'));
      expect(notif.body, contains('Corte Degradê'));
      expect(notif.body, contains('Sinal 20% Anti-No-Show (R\$ 15,00)'));
    });

    test('showBookingConfirmation registra notificacao imediata com pagamento integral 100%', () async {
      final service = NotificationService();
      await service.showBookingConfirmation(
        salonName: 'Barber Club',
        serviceName: 'Barba Terapia',
        dateTime: '05/11 às 16:30',
        isDeposit: false,
        amount: '60,00',
      );

      expect(service.sentNotifications.length, 1);
      final notif = service.sentNotifications.first;
      expect(notif.title, 'GLOW • Agendamento Confirmado');
      expect(notif.body, contains('Barber Club'));
      expect(notif.body, contains('Barba Terapia'));
      expect(notif.body, contains('Pagamento Integral 100% (R\$ 60,00)'));
    });

    test('scheduleAppointmentReminder agenda lembrete 2 horas antes com aviso anti-no-show', () async {
      final service = NotificationService();
      final appointmentTime = DateTime.now().add(const Duration(hours: 5));

      await service.scheduleAppointmentReminder(
        id: 12345,
        salonName: 'Studio Noir',
        serviceName: 'Corte Degradê',
        appointmentTime: appointmentTime,
      );

      expect(service.scheduledNotifications.length, 1);
      final reminder = service.scheduledNotifications.first;
      expect(reminder.id, 12345);
      expect(reminder.title, 'GLOW • Lembrete de Agendamento');
      expect(reminder.body, contains('Studio Noir'));
      expect(reminder.body, contains('em 2 horas'));
      expect(reminder.body, contains('anti-no-show'));
      expect(
        reminder.scheduledDate!.difference(appointmentTime).inHours,
        -2,
      );
    });

    test('notificationServiceProvider inicializa sem erros', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final service = container.read(notificationServiceProvider);
      expect(service, isNotNull);
    });
  });
}

