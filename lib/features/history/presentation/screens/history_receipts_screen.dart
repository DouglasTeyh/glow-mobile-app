import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_placeholder_screen.dart';

class HistoryReceiptsScreen extends StatelessWidget {
  const HistoryReceiptsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPlaceholderScreen(
      code: 'TELA 11',
      title: 'Histórico e recibos',
      description:
          'Atendimentos anteriores, comprovantes fiscais em PDF e '
          'avaliação com notas e comentários do cliente.',
      icon: Icons.receipt_long_outlined,
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.discover),
          child: const Text('Agendar novamente'),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.profile),
          child: const Text('Abrir perfil'),
        ),
      ],
    );
  }
}
