import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/app/app.dart';

void main() {
  testWidgets('renderiza a tela de boas-vindas do Glow', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: GlowApp()));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Entrar'), findsWidgets);
    expect(find.text('Criar uma conta'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });
}
