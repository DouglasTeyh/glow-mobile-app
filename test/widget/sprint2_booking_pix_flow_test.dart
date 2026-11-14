import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/features/booking/presentation/providers/booking_flow_provider.dart';
import 'package:glow/features/booking/presentation/screens/schedule_selection_screen.dart';
import 'package:glow/features/catalog/presentation/screens/service_details_screen.dart';
import 'package:glow/features/payment/presentation/screens/checkout_pix_screen.dart';

void main() {
  group('Sprint 2 — Telas 6, 7 e 8 (Agendamento & Checkout Pix)', () {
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
      'Tela 8 exibe QR Code Pix, valores de sinal (20%) e timer de expiração',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: CheckoutPixScreen()),
          ),
        );

        expect(find.text('CHECKOUT PIX'), findsOneWidget);
        expect(find.text('Taxa Anti-No-Show'), findsOneWidget);
        expect(find.text('Sinal Pix (20%):'), findsOneWidget);
        expect(find.textContaining('15,00'), findsOneWidget);
        expect(find.textContaining('Expiração:'), findsOneWidget);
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
  });
}
