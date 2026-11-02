import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_button.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'PAINEL GERENCIAL',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.qr_code_2),
                        tooltip: 'QR de Balcão',
                        onPressed: () => context.go(AppRoutes.profile),
                      ),
                      IconButton(
                        icon: const Icon(Icons.swap_horiz),
                        tooltip: 'Alternar para visão do cliente',
                        onPressed: () => context.go(AppRoutes.discover),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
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
                      'PAINEL GESTÃO',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bolt, size: 12, color: Colors.green),
                        SizedBox(width: 4),
                        Text(
                          'Offline Drift Sincronizado',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Studio Noir Beleza',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Visão geral do faturamento e atendimentos de hoje',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              // Metrics cards
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      title: 'Faturamento Líquido',
                      value: 'R\$ 1.840',
                      sub: 'Split 70% repassado',
                      icon: Icons.payments_outlined,
                      colors: colors,
                      theme: theme,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      title: 'Atendimentos Hoje',
                      value: '8 slots',
                      sub: '6 confirmados / 2 concluídos',
                      icon: Icons.event_available_outlined,
                      colors: colors,
                      theme: theme,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _MetricCard(
                title: 'Taxa de Ocupação da Equipe',
                value: '87.5%',
                sub: '0% de No-Show (Retenção Pix ativa de R\$ 15/slot)',
                icon: Icons.trending_up,
                colors: colors,
                theme: theme,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'PRÓXIMOS ATENDIMENTOS',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  Text(
                    'Hoje (31/10)',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _AppointmentCard(
                time: '10:30',
                client: 'Douglas Tranquilino',
                service: 'Corte Feminino + Escova',
                price: 'R\$ 75,00',
                status: 'Aguardando Início',
                isNext: true,
                onAction: () => context.go(AppRoutes.execution),
                actionLabel: 'Iniciar Atendimento',
                colors: colors,
                theme: theme,
              ),
              const SizedBox(height: 10),
              _AppointmentCard(
                time: '11:30',
                client: 'Marianna Costa',
                service: 'Manicure Completo',
                price: 'R\$ 55,00',
                status: 'Confirmado',
                isNext: false,
                colors: colors,
                theme: theme,
              ),
              const SizedBox(height: 10),
              _AppointmentCard(
                time: '14:00',
                client: 'Rafael Santos',
                service: 'Barboterapia & Toalha',
                price: 'R\$ 45,00',
                status: 'Confirmado',
                isNext: false,
                colors: colors,
                theme: theme,
              ),
              const SizedBox(height: 24),
              GlowButton(
                label: 'Ver Catálogo e Experiência do Cliente',
                variant: GlowButtonVariant.secondary,
                icon: Icons.storefront_outlined,
                onPressed: () => context.go(AppRoutes.discover),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.sub,
    required this.icon,
    required this.colors,
    required this.theme,
  });

  final String title;
  final String value;
  final String sub;
  final IconData icon;
  final ColorScheme colors;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outline.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Icon(icon, size: 18, color: colors.primary),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sub,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.time,
    required this.client,
    required this.service,
    required this.price,
    required this.status,
    required this.isNext,
    this.onAction,
    this.actionLabel,
    required this.colors,
    required this.theme,
  });

  final String time;
  final String client;
  final String service;
  final String price;
  final String status;
  final bool isNext;
  final VoidCallback? onAction;
  final String? actionLabel;
  final ColorScheme colors;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isNext
              ? colors.primary
              : colors.outline.withValues(alpha: 0.3),
          width: isNext ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isNext
                      ? colors.primary
                      : colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  time,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: isNext ? colors.onPrimary : colors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '$service · $price',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isNext
                      ? Colors.green.withValues(alpha: 0.15)
                      : colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isNext ? Colors.green : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (isNext && onAction != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.play_arrow, size: 16),
                label: Text(actionLabel ?? 'Iniciar'),
                onPressed: onAction,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
