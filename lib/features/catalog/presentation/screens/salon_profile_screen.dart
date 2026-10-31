import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_placeholder_screen.dart';

class SalonProfileScreen extends StatelessWidget {
  const SalonProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPlaceholderScreen(
      code: 'TELA 05',
      title: 'Studio Noir Beleza',
      description:
          'Portfólio visual, horários, endereço com rota externa, mapa '
          'interativo e catálogo completo de serviços do salão.',
      icon: Icons.storefront_outlined,
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.service),
          child: const Text('Ver serviços'),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.discover),
          child: const Text('Voltar para descoberta'),
        ),
      ],
    );
  }
}
