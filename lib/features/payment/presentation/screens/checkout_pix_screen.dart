import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/database/database_providers.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/glow_toast.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../booking/presentation/providers/booking_flow_provider.dart';
import '../../domain/entities/checkout_quote.dart';
import '../../domain/usecases/create_pix_charge.dart';
import '../providers/payment_providers.dart';

class CheckoutPixScreen extends ConsumerStatefulWidget {
  const CheckoutPixScreen({super.key});

  @override
  ConsumerState<CheckoutPixScreen> createState() => _CheckoutPixScreenState();
}

class _CheckoutPixScreenState extends ConsumerState<CheckoutPixScreen> {
  PaymentScope _scope = PaymentScope.deposit20Percent;
  CheckoutPaymentMethod _method = CheckoutPaymentMethod.pix;
  int _installments = 1;
  bool _showSplitBreakdown = false;

  bool _copied = false;
  bool _isProcessing = false;
  int _remainingSeconds = 600;
  Timer? _countdownTimer;
  String? _serverPixCode;

  final _cardNumberController = TextEditingController();
  final _cardHolderController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvvController = TextEditingController();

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
    _cardNumberController.dispose();
    _cardHolderController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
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
    GlowToast.success(
      context,
      'Código Pix Copia-e-Cola copiado com sucesso!',
      title: 'Pix Copiado',
    );
  }

  Future<void> _processPayment(CheckoutQuote quote, String pixCode) async {
    setState(() => _isProcessing = true);
    final isOffline = ref.read(isOfflineProvider);
    final flow = ref.read(bookingFlowProvider);
    final profile = ref.read(authActiveUserProfileProvider);

    final bookingId = 'bk-${DateTime.now().millisecondsSinceEpoch}';
    final bookingDate = BookingFlowState.dateForIndex(flow.selectedDayIndex);
    final dayInfo = BookingFlowState.scheduleDays[flow.selectedDayIndex];

    if (!isOffline) {
      final customerName = profile?.fullName.trim() ?? '';
      final customerEmail = profile?.email.trim() ?? '';
      final customerCpf = profile?.cpfCnpj.replaceAll(RegExp(r'[^0-9]'), '') ?? '';

      if (customerName.isEmpty || customerEmail.isEmpty || customerCpf.length != 11) {
        setState(() => _isProcessing = false);
        if (!mounted) return;
        await _showPaymentError(
          'Complete seu perfil (nome, e-mail e CPF) antes de concluir o pagamento.',
        );
        return;
      }

      final glowApi = ref.read(glowApiPaymentDataSourceProvider);
      final salonWalletId =
          await glowApi.fetchSalonWalletId(flow.salon.id) ?? 'NO_SPLIT';
      final response = await glowApi.checkout(
        bookingId: bookingId,
        establishmentId: flow.salon.id,
        salonWalletId: salonWalletId,
        salonName: flow.salon.name,
        bookingDate: dayInfo['iso'],
        bookingTime: flow.selectedSlotTime,
        serviceId: flow.service.id,
        serviceName: flow.service.name,
        customerName: customerName,
        customerEmail: customerEmail,
        customerCpfCnpj: customerCpf,
        totalServiceCents: flow.service.priceCents,
        scope: _scope,
        method: _method,
        mode: FeePayerMode.absorbedBySalon,
        installments: _installments,
        cardData: _method == CheckoutPaymentMethod.card
            ? {
                'holderName': _cardHolderController.text.trim(),
                'number': _cardNumberController.text.replaceAll(' ', ''),
                'expiryMonth': _cardExpiryController.text.split('/').first.trim(),
                'expiryYear': _cardExpiryController.text.contains('/')
                    ? '20${_cardExpiryController.text.split('/').last.trim()}'
                    : '',
                'ccv': _cardCvvController.text.trim(),
              }
            : null,
      );

      if (response == null) {
        setState(() => _isProcessing = false);
        if (!mounted) return;
        await _showPaymentError(
          'Não foi possível processar o pagamento agora. Nenhuma reserva foi criada. Tente novamente.',
        );
        return;
      }

      final status = (response['status']?.toString() ?? '').toUpperCase();
      final confirmed = status == 'CONFIRMED' ||
          status == 'RECEIVED' ||
          status == 'RECEIVED_IN_CASH';
      final pix = response['pix'];
      if (pix is Map && pix['payload'] != null) {
        final payload = pix['payload'].toString();
        if (payload.isNotEmpty) {
          setState(() => _serverPixCode = payload);
        }
      }

      final bookingRecord = ref
          .read(bookingFlowProvider.notifier)
          .confirmCurrentBooking(
            isOffline: false,
            bookingId: bookingId,
            status: confirmed ? 'Confirmado' : 'Aguardando Pagamento',
            paymentId: response['paymentId']?.toString(),
            establishmentId: flow.salon.id,
          );

      await _scheduleReminder(
        bookingRecord: bookingRecord,
        flow: flow,
        quote: quote,
        bookingDate: bookingDate,
        dayInfo: dayInfo,
      );

      setState(() => _isProcessing = false);
      if (!mounted) return;
      await _showPaymentResult(
        confirmed: confirmed,
        flow: flow,
        quote: quote,
        method: _method,
        status: status,
      );
      return;
    }

    final bookingRecord = ref
        .read(bookingFlowProvider.notifier)
        .confirmCurrentBooking(
          isOffline: true,
          bookingId: bookingId,
          establishmentId: flow.salon.id,
        );

    await ref.read(offlineSyncControllerProvider.notifier).enqueueOperation(
      entity: 'bookings',
      operation: 'CREATE_AND_CONFIRM_PAYMENT',
      payload: {
        ...bookingRecord,
        'pix_payload': pixCode,
        'method': _method.name,
        'scope': _scope.name,
        'finalChargeCents': quote.finalChargeCents,
        'totalServiceCents': flow.service.priceCents,
      },
    );

    await _scheduleReminder(
      bookingRecord: bookingRecord,
      flow: flow,
      quote: quote,
      bookingDate: bookingDate,
      dayInfo: dayInfo,
    );

    setState(() => _isProcessing = false);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.cloud_upload_outlined, color: Colors.orange),
            SizedBox(width: 8),
            Expanded(child: Text('Salvo na Fila Offline!')),
          ],
        ),
        content: Text(
          'Sua reserva de ${Formatters.currencyFromCents(quote.finalChargeCents)} foi gravada no dispositivo e será enviada quando a conexão voltar.',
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

  Future<void> _showPaymentError(String message) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.error_outline, color: Colors.redAccent),
            SizedBox(width: 8),
            Expanded(child: Text('Pagamento não concluído')),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Future<void> _showPaymentResult({
    required bool confirmed,
    required BookingFlowState flow,
    required CheckoutQuote quote,
    required CheckoutPaymentMethod method,
    required String status,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(
              confirmed ? Icons.check_circle : Icons.schedule,
              color: confirmed ? Colors.green : Colors.orange,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                confirmed ? 'Reserva Confirmada!' : 'Aguardando Pagamento',
              ),
            ),
          ],
        ),
        content: Text(
          confirmed
              ? 'Pagamento de ${Formatters.currencyFromCents(quote.finalChargeCents)} via ${method == CheckoutPaymentMethod.pix ? 'Pix' : 'Cartão'} confirmado. Seu horário em ${flow.salon.name} está garantido.'
              : 'Cobrança de ${Formatters.currencyFromCents(quote.finalChargeCents)} gerada (status: $status). Escaneie o QR Pix e aguarde a confirmação do pagamento para garantir o horário em ${flow.salon.name}.',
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

  Future<void> _scheduleReminder({
    required Map<String, dynamic> bookingRecord,
    required BookingFlowState flow,
    required CheckoutQuote quote,
    required DateTime bookingDate,
    required Map<String, String> dayInfo,
  }) async {
    final notifService = ref.read(notificationServiceProvider);
    final isDeposit = _scope == PaymentScope.deposit20Percent;
    final formattedAmount = (quote.finalChargeCents / 100.0)
        .toStringAsFixed(2)
        .replaceAll('.', ',');
    final timeStr = '${dayInfo['dateShort']} às ${flow.selectedSlotTime}';

    final slotParts = flow.selectedSlotTime.split(':');
    final hour = int.tryParse(slotParts[0]) ?? 9;
    final minute = slotParts.length > 1 ? (int.tryParse(slotParts[1]) ?? 0) : 0;
    final appointmentTime = DateTime(
      bookingDate.year,
      bookingDate.month,
      bookingDate.day,
      hour,
      minute,
    );

    unawaited(
      notifService.showBookingConfirmation(
        salonName: flow.salon.name,
        serviceName: flow.service.name,
        dateTime: timeStr,
        isDeposit: isDeposit,
        amount: formattedAmount,
      ),
    );

    unawaited(
      notifService.scheduleAppointmentReminder(
        id: (bookingRecord['id'] as String).hashCode,
        salonName: flow.salon.name,
        serviceName: flow.service.name,
        appointmentTime: appointmentTime,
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

    final quoteEngine = ref.watch(calculateCheckoutQuoteProvider);
    final quote = quoteEngine.call(
      totalServiceCents: flow.service.priceCents,
      scope: _scope,
      method: _method,
      mode: FeePayerMode.absorbedBySalon,
      installments: _installments,
    );

    final localPixCode = CreatePixCharge.generateEmvBrCode(
      amountCents: quote.finalChargeCents,
      merchantName: flow.salon.name,
      merchantCity: flow.salon.city.split(',').first,
      txid: 'GLOW${DateTime.now().millisecondsSinceEpoch}',
    );
    final pixCode = _serverPixCode ?? localPixCode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CHECKOUT & PAGAMENTO'),
        leading: Semantics(
          label: 'Voltar para seleção de horário',
          button: true,
          child: Tooltip(
            message: 'Voltar',
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go(AppRoutes.schedule),
            ),
          ),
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
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isOffline ? 'MODO OFFLINE (DRIFT SQLITE)' : 'ASAAS SPLIT ENGINE',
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
              Text(
                'MODALIDADE DE PAGAMENTO',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      label: 'Selecionar pagamento de sinal de 20 por cento',
                      button: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() => _scope = PaymentScope.deposit20Percent),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                          decoration: BoxDecoration(
                            color: _scope == PaymentScope.deposit20Percent
                                ? colors.primary
                                : colors.surfaceContainerHighest.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _scope == PaymentScope.deposit20Percent
                                  ? colors.primary
                                  : colors.outline.withValues(alpha: 0.3),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Sinal Anti-No-Show (20%)',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _scope == PaymentScope.deposit20Percent
                                  ? colors.onPrimary
                                  : colors.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      label: 'Selecionar pagamento integral de 100 por cento',
                      button: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() => _scope = PaymentScope.full100Percent),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                          decoration: BoxDecoration(
                            color: _scope == PaymentScope.full100Percent
                                ? colors.primary
                                : colors.surfaceContainerHighest.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _scope == PaymentScope.full100Percent
                                  ? colors.primary
                                  : colors.outline.withValues(alpha: 0.3),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Pagamento Integral (100%)',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _scope == PaymentScope.full100Percent
                                  ? colors.onPrimary
                                  : colors.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'FORMA DE PAGAMENTO',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      label: 'Selecionar pagamento instantâneo por Pix',
                      button: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() => _method = CheckoutPaymentMethod.pix),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _method == CheckoutPaymentMethod.pix
                                ? colors.primary
                                : colors.surfaceContainerHighest.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _method == CheckoutPaymentMethod.pix
                                  ? colors.primary
                                  : colors.outline.withValues(alpha: 0.3),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.pix,
                                size: 16,
                                color: _method == CheckoutPaymentMethod.pix
                                    ? colors.onPrimary
                                    : colors.onSurface,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Pix Instantâneo',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _method == CheckoutPaymentMethod.pix
                                      ? colors.onPrimary
                                      : colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      label: 'Selecionar pagamento por Cartão de Crédito ou Débito',
                      button: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() => _method = CheckoutPaymentMethod.card),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _method == CheckoutPaymentMethod.card
                                ? colors.primary
                                : colors.surfaceContainerHighest.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: _method == CheckoutPaymentMethod.card
                                  ? colors.primary
                                  : colors.outline.withValues(alpha: 0.3),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.credit_card,
                                size: 16,
                                color: _method == CheckoutPaymentMethod.card
                                    ? colors.onPrimary
                                    : colors.onSurface,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Cartão (Crédito)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _method == CheckoutPaymentMethod.card
                                      ? colors.onPrimary
                                      : colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.outline.withValues(alpha: 0.3)),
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
                      '${flow.service.name} (${dayInfo['day']} ${dayInfo['dateShort']} às ${flow.selectedSlotTime})',
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Valor do Procedimento:',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          Formatters.currencyFromCents(quote.totalServiceCents),
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Valor Cobrado Agora (${_scope == PaymentScope.deposit20Percent ? "20%" : "100%"}):',
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          Formatters.currencyFromCents(quote.finalChargeCents),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Taxa de Conveniência:',
                            style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'R\$ 0,00 (Preço Balcão)',
                          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Saldo Restante no Salão:',
                            style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          Formatters.currencyFromCents(quote.remainingAtSalonCents),
                          style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => _showSplitBreakdown = !_showSplitBreakdown),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.outline.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.pie_chart_outline, size: 16, color: colors.primary),
                          const SizedBox(width: 8),
                          Text(
                            'Divisão de Repasse Asaas Split',
                            style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      Icon(
                        _showSplitBreakdown ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
              if (_showSplitBreakdown) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.outline.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Valor Bruto Transacionado:'),
                          Text(Formatters.currencyFromCents(quote.finalChargeCents)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Taxa Gateway Asaas:'),
                          Text('- ${Formatters.currencyFromCents(quote.asaasEstimatedFeeCents)}'),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Retenção Master GLOW:'),
                          Text(
                            '- ${Formatters.currencyFromCents(quote.glowNetProfitCents)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Divider(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Repasse Líquido Salão (Split):', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(
                            Formatters.currencyFromCents(quote.salonNetPayoutCents),
                            style: TextStyle(fontWeight: FontWeight.w900, color: colors.primary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              if (_method == CheckoutPaymentMethod.pix) ...[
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
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.outline.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    pixCode,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
                const SizedBox(height: 12),
                GlowButton(
                  label: _copied ? 'Código Pix Copiado!' : 'Copiar Código Pix',
                  variant: GlowButtonVariant.secondary,
                  icon: _copied ? Icons.check : Icons.copy,
                  onPressed: () => _copyToClipboard(pixCode),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.outline.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DADOS DO CARTÃO',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _cardNumberController,
                        decoration: const InputDecoration(
                          labelText: 'Número do Cartão',
                          prefixIcon: Icon(Icons.credit_card),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _cardHolderController,
                        decoration: const InputDecoration(
                          labelText: 'Nome Impresso no Cartão',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _cardExpiryController,
                              decoration: const InputDecoration(
                                labelText: 'Validade (MM/AA)',
                                prefixIcon: Icon(Icons.date_range),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _cardCvvController,
                              decoration: const InputDecoration(
                                labelText: 'CVV',
                                prefixIcon: Icon(Icons.security),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        initialValue: _installments,
                        decoration: const InputDecoration(
                          labelText: 'Parcelas',
                          prefixIcon: Icon(Icons.format_list_numbered),
                        ),
                        items: List.generate(6, (i) {
                          final count = i + 1;
                          final part = quote.finalChargeCents / count / 100.0;
                          return DropdownMenuItem(
                            value: count,
                            child: Text(
                              '$count x de R\$ ${part.toStringAsFixed(2)}',
                            ),
                          );
                        }),
                        onChanged: (val) {
                          if (val != null) setState(() => _installments = val);
                        },
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              GlowButton(
                label: 'Confirmar Pagamento (${Formatters.currencyFromCents(quote.finalChargeCents)})',
                isLoading: _isProcessing,
                icon: Icons.check_circle_outline,
                onPressed: () => _processPayment(quote, pixCode),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
