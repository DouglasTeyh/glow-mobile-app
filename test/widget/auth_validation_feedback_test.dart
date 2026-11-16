import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/widgets/glow_toast.dart';
import 'package:glow/features/auth/presentation/screens/login_screen.dart';
import 'package:glow/features/auth/presentation/screens/register_screen.dart';

void main() {
  group('Auth Form Dynamic Validation Feedback', () {
    testWidgets('LoginScreen updates colors dynamically based on validity', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: LoginScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final emailFinder = find.byType(TextFormField).first;
      expect(emailFinder, findsOneWidget);

      await tester.enterText(emailFinder, 'invalido');
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.error_outline_rounded), findsWidgets);

      await tester.enterText(emailFinder, 'novo@glow.app');
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_circle_rounded), findsWidgets);
    });

    testWidgets('RegisterScreen provides instant green/red feedback', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: RegisterScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final nameFinder = find.widgetWithText(TextFormField, 'Nome Completo');
      await tester.enterText(nameFinder, 'Al');
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.error_outline_rounded), findsWidgets);

      await tester.enterText(nameFinder, 'Alice Silva');
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle_rounded), findsWidgets);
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
