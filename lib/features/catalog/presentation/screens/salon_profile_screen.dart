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
            expandedHeight: 180,
            pinned: true,
            leading: Semantics(
              label: 'Voltar para a busca de salões',
              button: true,
              child: Tooltip(
                message: 'Voltar',
                child: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back),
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
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: colors.surface.withValues(alpha: 0.8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.share_outlined),
                    ),
                    onPressed: () {},
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: colors.surfaceContainerHighest,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.storefront, size: 54, color: colors.primary),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          salon.name.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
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
                  const SizedBox(height: 24),
                  Text(
                    'PORTFÓLIO VISUAL',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 100,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: 4,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, idx) {
                        return Container(
                          width: 120,
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: colors.outline.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  switch (idx) {
                                    0 => Icons.face,
                                    1 => Icons.content_cut,
                                    2 => Icons.spa,
                                    _ => Icons.brush,
                                  },
                                  size: 28,
                                  color: colors.onSurfaceVariant,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Foto #${idx + 1}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 10,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'MENU DE SERVIÇOS',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        '${_catalogServices.length} disponíveis',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _catalogServices.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = _catalogServices[index];
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: colors.outline.withValues(alpha: 0.3),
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
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${item.durationMinutes} min · ${item.category} · Sinal Pix: ${item.formattedDeposit}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.formattedPrice,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(80, 36),
                                padding: const EdgeInsets.symmetric(horizontal: 14),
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
