import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../booking/presentation/providers/booking_flow_provider.dart';

class QrScannerScreen extends ConsumerStatefulWidget {
  const QrScannerScreen({super.key});

  @override
  ConsumerState<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends ConsumerState<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
  );
  bool _torchEnabled = false;
  bool _isProcessing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;
    final barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final code = barcodes.first.rawValue ?? '';
      _confirmCheckin(code);
    }
  }

  void _confirmCheckin(String code) {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    ref.read(bookingFlowProvider.notifier).completeLastBooking();

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.verified, color: Theme.of(ctx).colorScheme.primary),
            const SizedBox(width: 8),
            const Text('Check-in Confirmado!'),
          ],
        ),
        content: Text(
          'Presença validada com sucesso no balcão.\nCódigo: ${code.isNotEmpty ? code : "GLOW-BALCAO-001"}\nO status do agendamento foi atualizado para "Em Atendimento".',
        ),
        actions: [
          Semantics(
            label: 'Acompanhar execução e atendimento',
            button: true,
            child: Tooltip(
              message: 'Ir para tela de execução da ordem de serviço',
              child: FilledButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.go(AppRoutes.execution);
                },
                child: const Text('Acompanhar Atendimento'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('VALIDAR CHECK-IN'),
        leading: Semantics(
          label: 'Voltar para Descoberta de Salões',
          button: true,
          child: Tooltip(
            message: 'Voltar',
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go(AppRoutes.discover),
            ),
          ),
        ),
        actions: [
          Semantics(
            label: _torchEnabled ? 'Desativar lanterna' : 'Ativar lanterna',
            button: true,
            child: Tooltip(
              message: _torchEnabled ? 'Desligar flash' : 'Ligar flash',
              child: IconButton(
                icon: Icon(_torchEnabled ? Icons.flash_on : Icons.flash_off),
                onPressed: () {
                  _controller.toggleTorch();
                  setState(() => _torchEnabled = !_torchEnabled);
                },
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'CHECK-IN DIGITAL',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  Text(
                    'Câmera Ativa',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Aponte a câmera para o QR Code fixado no balcão do estabelecimento para validar sua chegada.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colors.outline.withValues(alpha: 0.4),
                    width: 2,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    MobileScanner(
                      controller: _controller,
                      onDetect: _onDetect,
                      errorBuilder: (context, error) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.camera_alt_outlined,
                                  size: 48,
                                  color: Colors.white70,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Câmera em modo simulação',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Utilize o botão abaixo para testar a validação de presença.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Semantics(
                    label: 'Validar presença via QR Code de balcão',
                    button: true,
                    child: Tooltip(
                      message: 'Confirmar check-in presencial no salão',
                      child: GlowButton(
                        label: 'Simular Leitura do QR de Balcão',
                        icon: Icons.qr_code_scanner,
                        onPressed: () =>
                            _confirmCheckin('GLOW-BALCAO-STUDIO-NOIR-140'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Semantics(
                    label: 'Voltar à descoberta de salões',
                    button: true,
                    child: Tooltip(
                      message: 'Retornar para tela inicial de busca',
                      child: TextButton(
                        onPressed: () => context.go(AppRoutes.discover),
                        child: const Text('Voltar à Descoberta'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
