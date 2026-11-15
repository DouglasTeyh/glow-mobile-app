import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../../shared/widgets/glow_text_field.dart';
import '../../domain/entities/financial_entities.dart';
import '../providers/financial_providers.dart';
import '../widgets/team_notification_center_sheet.dart';

class OwnerDashboardScreen extends ConsumerStatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  ConsumerState<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends ConsumerState<OwnerDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summaryAsync = ref.watch(ownerDashboardProvider);
    final notifications = ref.watch(teamNotificationsProvider);
    final unreadCount = notifications.where((n) => !n.isRead).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PAINEL FINANCEIRO & GESTÃO'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(AppRoutes.discover),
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
            onPressed: () => ref.read(ownerDashboardProvider.notifier).refresh(),
          ),
        ],
      ),
      body: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Erro ao carregar dados: $err')),
        data: (summary) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeaderFinancialCards(context, summary),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: GlowButton(
                        label: 'Liquidação no Balcão (80%)',
                        icon: Icons.point_of_sale_outlined,
                        onPressed: () => _showCounterSettlementModal(context, summary),
                      ),
                    ),
                  ],
                ),
                if (summary.pendingAdvanceRequests.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Text(
                    'SOLICITAÇÕES DE ADIANTAMENTO (VALES)',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...summary.pendingAdvanceRequests.map(
                    (req) => _buildPendingRequestCard(context, req),
                  ),
                ],
                const SizedBox(height: 28),
                Text(
                  'PERFORMANCE & SALDOS DA EQUIPE',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                ...summary.employees.map(
                  (employee) => _buildEmployeeCard(context, employee),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderFinancialCards(
    BuildContext context,
    OwnerDashboardSummary summary,
  ) {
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
              Text(
                summary.establishmentName.toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  fontSize: 11,
                  color: Colors.white70,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white24, width: 1.0),
                ),
                child: const Text(
                  'ESCROW GLOW ATIVO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildMetricBlock(
                  context,
                  label: 'FATURAMENTO BRUTO',
                  value: summary.formattedGrossRevenue,
                  highlight: false,
                  isHero: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricBlock(
                  context,
                  label: 'LÍQUIDO DA EMPRESA',
                  value: summary.formattedNetSalonRevenue,
                  highlight: false,
                  isHero: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildMetricBlock(
                  context,
                  label: 'TOTAL DA EQUIPE',
                  value: summary.formattedTotalStaffCommissions,
                  highlight: false,
                  isHero: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMetricBlock(
                  context,
                  label: 'LUCRO REAL DO DONO',
                  value: summary.formattedNetOwnerProfit,
                  highlight: true,
                  isHero: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBlock(
    BuildContext context, {
    required String label,
    required String value,
    required bool highlight,
    bool isHero = false,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isHero
            ? (highlight ? Colors.white.withValues(alpha: 0.12) : Colors.white.withValues(alpha: 0.05))
            : (highlight ? colors.primary.withValues(alpha: 0.08) : colors.surface),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isHero
              ? (highlight ? Colors.white54 : Colors.white24)
              : (highlight ? colors.primary : colors.outline.withValues(alpha: 0.2)),
          width: 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: isHero ? Colors.white70 : colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              fontFamily: 'monospace',
              letterSpacing: -0.3,
              color: isHero ? Colors.white : colors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingRequestCard(BuildContext context, PayoutRequest req) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.shade700, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                req.employeeName,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                req.formattedAmount,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Motivo: ${req.note.isNotEmpty ? req.note : "Adiantamento solicitado via aplicativo"}',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          Text(
            'Chave Pix: ${req.pixKey}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => ref.read(ownerDashboardProvider.notifier).rejectAdvanceRequest(
                        req.id,
                        req.employeeName,
                        req.amountCents,
                      ),
                  child: const Text('Recusar'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.pix, size: 16),
                  label: const Text('Aprovar e Pagar'),
                  onPressed: () => ref.read(ownerDashboardProvider.notifier).approveAdvanceRequest(
                        req.id,
                        req.employeeName,
                        req.amountCents,
                        req.pixKey,
                      ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeCard(BuildContext context, EmployeeFinancialProfile employee) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outline.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: colors.surfaceContainerHighest,
                    child: Icon(Icons.person, color: colors.primary),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        employee.employeeName,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 12, color: Colors.amber),
                          const SizedBox(width: 2),
                          Text(
                            '${employee.ratingAverage} (${employee.reviewCount})',
                            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${employee.commissionPercent.toInt()}% comissão',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  employee.payoutCycle.label.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Procedimentos: ${employee.completedProceduresToday} hoje · ${employee.completedProceduresWeek} semana · ${employee.completedProceduresMonth} mês',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          Text(
            'Ticket Médio: ${employee.formattedAverageTicket} · Pix: ${employee.pixKey}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saldo Disponível (A Pagar)',
                    style: theme.textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  Text(
                    employee.formattedAvailableBalance,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Saldo Futuro (Agendado)',
                    style: theme.textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  Text(
                    employee.formattedPendingFutureBalance,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: GlowButton(
              label: 'PAGAR FUNCIONÁRIO (PIX)',
              icon: Icons.pix,
              onPressed: () => _showPayoutModal(context, employee),
            ),
          ),
        ],
      ),
    );
  }

  void _showPayoutModal(BuildContext context, EmployeeFinancialProfile employee) {
    final amountController = TextEditingController(
      text: (employee.availableBalanceCents / 100.0).toStringAsFixed(2),
    );
    final noteController = TextEditingController(text: 'Pagamento de comissão');
    bool isFull = true;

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
                'Transferir para ${employee.employeeName}',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Chave Pix: ${employee.pixKey} · Saldo Disponível: ${employee.formattedAvailableBalance}',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('Saldo Total Disponível'),
                    selected: isFull,
                    onSelected: (val) {
                      setModalState(() {
                        isFull = true;
                        amountController.text =
                            (employee.availableBalanceCents / 100.0).toStringAsFixed(2);
                      });
                    },
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text('Valor Customizado'),
                    selected: !isFull,
                    onSelected: (val) {
                      setModalState(() => isFull = false);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GlowTextField(
                controller: amountController,
                label: 'Valor a transferir (R\$)',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                readOnly: isFull,
              ),
              const SizedBox(height: 12),
              GlowTextField(
                controller: noteController,
                label: 'Descrição / Motivo',
              ),
              const SizedBox(height: 20),
              GlowButton(
                label: 'Confirmar Pix via Asaas',
                icon: Icons.check,
                onPressed: () {
                  final raw = double.tryParse(amountController.text.replaceAll(',', '.')) ?? 0.0;
                  final cents = (raw * 100).round();
                  if (cents <= 0) return;

                  Navigator.pop(ctx);
                  ref.read(ownerDashboardProvider.notifier).executeDirectPayout(
                        employeeCpf: employee.employeeCpf,
                        amountCents: cents,
                        pixKey: employee.pixKey,
                        isAdvance: !isFull,
                        note: noteController.text.trim(),
                      );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCounterSettlementModal(BuildContext context, OwnerDashboardSummary summary) {
    final upsellController = TextEditingController(text: '0.00');
    final supplyController = TextEditingController(text: '0.00');
    CounterSettlementMethod selectedMethod = CounterSettlementMethod.salonPix;
    String selectedEmployeeCpf = summary.employees.isNotEmpty ? summary.employees.first.employeeCpf : '12345678901';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final employee = summary.employees.firstWhere(
            (e) => e.employeeCpf == selectedEmployeeCpf,
            orElse: () => summary.employees.first,
          );

          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Liquidação dos 80% no Balcão & Upsell',
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Agendamento: Corte Feminino + Escova (R\$ 75,00 · Sinal 20% pago: R\$ 15,00)',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedEmployeeCpf,
                    decoration: const InputDecoration(labelText: 'Profissional Responsável'),
                    items: summary.employees
                        .map((e) => DropdownMenuItem(value: e.employeeCpf, child: Text(e.employeeName)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedEmployeeCpf = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  GlowTextField(
                    controller: upsellController,
                    label: 'Produtos / Upsell Adicional na Cadeira (R\$)',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 12),
                  GlowTextField(
                    controller: supplyController,
                    label: 'Custo Fixo de Insumos (R\$)',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 16),
                  Text('Forma de Pagamento dos 80% + Upsell:', style: Theme.of(ctx).textTheme.labelMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: CounterSettlementMethod.values.map(
                      (m) => ChoiceChip(
                        label: Text(m.label, style: const TextStyle(fontSize: 12)),
                        selected: selectedMethod == m,
                        onSelected: (val) {
                          if (val) setModalState(() => selectedMethod = m);
                        },
                      ),
                    ).toList(),
                  ),
                  if (selectedMethod == CounterSettlementMethod.cashToEmployee) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.amber.shade700),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, size: 20, color: Colors.amber.shade800),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Atenção: O profissional recebeu o dinheiro na mão. A fatia do salão será debitada do saldo disponível de ${employee.employeeName} para manter o caixa exato.',
                              style: TextStyle(fontSize: 11, color: Colors.amber.shade900),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 12),
                  GlowButton(
                    label: 'Confirmar Liquidação & Liberar Comissão',
                    icon: Icons.check_circle_outline,
                    onPressed: () async {
                      final rawUpsell = double.tryParse(upsellController.text.replaceAll(',', '.')) ?? 0.0;
                      final rawSupply = double.tryParse(supplyController.text.replaceAll(',', '.')) ?? 0.0;

                      Navigator.pop(ctx);
                      await ref.read(ownerDashboardProvider.notifier).settleCounter({
                        'bookingId': 'bk_chair_01',
                        'establishmentId': summary.establishmentId,
                        'employeeCpf': selectedEmployeeCpf,
                        'baseServicePriceCents': 7500,
                        'depositPaidCents': 1500,
                        'upsellPriceCents': (rawUpsell * 100).round(),
                        'supplyFixedCostCents': (rawSupply * 100).round(),
                        'employeeCommissionPercent': employee.commissionPercent,
                        'counterPaymentMethod': selectedMethod.apiValue,
                        'isNoShow': false,
                        'noShowSplitRule': 'PROPORTIONAL_COMMISSION',
                      });
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
