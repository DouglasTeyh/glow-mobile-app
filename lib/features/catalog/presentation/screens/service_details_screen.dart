import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_placeholder_screen.dart';

class ServiceDetailsScreen extends StatelessWidget {
  const ServiceDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPlaceholderScreen(
      code: 'TELA 06',
      title: 'Corte + Escova',
      description:
          'Duração tabelada, preço em reais, profissionais capacitados e '
          'políticas de cancelamento com retenção do sinal.',
      icon: Icons.content_cut_outlined,
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.schedule),
          child: const Text('Escolher horário'),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.salon),
          child: const Text('Voltar ao salão'),
        ),
      ],
    );
  }
}
