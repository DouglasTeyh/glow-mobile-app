import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_placeholder_screen.dart';

class ScheduleSelectionScreen extends StatelessWidget {
  const ScheduleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPlaceholderScreen(
      code: 'TELA 07',
      title: 'Data e horário',
      description:
          'Matriz dinâmica de slots que impede duplo agendamento e calcula '
          'horários livres conforme a duração do procedimento.',
      icon: Icons.event_available_outlined,
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.checkout),
          child: const Text('Avançar para o sinal Pix'),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.service),
          child: const Text('Voltar ao serviço'),
        ),
      ],
    );
  }
}
