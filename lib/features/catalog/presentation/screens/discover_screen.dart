import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_placeholder_screen.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPlaceholderScreen(
      code: 'TELA 04',
      title: 'Descobrir salões',
      description:
          'Feed com mapa OpenStreetMap e lista de estabelecimentos abertos '
          'por raio geográfico calculado com PostGIS.',
      icon: Icons.explore_outlined,
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.salon),
          child: const Text('Abrir Studio Noir Beleza'),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.profile),
          child: const Text('Meu perfil'),
        ),
      ],
    );
  }
}
