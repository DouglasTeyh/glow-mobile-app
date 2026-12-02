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
    autoStart: false,
  );
  bool _torchEnabled = false;
  bool _isProcessing = false;
  bool _cameraStarted = false;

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

  Future<void> _startCamera() async {
    try {
      await _controller.start();
      if (mounted) {
        setState(() => _cameraStarted = true);
      }
    } catch (_) {}
  }

  void _confirmCheckin(String code) {
    if (_isProcessing) return;

    final checkedIn =
        ref.read(bookingFlowProvider.notifier).checkInLastBooking();
    if (!checkedIn) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Nenhum agendamento ativo'),
          content: const Text(
            'Você precisa ter um agendamento confirmado para validar o check-in.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Fechar'),
            ),
          ],
        ),
      );
      return;
    }

    setState(() => _isProcessing = true);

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
        title: const Text('Validar Check-in'),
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
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Check-in Digital',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.1,
                      ),
                    ),
                  ),
                  Text(
                    _cameraStarted ? 'Câmera Ativa' : 'Leitor Óptico',
                    style: theme.textTheme.labelMedium?.copyWith(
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
                  color: const Color(0xFF242424),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colors.outline,
                    width: 1.5,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (_cameraStarted)
                      MobileScanner(
                        controller: _controller,
                        onDetect: _onDetect,
                      )
                    else
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.qr_code_scanner_rounded,
                                size: 54,
                                color: Colors.white,
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Visor Óptico Pronto',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Ative a câmera física ou valide instantaneamente o código do balcão abaixo.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.72),
                                  fontSize: 13.5,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 16),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: BorderSide(
                                    color: Colors.white.withValues(alpha: 0.35),
                                  ),
                                ),
                                onPressed: _startCamera,
                                icon: const Icon(Icons.camera_alt_outlined, size: 18),
                                label: const Text('Ativar Câmera Física'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    IgnorePointer(
                      child: Container(
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.45),
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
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
                  GlowButton(
                    label: 'Simular Leitura do QR de Balcão',
                    icon: Icons.qr_code_scanner,
                    onPressed: () =>
                        _confirmCheckin('GLOW-BALCAO-STUDIO-NOIR-140'),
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
