import 'package:flutter/material.dart';
import '../../../../shared/widgets/glow_skeleton.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glow_toast.dart';
import '../../../../core/widgets/obsidian_vault_card.dart';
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
    final profile = ref.watch(authActiveUserProfileProvider);
    final profileCpf =
        profile?.cpfCnpj.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
    final employeeCpf = profileCpf.length == 11
        ? profileCpf
        : ref.watch(activeEmployeeCpfProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(activeEmployeeCpfProvider) != employeeCpf) {
        ref.read(activeEmployeeCpfProvider.notifier).setCpf(employeeCpf);
      }
    });

    final dashboardAsync = ref.watch(employeeDashboardProvider);
    final notifications = ref.watch(teamNotificationsProvider);
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Portal Profissional'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.profile),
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.stationaryGradient,
        ),
        child: dashboardAsync.when(
        loading: () => const GlowSkeletonList(),
        error: (err, _) => Center(child: Text('Erro ao carregar dados: $err')),
        data: (data) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProfileHeader(context, data, profile),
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
                      shape: const StadiumBorder(),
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
    ),
  );
}

  Widget _buildProfileHeader(
    BuildContext context,
    EmployeeDashboardSummary data,
    AuthUserProfile? profile,
  ) {
    final displayName =
        (data.employeeName.trim().isEmpty || data.employeeName == 'Profissional') &&
                (profile?.fullName.trim().isNotEmpty == true)
            ? profile!.fullName.trim()
            : data.employeeName;
    final hasGenericEmail =
        data.corporateEmail.trim().isEmpty ||
        RegExp(r'^\d+@glow\.com$').hasMatch(data.corporateEmail.trim());
    final displayEmail =
        hasGenericEmail && (profile?.email.trim().isNotEmpty == true)
            ? profile!.email.trim()
            : data.corporateEmail;

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.canvasAlabaster,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.borderLight, width: 1.5),
          ),
          child: const Icon(Icons.person, size: 24, color: AppColors.obsidianBlack),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.textPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.canvasAlabaster,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Text(
                        displayEmail,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  const Icon(Icons.star, size: 12, color: Colors.amber),
                  const SizedBox(width: 2),
                  Flexible(
                    child: Text(
                      '${data.ratingAverage} (${data.reviewCount} avaliações)',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.obsidianBlack,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            data.payoutCycle.label.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBalancesCard(BuildContext context, EmployeeDashboardSummary data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ObsidianVaultCard(
          title: 'CARTEIRA DIGITAL',
          subtitle: 'Painel do Profissional',
          badgeText: data.payoutCycle.label.toUpperCase(),
          balanceLabel: 'SALDO DISPONÍVEL (LIBERADO)',
          formattedPrimaryBalance: data.formattedAvailableBalance,
          secondaryBalanceText: 'Limite de vale pré-aprovado: ${data.formattedCreditLimit}',
          actions: [
            VaultActionButton(
              label: 'Pedir Vale',
              icon: Icons.account_balance_wallet_outlined,
              onTap: () => _showAdvanceRequestModal(context, data),
            ),
            VaultActionButton(
              label: 'Bloquear Agenda',
              icon: Icons.schedule,
              onTap: () => _showBlockScheduleModal(context, data),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.canvasAlabaster,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SALDO FUTURO BLOQUEADO',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Liberado após check-in de atendimento',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  data.formattedPendingFutureBalance,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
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
        const SizedBox(width: 10),
        Expanded(
          child: _buildMetricTile(
            context,
            title: 'TICKET MÉDIO',
            value: data.formattedAverageTicket,
          ),
        ),
        const SizedBox(width: 10),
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.canvasAlabaster,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 9,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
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
                      GlowToast.success(
                        context,
                        'Solicitação enviada com sucesso ao gestor!',
                        title: 'Adiantamento Solicitado',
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
                    GlowToast.success(
                      context,
                      'Horário bloqueado com sucesso na agenda!',
                      title: 'Agenda Bloqueada',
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
