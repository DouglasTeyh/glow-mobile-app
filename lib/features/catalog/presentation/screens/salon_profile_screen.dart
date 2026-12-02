import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/glow_toast.dart';
import '../../../booking/presentation/providers/booking_flow_provider.dart';

Uint8List? _tryDecodeBase64(String raw) {
  if (raw.isEmpty) return null;
  try {
    return base64Decode(raw);
  } catch (_) {
    return null;
  }
}

class SalonProfileScreen extends ConsumerStatefulWidget {
  const SalonProfileScreen({super.key});

  @override
  ConsumerState<SalonProfileScreen> createState() => _SalonProfileScreenState();
}

class _SalonProfileScreenState extends ConsumerState<SalonProfileScreen> {
  String _selectedCategory = 'Todos';

  static const _categories = ['Todos', 'Cabelo', 'Barba', 'Estética'];

  static const _catalogServices = [
    SelectedServiceData(
      id: 'srv-1',
      name: 'Corte Feminino + Escova Modeladora',
      description: 'Lavagem nutritiva, corte personalizado conforme visagismo e escova modeladora com proteção térmica.',
      durationMinutes: 45,
      priceCents: 7500,
      category: 'Cabelo',
    ),
    SelectedServiceData(
      id: 'srv-2',
      name: 'Barba Terapêutica + Toalha Quente',
      description: 'Ritual de barbear com óleos essenciais, vaporizador de ozônio e navalha de precisão.',
      durationMinutes: 30,
      priceCents: 5000,
      category: 'Barba',
    ),
    SelectedServiceData(
      id: 'srv-3',
      name: 'Coloração & Mechas Lumière',
      description: 'Descoloração segura com plex protetor, matização sob medida e hidratação intensa.',
      durationMinutes: 120,
      priceCents: 22000,
      category: 'Cabelo',
    ),
    SelectedServiceData(
      id: 'srv-4',
      name: 'Design de Sobrancelhas + Henna',
      description: 'Mapeamento facial áureo, alinhamento com pinça e pigmentação natural com henna.',
      durationMinutes: 30,
      priceCents: 4000,
      category: 'Estética',
    ),
    SelectedServiceData(
      id: 'srv-5',
      name: 'Hidratação Profunda & Cronograma',
      description: 'Reposição lipídica e proteica intensiva para devolução de brilho e maciez.',
      durationMinutes: 60,
      priceCents: 9000,
      category: 'Cabelo',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(bookingFlowProvider);
    final salon = flow.salon;
    final baseServices =
        salon.services.isNotEmpty ? salon.services : _catalogServices;
    final filteredServices = _selectedCategory == 'Todos'
        ? baseServices
        : baseServices.where((s) => s.category == _selectedCategory).toList();
    final bannerBytes = _tryDecodeBase64(salon.bannerBase64);
    final logoBytes = _tryDecodeBase64(salon.logoBase64);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xFFF7F7F7),
            surfaceTintColor: Colors.transparent,
            leading: Semantics(
              label: 'Voltar para a busca de salões',
              button: true,
              child: Tooltip(
                message: 'Voltar',
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Color(0xFF242424)),
                  onPressed: () => context.go(AppRoutes.discover),
                ),
              ),
            ),
            title: Text(
              salon.name,
              style: const TextStyle(
                color: Color(0xFF242424),
                fontSize: 17,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            centerTitle: true,
            actions: [
              Semantics(
                label: 'Compartilhar salão',
                button: true,
                child: Tooltip(
                  message: 'Compartilhar',
                  child: IconButton(
                    icon: const Icon(Icons.ios_share, size: 19, color: Color(0xFF242424)),
                    onPressed: () {
                      GlowToast.info(
                        context,
                        'Link de ${salon.name} copiado para a área de transferência.',
                        title: 'Compartilhar',
                      );
                    },
                  ),
                ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                height: 1,
                color: const Color(0xFF242424).withValues(alpha: 0.10),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (bannerBytes != null || logoBytes != null) ...[
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          height: 150,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFF242424),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: bannerBytes != null
                              ? Image.memory(bannerBytes, fit: BoxFit.cover)
                              : const Center(
                                  child: Icon(
                                    Icons.storefront_rounded,
                                    color: Color(0xFFB8EB0E),
                                    size: 40,
                                  ),
                                ),
                        ),
                        if (logoBytes != null)
                          Positioned(
                            left: 14,
                            bottom: -24,
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: const Color(0xFF242424),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFB8EB0E),
                                  width: 2.5,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.memory(logoBytes, fit: BoxFit.cover),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: logoBytes != null ? 32 : 16),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        salon.category.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: Color(0xFF71717A),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 14, color: Color(0xFF242424)),
                          const SizedBox(width: 4),
                          Text(
                            '${salon.rating} (${salon.reviews})',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF242424),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    salon.name,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.0,
                      height: 1.12,
                      color: Color(0xFF242424),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: Color(0xFF52525B),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${salon.address} · ${salon.city}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF52525B),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Icon(Icons.schedule, size: 15, color: Color(0xFF242424)),
                      SizedBox(width: 6),
                      Text(
                        'Aberto agora · Fecha às 18:00',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF242424),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Semantics(
                    label: 'Ver rota no mapa externo',
                    button: true,
                    child: Tooltip(
                      message: 'Abrir endereço no aplicativo de mapas',
                      child: InkWell(
                        onTap: () async {
                          final query = Uri.encodeComponent('${salon.name}, ${salon.address}, ${salon.city}');
                          final osmUri = Uri.parse('https://www.openstreetmap.org/search?query=$query');
                          final canOpen = await canLaunchUrl(osmUri);
                          if (canOpen) {
                            await launchUrl(osmUri, mode: LaunchMode.externalApplication);
                          } else if (context.mounted) {
                            GlowToast.info(
                              context,
                              'Rota traçada para ${salon.address}, ${salon.city}',
                              title: 'GPS Traçado',
                            );
                          }
                        },
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: const Color(0xFF242424).withValues(alpha: 0.18),
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.directions_outlined, size: 17, color: Color(0xFF242424)),
                              SizedBox(width: 8),
                              Text(
                                'Ver rota no mapa',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF242424),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    height: 1,
                    color: const Color(0xFF242424).withValues(alpha: 0.10),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Serviços',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: Color(0xFF242424),
                        ),
                      ),
                      Text(
                        '${filteredServices.length} opções',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF71717A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final cat = _categories[index];
                        final selected = cat == _selectedCategory;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCategory = cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? const Color(0xFF242424) : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFF242424)
                                    : const Color(0xFF242424).withValues(alpha: 0.14),
                              ),
                            ),
                            child: Text(
                              cat,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: selected ? Colors.white : const Color(0xFF242424),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 48),
            sliver: SliverList.separated(
              itemCount: filteredServices.length,
              separatorBuilder: (_, _) => Container(
                height: 1,
                color: const Color(0xFF242424).withValues(alpha: 0.08),
              ),
              itemBuilder: (context, index) {
                final item = filteredServices[index];
                final srvImageBytes = _tryDecodeBase64(item.imageBase64);
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (srvImageBytes != null) ...[
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F4F5),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.memory(
                            srvImageBytes,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                                color: Color(0xFF242424),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: Color(0xFF52525B),
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${item.durationMinutes} min · Sinal Pix ${item.formattedDeposit}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF71717A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            item.formattedPrice,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF242424),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Semantics(
                            label: 'Agendar ${item.name}',
                            button: true,
                            child: Tooltip(
                              message: 'Ver detalhes e horários',
                              child: InkWell(
                                onTap: () {
                                  ref
                                      .read(bookingFlowProvider.notifier)
                                      .selectService(item);
                                  context.go(AppRoutes.service);
                                },
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFB8EB0E),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    'Agendar',
                                    style: TextStyle(
                                      color: Color(0xFF242424),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
