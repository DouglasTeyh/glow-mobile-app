import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/asymmetric_bento_pair.dart';
import '../../../../shared/widgets/glow_button.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.stationaryGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'PAINEL GERENCIAL',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    children: [
                      Semantics(
                        label: 'Visualizar QR Code de balcão e totens',
                        button: true,
                        child: IconButton(
                          icon: const Icon(Icons.qr_code_2, size: 20),
                          tooltip: 'QR de Balcão',
                          onPressed: () => context.go(AppRoutes.profile),
                        ),
                      ),
                      Semantics(
                        label: 'Alternar para visão do cliente no feed de salões',
                        button: true,
                        child: IconButton(
                          icon: const Icon(Icons.swap_horiz, size: 20),
                          tooltip: 'Alternar para visão do cliente',
                          onPressed: () => context.go(AppRoutes.discover),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.canvasAlabaster,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: const Text(
                      'PAINEL GESTÃO',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                        fontSize: 10,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.obsidianBlack,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.bolt, size: 12, color: Colors.white),
                          SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              'Offline Drift Sincronizado',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Studio Noir Beleza',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                  letterSpacing: -0.6,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Visão geral do faturamento e atendimentos de hoje',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 18),
              const AsymmetricBentoPair(
                left: BentoCardData(
                  title: 'Faturamento Líquido',
                  value: 'R\$ 1.840',
                  subtitle: 'Split 70% repassado',
                  icon: Icons.payments_outlined,
                  isDark: false,
                ),
                right: BentoCardData(
                  title: 'Atendimentos Hoje',
                  value: '8 slots',
                  subtitle: '6 confirmados / 2 concluídos',
                  icon: Icons.event_available_outlined,
                  isDark: true,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.canvasAlabaster,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'TAXA DE OCUPAÇÃO DA EQUIPE',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.obsidianBlack,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Text(
                                  'Hoje',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                child: Text(
                                  'Semana',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '87.5%',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '0% de No-Show (Retenção Pix ativa de R\$ 15/slot)',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'PRÓXIMOS ATENDIMENTOS',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        fontSize: 11,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.canvasAlabaster,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: const Text(
                      'Hoje (31/10)',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 32,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildTimeSlotChip('09h', false),
                    _buildTimeSlotChip('10h', true),
                    _buildTimeSlotChip('11h', false),
                    _buildTimeSlotChip('12h', false),
                    _buildTimeSlotChip('14h', false),
                    _buildTimeSlotChip('16h', false),
                  ],
                ),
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
              ),
              const SizedBox(height: 10),
              const _AppointmentCard(
                time: '11:30',
                client: 'Marianna Costa',
                service: 'Manicure Completo',
                price: 'R\$ 55,00',
                status: 'Confirmado',
                isNext: false,
              ),
              const SizedBox(height: 10),
              const _AppointmentCard(
                time: '14:00',
                client: 'Rafael Santos',
                service: 'Barboterapia & Toalha',
                price: 'R\$ 45,00',
                status: 'Confirmado',
                isNext: false,
              ),
              const SizedBox(height: 20),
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
    ),
  );
}

  static Widget _buildTimeSlotChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.obsidianBlack : AppColors.canvasAlabaster,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? AppColors.obsidianBlack : AppColors.borderLight,
        ),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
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
  });

  final String time;
  final String client;
  final String service;
  final String price;
  final String status;
  final bool isNext;
  final VoidCallback? onAction;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.canvasWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isNext ? AppColors.obsidianBlack : AppColors.borderLight,
          width: isNext ? 1.5 : 1.0,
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
                      ? AppColors.obsidianBlack
                      : AppColors.canvasAlabaster,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  time,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    color: isNext ? Colors.white : AppColors.textPrimary,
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
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$service · $price',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isNext
                      ? AppColors.obsidianBlack
                      : AppColors.canvasAlabaster,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isNext ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (isNext && onAction != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: FilledButton.icon(
                icon: const Icon(Icons.play_arrow, size: 16),
                label: Text(actionLabel ?? 'Iniciar'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.obsidianBlack,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onAction,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
