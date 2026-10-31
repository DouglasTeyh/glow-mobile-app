import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_placeholder_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPlaceholderScreen(
      code: 'TELA 03',
      title: 'Painel gerencial',
      description:
          'Resumo diário de agendamentos, faturamento líquido, taxa de '
          'ocupação e status da fila de sincronização offline.',
      icon: Icons.insights_outlined,
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.discover),
          child: const Text('Abrir descoberta'),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.history),
          child: const Text('Ver histórico'),
        ),
      ],
    );
  }
}
