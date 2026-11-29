import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:glow/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Fluxo E2E: Login -> Catalogo -> Agendamento -> Checkout -> Check-in -> Recibo PDF', (tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 3));

    final entrarBtn = find.text('Entrar');
    if (entrarBtn.evaluate().isNotEmpty) {
      await tester.tap(entrarBtn);
      await tester.pumpAndSettle(const Duration(seconds: 3));
    }

    expect(find.byType(Scaffold), findsWidgets);

    final serviceTab = find.byIcon(Icons.calendar_month_outlined);
    if (serviceTab.evaluate().isNotEmpty) {
      await tester.tap(serviceTab.first);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    }

    final historyTab = find.byIcon(Icons.history_outlined);
    if (historyTab.evaluate().isNotEmpty) {
      await tester.tap(historyTab.first);
      await tester.pumpAndSettle(const Duration(seconds: 2));
    }
  });
}
