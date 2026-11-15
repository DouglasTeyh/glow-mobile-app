import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/features/financial/presentation/screens/employee_dashboard_screen.dart';
import 'package:glow/features/financial/presentation/screens/owner_dashboard_screen.dart';
import 'package:glow/features/financial/presentation/widgets/team_notification_center_sheet.dart';

void main() {
  testWidgets('OwnerDashboardScreen exibe metricas gerais, equipe e vale pendente', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: OwnerDashboardScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('PAINEL FINANCEIRO & GESTÃO'), findsOneWidget);
    expect(find.text('FATURAMENTO BRUTO'), findsOneWidget);
    expect(find.text('LÍQUIDO DA EMPRESA'), findsOneWidget);
    expect(find.text('LUCRO REAL DO DONO'), findsOneWidget);
    expect(find.text('PERFORMANCE & SALDOS DA EQUIPE'), findsOneWidget);
    expect(find.text('Lucas P.'), findsWidgets);
    expect(find.text('Carla M.'), findsWidgets);
    expect(find.textContaining('PAGAR FUNCIONÁRIO'), findsWidgets);
  });

  testWidgets('EmployeeDashboardScreen exibe saldos, metricas e botao de adiantamento', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: EmployeeDashboardScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('PORTAL DO PROFISSIONAL'), findsOneWidget);
    expect(find.text('SALDO DISPONÍVEL (LIBERADO)'), findsOneWidget);
    expect(find.text('SALDO FUTURO BLOQUEADO'), findsOneWidget);
    expect(find.text('Pedir Adiantamento (Vale)'), findsOneWidget);
    expect(find.text('Bloquear Horário'), findsOneWidget);
    expect(find.text('MÉTRICAS DE PERFORMANCE INDIVIDUAL'), findsOneWidget);
  });

  testWidgets('TeamNotificationCenterSheet lista notificacoes da equipe', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: TeamNotificationCenterSheet()),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('CENTRAL DE NOTIFICAÇÕES'), findsOneWidget);
    expect(find.text('Novo Agendamento Confirmado'), findsOneWidget);
    expect(find.text('Fechamento de Ciclo de Repasse'), findsOneWidget);
  });
}

