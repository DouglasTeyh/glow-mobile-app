import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/database/app_database.dart';
import 'package:glow/core/database/database_providers.dart';
import 'package:glow/core/notifications/notification_service.dart';
import 'package:glow/features/booking/presentation/providers/booking_flow_provider.dart';
import 'package:glow/features/booking/presentation/screens/schedule_selection_screen.dart';
import 'package:glow/features/catalog/presentation/screens/service_details_screen.dart';
import 'package:glow/features/payment/presentation/screens/checkout_pix_screen.dart';

void main() {
  group('Sprint 2 — Telas 6, 7 e 8 (Agendamento & Checkout Asaas Split)', () {
    testWidgets('Tela 6 exibe detalhes do serviço e sinal anti-no-show de 20%', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: ServiceDetailsScreen()),
        ),
      );

      expect(find.text('DETALHES DO SERVIÇO'), findsOneWidget);
      expect(find.text('45 minutos'), findsOneWidget);
      expect(find.textContaining('75,00'), findsOneWidget);
      expect(find.textContaining('15,00'), findsOneWidget);
    });

    testWidgets(
      'Tela 7 renderiza matriz de slots sem sobreposição e permite trocar profissional',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: ScheduleSelectionScreen()),
          ),
        );

        expect(find.text('HORÁRIOS DISPONÍVEIS'), findsOneWidget);
        expect(find.text('GRADE DE SLOTS VAGOS'), findsOneWidget);
        expect(find.text('09:00'), findsOneWidget);
        expect(find.text('Carla M.'), findsOneWidget);

        await tester.tap(find.text('Carla M.'));
        await tester.pump();
      },
    );

    testWidgets(
      'Tela 8 exibe seletor de modalidade, forma de pagamento, valores e QR Code',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: CheckoutPixScreen()),
          ),
        );

        expect(find.text('CHECKOUT & PAGAMENTO'), findsOneWidget);
        expect(find.text('Sinal Anti-No-Show (20%)'), findsOneWidget);
        expect(find.text('Pagamento Integral (100%)'), findsOneWidget);
        expect(find.text('Pix Instantâneo'), findsOneWidget);
        expect(find.text('Cartão (Crédito)'), findsOneWidget);
        expect(find.textContaining('15,00'), findsWidgets);
        expect(find.textContaining('Expiração:'), findsOneWidget);

        await tester.tap(find.text('Cartão (Crédito)'));
        await tester.pump();
        expect(find.text('DADOS DO CARTÃO'), findsOneWidget);

        await tester.tap(find.text('Pagamento Integral (100%)'));
        await tester.pump();
        expect(find.textContaining('75,00'), findsWidgets);
      },
    );

    test(
      'confirmCurrentBooking bloqueia o slot reservado impedindo duplo agendamento',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(bookingFlowProvider.notifier);
        notifier.selectSlotTime('10:30');

        final slotsBefore = container
            .read(bookingFlowProvider)
            .computeCurrentSlots();
        expect(
          slotsBefore.firstWhere((s) => s.time == '10:30').available,
          isTrue,
        );

        notifier.confirmCurrentBooking(isOffline: true);

        final slotsAfter = container
            .read(bookingFlowProvider)
            .computeCurrentSlots();
        expect(
          slotsAfter.firstWhere((s) => s.time == '10:30').available,
          isFalse,
        );
      },
    );

    testWidgets(
      'confirmar pagamento dispara notificacao imediata e agenda lembrete (RF15)',
      (tester) async {
        final notifService = NotificationService();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              notificationServiceProvider.overrideWithValue(notifService),
              isOfflineProvider.overrideWithValue(true),
              appDatabaseProvider.overrideWith((ref) {
                final db = AppDatabase.forTesting(NativeDatabase.memory());
                ref.onDispose(db.close);
                return db;
              }),
            ],
            child: const MaterialApp(home: CheckoutPixScreen()),
          ),
        );

        final btnFinder = find.textContaining('Confirmar Pagamento');
        expect(btnFinder, findsOneWidget);
        await tester.ensureVisible(btnFinder);
        await tester.tap(btnFinder);
        await tester.pump();
        await tester.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 200));
        });
        await tester.pump(const Duration(milliseconds: 500));

        expect(notifService.sentNotifications.length, 1);
        expect(
          notifService.sentNotifications.first.title,
          'GLOW • Agendamento Confirmado',
        );
        expect(notifService.scheduledNotifications.length, 1);
        expect(
          notifService.scheduledNotifications.first.title,
          'GLOW • Lembrete de Agendamento',
        );
      },
    );
  });
}
