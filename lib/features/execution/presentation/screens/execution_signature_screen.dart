import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_placeholder_screen.dart';

class ExecutionSignatureScreen extends StatelessWidget {
  const ExecutionSignatureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPlaceholderScreen(
      code: 'TELA 10',
      title: 'Execução e assinatura',
      description:
          'Anotações técnicas do atendimento, fotos do procedimento e '
          'coleta da assinatura digital touch na tela do dispositivo.',
      icon: Icons.draw_outlined,
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.history),
          child: const Text('Concluir e gerar comprovante'),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.scanner),
          child: const Text('Voltar ao check-in'),
        ),
      ],
    );
  }
}
