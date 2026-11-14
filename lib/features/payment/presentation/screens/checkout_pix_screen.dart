import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/database/database_providers.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../booking/presentation/providers/booking_flow_provider.dart';
import '../../domain/usecases/create_pix_charge.dart';

class CheckoutPixScreen extends ConsumerStatefulWidget {
  const CheckoutPixScreen({super.key});

  @override
  ConsumerState<CheckoutPixScreen> createState() => _CheckoutPixScreenState();
}

class _CheckoutPixScreenState extends ConsumerState<CheckoutPixScreen> {
  bool _copied = false;
  bool _isProcessing = false;
  int _remainingSeconds = 600; // 10:00 minutos
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String get _formattedCountdown {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _copyToClipboard(String pixCode) {
    Clipboard.setData(ClipboardData(text: pixCode));
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Código Pix Copia-e-Cola copiado com sucesso!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _confirmPayment(String pixCode) async {
    setState(() => _isProcessing = true);
    final isOffline = ref.read(isOfflineProvider);
    final bookingRecord = ref
        .read(bookingFlowProvider.notifier)
        .confirmCurrentBooking(isOffline: isOffline);

    if (isOffline) {
      await ref
          .read(offlineSyncControllerProvider.notifier)
          .enqueueOperation(
            entity: 'bookings',
            operation: 'CREATE_AND_CONFIRM_PIX',
            payload: {
              ...bookingRecord,
              'pix_payload': pixCode,
            },
          );
    }

    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    setState(() => _isProcessing = false);

    final flow = ref.read(bookingFlowProvider);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              isOffline ? Icons.cloud_upload_outlined : Icons.check_circle,
              color: isOffline ? Colors.orange : Colors.green,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isOffline
                    ? 'Salvo na Fila Offline!'
                    : 'Reserva Confirmada!',
              ),
            ),
          ],
        ),
        content: Text(
          isOffline
              ? 'Modo Avião ativo: seu agendamento e o sinal de ${flow.service.formattedDeposit} foram gravados no banco local SQLite (Drift) e serão sincronizados automaticamente ao reconectar.'
              : 'Seu sinal de ${flow.service.formattedDeposit} via Pix foi compensado. O slot está garantido na agenda de ${flow.salon.name}.',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go(AppRoutes.history);
            },
            child: const Text('Ver Meus Agendamentos'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final flow = ref.watch(bookingFlowProvider);
    final isOffline = ref.watch(isOfflineProvider);
    final dayInfo = BookingFlowState.scheduleDays[flow.selectedDayIndex];

    final pixCode = CreatePixCharge.generateEmvBrCode(
      amountCents: flow.service.depositCents,
      merchantName: flow.salon.name,
      merchantCity: flow.salon.city.split(',').first,
      txid: 'GLOW${flow.service.id.replaceAll('-', '').toUpperCase()}',
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('CHECKOUT PIX'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.schedule),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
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
                      isOffline
                          ? 'MODO OFFLINE (DRIFT SQLITE)'
                          : 'PAGAMENTO INSTANTÂNEO',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const Row(
                    children: [
                      Icon(Icons.lock, size: 14),
                      SizedBox(width: 4),
                      Text('Ambiente Seguro'),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Anti-no-show policy box
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colors.outline.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Taxa Anti-No-Show',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pague 20% do serviço via Pix para assegurar seu slot. O montante é deduzido no atendimento presencial.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Booking Summary & Values breakdown
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colors.outline.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${flow.salon.name} · ${flow.selectedProfessional}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${flow.service.name} (${dayInfo['day']} ${dayInfo['num']}/11 às ${flow.selectedSlotTime})',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Serviço Total:',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          flow.service.formattedPrice,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Sinal Pix (20%):',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          flow.service.formattedDeposit,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Saldo presencial:',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          flow.service.formattedRemaining,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // QR Code Card
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: QrImageView(
                    data: pixCode,
                    version: QrVersions.auto,
                    size: 190.0,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.timer_outlined, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    'Expiração: $_formattedCountdown minutos',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Copy-Paste box
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colors.outline.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  pixCode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
              const SizedBox(height: 14),
              GlowButton(
                label: _copied ? 'Código Pix Copiado!' : 'Copiar Código Pix',
                variant: GlowButtonVariant.secondary,
                icon: _copied ? Icons.check : Icons.copy,
                onPressed: () => _copyToClipboard(pixCode),
              ),
              const SizedBox(height: 12),
              GlowButton(
                label: 'Confirmar Pagamento (Simular)',
                isLoading: _isProcessing,
                icon: Icons.check_circle_outline,
                onPressed: () => _confirmPayment(pixCode),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
