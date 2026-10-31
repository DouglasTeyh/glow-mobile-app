import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_placeholder_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPlaceholderScreen(
      code: 'TELA 01',
      title: 'Entrar',
      description:
          'Autenticação por e-mail e senha ou Google Sign-In, com sessão '
          'roteada conforme o perfil do usuário.',
      icon: Icons.lock_outline,
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.discover),
          child: const Text('Entrar'),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.forgotPassword),
          child: const Text('Esqueci minha senha'),
        ),
        TextButton(
          onPressed: () => context.go(AppRoutes.dashboard),
          child: const Text('Acessar painel gerencial'),
        ),
      ],
    );
  }
}
