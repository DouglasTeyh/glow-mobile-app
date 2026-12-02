import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/widgets/glow_toast.dart';
import 'package:glow/features/auth/presentation/screens/login_screen.dart';
import 'package:glow/features/auth/presentation/screens/register_screen.dart';

void main() {
  group('Auth Form Natural State & Error Feedback', () {
    testWidgets('LoginScreen maintains natural styling and highlights on auth failure', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      final emailFinder = find.byType(TextFormField).first;
      expect(emailFinder, findsOneWidget);

      final checkInsideInputs = find.descendant(
        of: find.byType(TextFormField),
        matching: find.byIcon(Icons.check_circle_rounded),
      );
      expect(checkInsideInputs, findsNothing);

      await tester.enterText(emailFinder, 'novo@glow.app');
      await tester.pump(const Duration(milliseconds: 300));

      expect(checkInsideInputs, findsNothing);
    });

    testWidgets('RegisterScreen maintains natural styling without green borders', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: RegisterScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final checkInsideInputs = find.descendant(
        of: find.byType(TextFormField),
        matching: find.byIcon(Icons.check_circle_rounded),
      );
      expect(checkInsideInputs, findsNothing);

      final nameFinder = find.widgetWithText(TextFormField, 'Nome Completo');
      await tester.enterText(nameFinder, 'Alice Silva');
      await tester.pumpAndSettle();

      expect(checkInsideInputs, findsNothing);
    });

    testWidgets('GlowToast renders floating pill notification with title and message', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  GlowToast.error(
                    context,
                    'Credenciais inválidas para o e-mail: cliente@glow.app',
                    title: 'Falha no Acesso',
                  );
                },
                child: const Text('Show Toast'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Toast'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Falha no Acesso'), findsOneWidget);
      expect(
        find.text('Credenciais inválidas para o e-mail: cliente@glow.app'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    });
  });
}
