import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_placeholder_screen.dart';

class ProfileQrCodesScreen extends StatelessWidget {
  const ProfileQrCodesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPlaceholderScreen(
      code: 'TELA 12',
      title: 'Perfil e QR Codes',
      description:
          'Edição de dados, alternância de tema, encerramento seguro da '
          'sessão e geração de QR Codes estáticos para balcão e totens.',
      icon: Icons.person_outline,
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.login),
          child: const Text('Encerrar sessão'),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.dashboard),
          child: const Text('Voltar ao painel'),
        ),
      ],
    );
  }
}
