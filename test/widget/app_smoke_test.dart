import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/app/app.dart';

void main() {
  testWidgets('renderiza a tela de login do GLOW', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: GlowApp()));
    await tester.pumpAndSettle();

    expect(find.text('TELA 01'), findsOneWidget);
    expect(find.text('Entrar'), findsWidgets);
    expect(find.text('Esqueci minha senha'), findsOneWidget);
  });
}
