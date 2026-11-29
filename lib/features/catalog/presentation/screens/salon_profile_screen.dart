import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glow_toast.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../booking/presentation/providers/booking_flow_provider.dart';

class SalonProfileScreen extends ConsumerWidget {
  const SalonProfileScreen({super.key});

  static const List<SelectedServiceData> _catalogServices = [
    SelectedServiceData(
      id: 'srv-1',
      name: 'Corte Feminino + Escova Modeladora',
      description:
          'Lavagem especial com shampoo hidratante, corte personalizado de acordo com o visagismo do cliente e finalização com escova modeladora e protetor térmico premium.',
      durationMinutes: 45,
      priceCents: 7500,
      category: 'Cabelo',
    ),
    SelectedServiceData(
      id: 'srv-2',
      name: 'Corte Degradê / Fade Navalhado',
      description:
          'Corte degradê na zero ou navalhado com acabamento de precisão, lavagem refrescante e modelagem com pomada matte.',
      durationMinutes: 35,
      priceCents: 4000,
      category: 'Cabelo',
    ),
    SelectedServiceData(
      id: 'srv-3',
      name: 'Barboterapia & Toalha Quente',
      description:
          'Experiência clássica de barbearia com vapor de ozônio, toalha quente aromática, navalha descartável e pós-barba calmante.',
      durationMinutes: 30,
      priceCents: 3500,
      category: 'Barba',
    ),
    SelectedServiceData(
      id: 'srv-4',
      name: 'Design de Sobrancelha com Henna',
      description:
          'Mapeamento geométrico facial, epilação de alta precisão com linha egípcia e aplicação opcional de henna natural.',
      durationMinutes: 30,
      priceCents: 3000,
      category: 'Estética',
    ),
    SelectedServiceData(
      id: 'srv-5',
      name: 'Manicure & Pedicure Completo',
      description:
          'Cuticulagem combinada, esfoliação hidratante para pés e mãos, massagem relaxante e esmaltação de longa duração.',
      durationMinutes: 60,
      priceCents: 5500,
      category: 'Unhas',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final salon = ref.watch(bookingFlowProvider).salon;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.stationaryGradient,
        ),
        child: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF09090B),
            foregroundColor: Colors.white,
            leading: Semantics(
              label: 'Voltar para a busca de salões',
              button: true,
              child: Tooltip(
                message: 'Voltar',
                child: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Icon(Icons.arrow_back, size: 18, color: Colors.white),
                  ),
                  onPressed: () => context.go(AppRoutes.discover),
                ),
              ),
            ),
            actions: [
              Semantics(
                label: 'Compartilhar salão',
                button: true,
                child: Tooltip(
                  message: 'Compartilhar',
                  child: IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: const Icon(Icons.share_outlined, size: 18, color: Colors.white),
                    ),
                    onPressed: () {},
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF09090B), Color(0xFF18181B)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Text(
                            salon.category,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          salon.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          salon.category,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            fontSize: 11,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.star, size: 16, color: colors.primary),
                          const SizedBox(width: 4),
                          Text(
                            salon.rating.toStringAsFixed(1),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            ' (${salon.reviews} avaliações)',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    salon.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined, size: 16),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${salon.address} · ${salon.city}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Aberto agora · Fecha às 18:00',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GlowButton(
                    label: 'Ver rota no mapa externo',
                    variant: GlowButtonVariant.secondary,
                    icon: Icons.directions_outlined,
                    onPressed: () async {
                      final query = Uri.encodeComponent('${salon.name}, ${salon.address}, ${salon.city}');
                      final osmUri = Uri.parse('https://www.openstreetmap.org/search?query=$query');
                      final canOpen = await canLaunchUrl(osmUri);
                      if (canOpen) {
                        await launchUrl(osmUri, mode: LaunchMode.externalApplication);
                      } else {
                        if (context.mounted) {
                          GlowToast.info(
                            context,
                            'Rota traçada para ${salon.address}, ${salon.city}',
                            title: 'GPS Traçado',
                          );
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Portfólio Visual',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 108,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 4,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, idx) {
                        return Container(
                          width: 140,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: colors.outline,
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              switch (idx) {
                                0 => Icons.face,
                                1 => Icons.content_cut,
                                2 => Icons.spa,
                                _ => Icons.brush,
                              },
                              size: 30,
                              color: colors.onSurface,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Menu de Serviços',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        '${_catalogServices.length} disponíveis',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _catalogServices.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = _catalogServices[index];
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: colors.outline,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${item.durationMinutes} min · ${item.category} · Sinal Pix: ${item.formattedDeposit}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    item.formattedPrice,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 17,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(92, 48),
                                padding: const EdgeInsets.symmetric(horizontal: 18),
                              ),
                              onPressed: () {
                                ref
                                    .read(bookingFlowProvider.notifier)
                                    .selectService(item);
                                context.go(AppRoutes.service);
                              },
                              child: const Text('Detalhes'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
}
