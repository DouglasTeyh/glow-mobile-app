import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_placeholder_screen.dart';

class CheckoutPixScreen extends StatelessWidget {
  const CheckoutPixScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPlaceholderScreen(
      code: 'TELA 08',
      title: 'Checkout e sinal Pix',
      description:
          'Resumo financeiro com retenção anti-no-show, QR Code dinâmico '
          'e código Pix Copia-e-Cola com expiração de 10 minutos.',
      icon: Icons.qr_code_2_outlined,
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.scanner),
          child: const Text('Realizar check-in'),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.history),
          child: const Text('Ir para histórico'),
        ),
      ],
    );
  }
}
