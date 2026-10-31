import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_placeholder_screen.dart';

class QrScannerScreen extends StatelessWidget {
  const QrScannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GlowPlaceholderScreen(
      code: 'TELA 09',
      title: 'Leitor de QR Code',
      description:
          'Leitura ótica do código de balcão via mobile_scanner para '
          'registrar o check-in presencial do cliente no estabelecimento.',
      icon: Icons.qr_code_scanner_outlined,
      actions: [
        FilledButton(
          onPressed: () => context.go(AppRoutes.execution),
          child: const Text('Simular check-in confirmado'),
        ),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.checkout),
          child: const Text('Voltar ao checkout'),
        ),
      ],
    );
  }
}
