import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../../shared/widgets/glow_text_field.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/entities/financial_entities.dart';
import '../providers/financial_providers.dart';
import '../widgets/team_notification_center_sheet.dart';

class EmployeeDashboardScreen extends ConsumerStatefulWidget {
  const EmployeeDashboardScreen({super.key});

  @override
  ConsumerState<EmployeeDashboardScreen> createState() => _EmployeeDashboardScreenState();
}

class _EmployeeDashboardScreenState extends ConsumerState<EmployeeDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeEmail = ref.watch(authActiveUserEmailProvider);
    final employeeCpf = activeEmail.contains('carla') ? '98765432100' : '12345678901';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(activeEmployeeCpfProvider) != employeeCpf) {
        ref.read(activeEmployeeCpfProvider.notifier).setCpf(employeeCpf);
      }
    });

    final dashboardAsync = ref.watch(employeeDashboardProvider);
    final notifications = ref.watch(teamNotificationsProvider);
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PORTAL DO PROFISSIONAL'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.login),
        ),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => TeamNotificationCenterSheet.show(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(employeeDashboardProvider.notifier).refresh(),
          ),
        ],
      ),
      body: dashboardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Erro ao carregar dados: $err')),
        data: (data) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProfileHeader(context, data),
                const SizedBox(height: 20),
                _buildBalancesCard(context, data),
                const SizedBox(height: 20),
                GlowButton(
                  label: 'Pedir Adiantamento (Vale)',
                  icon: Icons.account_balance_wallet_outlined,
                  onPressed: () => _showAdvanceRequestModal(context, data),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.schedule, size: 18),
                    label: const Text('Bloquear Horário'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => _showBlockScheduleModal(context, data),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'MÉTRICAS DE PERFORMANCE INDIVIDUAL',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                _buildMetricsGrid(context, data),
                if (data.recentPayoutRequests.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Text(
                    'HISTÓRICO DE VALES & SAQUES',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...data.recentPayoutRequests.map(
                    (req) => _buildRequestHistoryCard(context, req),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, EmployeeDashboardSummary data) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: colors.surfaceContainerHighest,
          child: Icon(Icons.person, size: 28, color: colors.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.employeeName,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                data.corporateEmail,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(Icons.star, size: 14, color: colors.primary),
                  const SizedBox(width: 2),
                  Text(
                    '${data.ratingAverage} (${data.reviewCount} avaliações)',
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            data.payoutCycle.label.toUpperCase(),
            style: TextStyle(
              color: colors.onPrimary,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBalancesCard(BuildContext context, EmployeeDashboardSummary data) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111111) : Colors.black,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF27272A) : Colors.black,
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SALDO DISPONÍVEL (LIBERADO)',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    data.formattedAvailableBalance,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 26,
                      fontFamily: 'monospace',
                      letterSpacing: -0.5,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'SALDO FUTURO BLOQUEADO',
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    data.formattedPendingFutureBalance,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      fontFamily: 'monospace',
                      letterSpacing: -0.2,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 24, color: Colors.white24),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                'Limite pré-aprovado de vale: ${data.formattedCreditLimit}',
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
              Text(
                'Próximo repasse: ${data.nextScheduledPayoutDate}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(BuildContext context, EmployeeDashboardSummary data) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricTile(
            context,
            title: 'GANHOS HOJE',
            value: data.formattedTodayEarnings,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMetricTile(
            context,
            title: 'TICKET MÉDIO',
            value: data.formattedAverageTicket,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildMetricTile(
            context,
            title: 'ATENDIMENTOS',
            value: '${data.completedProceduresCount}',
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile(BuildContext context, {required String title, required String value}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.outline.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 9,
              letterSpacing: 0.8,
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestHistoryCard(BuildContext context, PayoutRequest req) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outline.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  req.formattedAmount,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  'Data: ${req.requestedAt} · ${req.note}',
                  style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: req.status == PayoutRequestStatus.approvedPaid
                  ? Colors.green.withValues(alpha: 0.15)
                  : req.status == PayoutRequestStatus.rejected
                      ? Colors.red.withValues(alpha: 0.15)
                      : Colors.amber.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              req.status.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: req.status == PayoutRequestStatus.approvedPaid
                    ? Colors.green.shade800
                    : req.status == PayoutRequestStatus.rejected
                        ? Colors.red.shade800
                        : Colors.amber.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAdvanceRequestModal(BuildContext context, EmployeeDashboardSummary data) {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    String? errorMessage;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final maxAllowedCents = data.availableBalanceCents + data.creditLimitCents;
          final maxAllowedReais = maxAllowedCents / 100.0;

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Solicitar Adiantamento / Vale',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Limite máximo disponível: R\$ ${maxAllowedReais.toStringAsFixed(2)}',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                GlowTextField(
                  controller: amountController,
                  label: 'Valor solicitado (R\$)',
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
                GlowTextField(
                  controller: noteController,
                  label: 'Motivo (Ex: Adiantamento semanal, emergência)',
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
                const SizedBox(height: 20),
                GlowButton(
                  label: 'Enviar Solicitação para o Gestor',
                  icon: Icons.send,
                  onPressed: () async {
                    final raw = double.tryParse(amountController.text.replaceAll(',', '.')) ?? 0.0;
                    final cents = (raw * 100).round();

                    if (cents <= 0) {
                      setModalState(() => errorMessage = 'Informe um valor válido maior que zero.');
                      return;
                    }
                    if (cents > maxAllowedCents) {
                      setModalState(() => errorMessage =
                          'Valor excede seu limite total de R\$ ${maxAllowedReais.toStringAsFixed(2)}.');
                      return;
                    }

                    Navigator.pop(ctx);
                    await ref.read(employeeDashboardProvider.notifier).requestAdvance(
                          amountCents: cents,
                          note: noteController.text.trim(),
                          employeeName: data.employeeName,
                          corporateEmail: data.corporateEmail,
                          pixKey: data.pixKey,
                        );

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Solicitação enviada com sucesso ao gestor!'),
                          backgroundColor: Colors.black,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showBlockScheduleModal(BuildContext context, EmployeeDashboardSummary data) {
    final reasonController = TextEditingController(text: 'Intervalo técnico / Consulta');
    String selectedDate = '2026-11-16';
    String startTime = '14:00';
    String endTime = '16:00';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Bloquear Horário na Agenda',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Os slots selecionados ficarão indisponíveis para clientes imediatamente.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: startTime,
                      decoration: const InputDecoration(labelText: 'Início'),
                      items: const ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00']
                          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => startTime = val);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: endTime,
                      decoration: const InputDecoration(labelText: 'Fim'),
                      items: const ['10:00', '12:00', '15:00', '16:00', '17:00', '18:00']
                          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setModalState(() => endTime = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GlowTextField(
                controller: reasonController,
                label: 'Motivo do Bloqueio',
              ),
              const SizedBox(height: 20),
              GlowButton(
                label: 'Confirmar Bloqueio',
                icon: Icons.lock_clock,
                onPressed: () async {
                  Navigator.pop(ctx);
                  await ref.read(employeeDashboardProvider.notifier).blockSchedule(
                        date: selectedDate,
                        startTime: startTime,
                        endTime: endTime,
                        reason: reasonController.text.trim(),
                      );

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Horário bloqueado com sucesso na agenda!'),
                        backgroundColor: Colors.black,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
