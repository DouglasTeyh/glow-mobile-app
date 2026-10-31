import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_placeholder_screen.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPlaceholderScreen(
      code: 'TELA 02',
      title: 'Recuperar senha',
      description:
          'Formulário validado que dispara o e-mail de redefinição '
          'via Supabase Auth com feedback visual de sucesso.',
      icon: Icons.mark_email_read_outlined,
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.login),
          child: const Text('Voltar para o login'),
        ),
      ],
    );
  }
}
