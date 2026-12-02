import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/app/theme/app_theme.dart';
import 'package:glow/features/auth/presentation/screens/auth_welcome_screen.dart';
import 'package:glow/features/auth/presentation/screens/login_screen.dart';
import 'package:glow/features/auth/presentation/screens/register_screen.dart';
import 'package:glow/features/catalog/presentation/screens/discover_screen.dart';
import 'package:glow/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:glow/features/financial/presentation/screens/employee_dashboard_screen.dart';
import 'package:glow/features/financial/presentation/screens/owner_dashboard_screen.dart';

void main() {
  group('Zero Overflow Verification on Compact Viewport (360x800)', () {
    testWidgets('DiscoverScreen renders on 360x800 with zero overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            home: const DiscoverScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Bom dia,\nDouglas'), findsOneWidget);
      expect(find.text('Todos'), findsOneWidget);
    });

    testWidgets('DashboardScreen renders on 360x800 with zero overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            home: const DashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('PAINEL GESTÃO'), findsOneWidget);
      expect(find.text('Faturamento Líquido'.toUpperCase()), findsOneWidget);
    });

    testWidgets('OwnerDashboardScreen renders on 360x800 with zero overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            home: const OwnerDashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Painel Financeiro'), findsWidgets);
      expect(find.text('FATURAMENTO BRUTO'), findsOneWidget);
      expect(find.text('LÍQUIDO DA EMPRESA'), findsOneWidget);
      expect(find.text('EQUIPE ATIVA'), findsOneWidget);
    });

    testWidgets('EmployeeDashboardScreen renders on 360x800 with zero overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            home: const EmployeeDashboardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Portal Profissional'), findsOneWidget);
      expect(find.text('SALDO DISPONÍVEL (LIBERADO)'), findsOneWidget);
      expect(find.text('SALDO FUTURO BLOQUEADO'), findsOneWidget);
      expect(find.text('Pedir Adiantamento (Vale)'), findsOneWidget);
      expect(find.text('MÉTRICAS DE PERFORMANCE INDIVIDUAL'), findsOneWidget);
    });

    testWidgets('AuthWelcomeScreen renders on 360x800 with zero overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.dark,
            home: const AuthWelcomeScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.text('Criar uma conta'), findsOneWidget);
      expect(find.text('Entrar'), findsOneWidget);
    });

    testWidgets('LoginScreen renders on 360x800 with zero overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            home: const LoginScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.text('Bem-vindo de volta'), findsOneWidget);
      expect(find.text('Entrar'), findsWidgets);
    });

    testWidgets('RegisterScreen renders on 360x800 with zero overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light,
            home: const RegisterScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Criar Conta'), findsOneWidget);
      expect(find.text('Cadastrar'), findsOneWidget);
    });
  });
}

