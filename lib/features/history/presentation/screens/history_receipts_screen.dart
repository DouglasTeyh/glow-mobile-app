import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/database/database_providers.dart';
import '../../../../core/services/glow_pdf_service.dart';
import '../../../../core/widgets/glow_toast.dart';
import '../../../../shared/widgets/glow_bottom_nav.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../booking/presentation/providers/booking_flow_provider.dart';

class HistoryReceiptsScreen extends ConsumerStatefulWidget {
  const HistoryReceiptsScreen({super.key});

  @override
  ConsumerState<HistoryReceiptsScreen> createState() =>
      _HistoryReceiptsScreenState();
}

class _HistoryReceiptsScreenState extends ConsumerState<HistoryReceiptsScreen> {
  int _tabIndex = 0;
  Timer? _dockDebounceTimer;

  @override
  void dispose() {
    _dockDebounceTimer?.cancel();
    super.dispose();
  }

  Future<void> _downloadReceipt(Map<String, dynamic> booking) async {
    try {
      final totalStr = (booking['total'] as String? ?? '0,00')
          .replaceAll('R\$', '')
          .replaceAll(',', '.')
          .trim();
      final totalVal = double.tryParse(totalStr) ?? 0.0;
      final depositVal = totalVal * 0.20;
      final profile = ref.read(authActiveUserProfileProvider);

      await GlowPdfService.showReceiptViewer(
        context,
        bookingId: booking['id'] as String? ?? 'BKG-000',
        salonName: booking['salon'] as String? ?? 'Estabelecimento',
        serviceTitle: booking['service'] as String? ?? 'Serviço',
        professionalName: booking['professional'] as String? ?? '-',
        dateTimeFormatted: '${booking['date']} às ${booking['time']}',
        totalAmount: totalVal,
        depositAmount: depositVal,
        customerName: profile?.fullName ?? 'Cliente GLOW',
        status: booking['status'] as String? ?? 'Concluído',
      );
    } catch (e) {
      if (mounted) {
        GlowToast.error(
          context,
          'Erro ao emitir PDF: $e',
          title: 'Falha no Recibo',
        );
      }
    }
  }

  void _showRatingDialog(String salon) {
    double currentRating = 5.0;
    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: Text('Avaliar $salon'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Como foi sua experiência no atendimento?'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < currentRating ? Icons.star : Icons.star_border,
                      color: Theme.of(ctx).colorScheme.primary,
                      size: 32,
                    ),
                    onPressed: () =>
                        setDlgState(() => currentRating = index + 1.0),
                  );
                }),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                GlowToast.success(
                  context,
                  'Avaliação registrada com sucesso!',
                  title: 'Avaliação Enviada',
                );
              },
              child: const Text('Enviar Avaliação'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bookings = ref.watch(bookingFlowProvider).bookingsHistory;
    final syncState = ref.watch(offlineSyncControllerProvider);

    final scheduledCount = bookings
        .where((b) => b['isScheduled'] == true)
        .length;
    final completedCount = bookings
        .where((b) => b['isScheduled'] == false)
        .length;

    final displayedList = bookings.where((b) {
      if (_tabIndex == 0) return b['isScheduled'] == true;
      if (_tabIndex == 1) return b['isScheduled'] == false;
      return false;
    }).toList();

    return SafeArea(
      bottom: false,
      child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Histórico & Recibos',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: const Color(0xFF242424),
                      ),
                    ),
                  ),
                  if (syncState.pendingItems.isNotEmpty)
                    TextButton.icon(
                      icon: const Icon(Icons.sync, size: 16),
                      label: Text(
                        'Sincronizar (${syncState.pendingItems.length})',
                      ),
                      onPressed: () async {
                        final controller =
                            ref.read(offlineSyncControllerProvider.notifier);
                        final count = await controller.syncPendingOperations();
                        if (!context.mounted) return;
                        if (count > 0) {
                          GlowToast.success(
                            context,
                            '$count reserva(s) sincronizada(s) com a API GLOW.',
                            title: 'Sincronização concluída',
                          );
                        } else {
                          GlowToast.error(
                            context,
                            'Nenhuma reserva foi sincronizada. Verifique a conexão e os dados do seu perfil (CPF e e-mail).',
                            title: 'Sincronização pendente',
                          );
                        }
                      },
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'RECIBOS & COMPROVANTES',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Documentos Fiscais',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontSize: 13,
                        letterSpacing: -0.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      shape: const StadiumBorder(),
                      label: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Agendados ($scheduledCount)'),
                        ),
                      ),
                      selected: _tabIndex == 0,
                      onSelected: (_) => setState(() => _tabIndex = 0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      shape: const StadiumBorder(),
                      label: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Concluídos ($completedCount)'),
                        ),
                      ),
                      selected: _tabIndex == 1,
                      onSelected: (_) => setState(() => _tabIndex = 1),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification is ScrollUpdateNotification) {
                    final delta = notification.scrollDelta;
                    if (delta != null && delta > 2.0) {
                      if (ref.read(dockVisibilityProvider)) {
                        ref.read(dockVisibilityProvider.notifier).state = false;
                      }
                      _dockDebounceTimer?.cancel();
                      _dockDebounceTimer = Timer(const Duration(milliseconds: 180), () {
                        if (mounted && !ref.read(dockVisibilityProvider)) {
                          ref.read(dockVisibilityProvider.notifier).state = true;
                        }
                      });
                    } else if (delta != null && delta < -1.0) {
                      _dockDebounceTimer?.cancel();
                      if (!ref.read(dockVisibilityProvider)) {
                        ref.read(dockVisibilityProvider.notifier).state = true;
                      }
                    }
                  } else if (notification is ScrollEndNotification ||
                      (notification is UserScrollNotification &&
                          notification.direction == ScrollDirection.idle)) {
                    _dockDebounceTimer?.cancel();
                    if (!ref.read(dockVisibilityProvider)) {
                      ref.read(dockVisibilityProvider.notifier).state = true;
                    }
                  }
                  return false;
                },
                child: displayedList.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 44,
                                color: Color(0xFF71717A),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _tabIndex == 0
                                    ? 'Nenhum agendamento ativo'
                                    : 'Nenhum histórico disponível',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: Color(0xFF242424),
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Seus agendamentos confirmados aparecerão aqui.',
                                style: TextStyle(
                                  color: Color(0xFF71717A),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                itemCount: displayedList.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final b = displayedList[index];
                  final isScheduled = b['isScheduled'] == true;

                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: colors.outline,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                b['salon'] as String,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isScheduled
                                    ? colors.primary
                                    : colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                b['status'] as String,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isScheduled
                                      ? colors.onPrimary
                                      : colors.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${b['service']} com ${b['professional']}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 14),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${b['date']} às ${b['time']}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Valor: ${b['total']}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                b['deposit'] as String,
                                textAlign: TextAlign.end,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            if (isScheduled) ...[
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: const Icon(
                                    Icons.qr_code_scanner,
                                    size: 16,
                                  ),
                                  label: const Text('Fazer Check-in'),
                                  onPressed: () =>
                                      context.go(AppRoutes.scanner),
                                ),
                              ),
                            ] else ...[
                              Expanded(
                                child: Semantics(
                                  label: 'Baixar e imprimir comprovante em PDF do agendamento',
                                  button: true,
                                  child: Tooltip(
                                    message: 'Imprimir ou compartilhar recibo fiscal PDF',
                                    child: OutlinedButton.icon(
                                      icon: const Icon(
                                        Icons.picture_as_pdf,
                                        size: 16,
                                      ),
                                      label: const Text('Recibo PDF'),
                                      onPressed: () => _downloadReceipt(b),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FilledButton.tonalIcon(
                                  icon: const Icon(Icons.star, size: 16),
                                  label: const Text('Avaliar'),
                                  onPressed: () =>
                                      _showRatingDialog(b['salon'] as String),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          ],
        ),
      );
  }
}
