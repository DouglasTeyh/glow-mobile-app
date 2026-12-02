import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../booking/presentation/providers/booking_flow_provider.dart';

class ServiceDetailsScreen extends ConsumerWidget {
  const ServiceDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final flow = ref.watch(bookingFlowProvider);
    final salon = flow.salon;
    final service = flow.service;

    return Scaffold(
      appBar: AppBar(
        title: const Text('DETALHES DO SERVIÇO'),
        leading: Semantics(
          label: 'Voltar para o perfil do salão',
          button: true,
          child: Tooltip(
            message: 'Voltar',
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.go(AppRoutes.salon),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      service.category.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      salon.name,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                service.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.schedule, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          '${service.durationMinutes} minutos',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      service.formattedPrice,
                      style: TextStyle(
                        color: colors.onPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: colors.outline.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shield_outlined, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Garantia Anti-No-Show Pix',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Para confirmar seu agendamento, é cobrado um sinal de 20% (${service.formattedDeposit}) via Pix no momento da reserva. O valor é 100% deduzido no atendimento presencial.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'SOBRE O PROCEDIMENTO',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                service.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'PROFISSIONAIS DISPONÍVEIS',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _ProfessionalCard(
                    name: 'Qualquer',
                    specialty: '1º Disponível',
                    rating: '5.0',
                    icon: Icons.groups_outlined,
                    isSelected: flow.selectedProfessional == 'Qualquer Profissional',
                    onTap: () => ref
                        .read(bookingFlowProvider.notifier)
                        .selectProfessional('Qualquer Profissional'),
                    colors: colors,
                    theme: theme,
                  ),
                  const SizedBox(width: 8),
                  _ProfessionalCard(
                    name: 'Lucas P.',
                    specialty: 'Master Stylist',
                    rating: '4.9',
                    isSelected: flow.selectedProfessional == 'Lucas P.',
                    onTap: () => ref
                        .read(bookingFlowProvider.notifier)
                        .selectProfessional('Lucas P.'),
                    colors: colors,
                    theme: theme,
                  ),
                  const SizedBox(width: 8),
                  _ProfessionalCard(
                    name: 'Carla M.',
                    specialty: 'Colorista',
                    rating: '5.0',
                    isSelected: flow.selectedProfessional == 'Carla M.',
                    onTap: () => ref
                        .read(bookingFlowProvider.notifier)
                        .selectProfessional('Carla M.'),
                    colors: colors,
                    theme: theme,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'POLÍTICA DE CANCELAMENTO',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '• Cancelamento gratuito com reembolso total até 2 horas antes do horário.\n• Cancelamentos tardios ou não comparecimento retêm o sinal em favor do profissional.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: GlowButton(
            label: 'Avançar para Escolha de Horário',
            icon: Icons.calendar_month,
            onPressed: () => context.go(AppRoutes.schedule),
          ),
        ),
      ),
    );
  }
}

class _ProfessionalCard extends StatelessWidget {
  const _ProfessionalCard({
    required this.name,
    required this.specialty,
    required this.rating,
    required this.isSelected,
    required this.onTap,
    required this.colors,
    required this.theme,
    this.icon,
  });

  final String name;
  final String specialty;
  final String rating;
  final bool isSelected;
  final VoidCallback onTap;
  final ColorScheme colors;
  final ThemeData theme;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.primary.withValues(alpha: 0.08)
                : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? colors.primary
                  : colors.outline.withValues(alpha: 0.3),
              width: isSelected ? 1.8 : 1.0,
            ),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: colors.surfaceContainerHighest,
                child: Icon(icon ?? Icons.person, color: colors.primary, size: 20),
              ),
              const SizedBox(height: 6),
              Text(
                name,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                specialty,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star, size: 12, color: colors.primary),
                  const SizedBox(width: 2),
                  Text(
                    rating,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
