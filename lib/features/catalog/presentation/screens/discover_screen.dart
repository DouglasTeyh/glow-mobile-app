import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/database/database_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/glow_bottom_nav.dart';
import '../../../booking/presentation/providers/booking_flow_provider.dart';

double _calculateDistanceKm(LatLng a, LatLng b) {
  const p = 0.017453292519943295;
  final c = 0.5 -
      math.cos((b.latitude - a.latitude) * p) / 2 +
      math.cos(a.latitude * p) *
          math.cos(b.latitude * p) *
          (1 - math.cos((b.longitude - a.longitude) * p)) /
          2;
  return 12742 * math.asin(math.sqrt(math.max(0.0, c)));
}

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final MapController _mapController = MapController();
  final _searchController = TextEditingController();

  String _selectedCategory = 'Todos';
  double _radiusKm = 15.0;
  bool _showMap = true;
  String? _highlightedSalonId;

  String _currentAddress = 'Rua da Aurora, 140';
  String _currentCity = 'Palmares, PE';
  LatLng _currentLocation = const LatLng(-8.6833, -35.5922);

  final List<Map<String, dynamic>> _categories = const [
    {'label': 'Todos', 'icon': Icons.grid_view_rounded},
    {'label': 'Cabelo', 'icon': Icons.content_cut},
    {'label': 'Barba', 'icon': Icons.face_retouching_natural},
    {'label': 'Estética Facial', 'icon': Icons.spa_outlined},
    {'label': 'Unhas', 'icon': Icons.brush_outlined},
  ];

  final List<Map<String, dynamic>> _suggestedLocations = const [
    {
      'name': 'Centro',
      'city': 'Palmares, PE',
      'address': 'Rua da Aurora, 140',
      'coords': LatLng(-8.6833, -35.5922),
    },
    {
      'name': 'Cohab II',
      'city': 'Palmares, PE',
      'address': 'Av. Agamenon Magalhães, 520',
      'coords': LatLng(-8.6890, -35.5890),
    },
    {
      'name': 'Centro',
      'city': 'Água Preta, PE',
      'address': 'Rua da Matriz, 55',
      'coords': LatLng(-8.7060, -35.5310),
    },
    {
      'name': 'Maurício de Nassau',
      'city': 'Caruaru, PE',
      'address': 'Rua Silveira Martins, 340',
      'coords': LatLng(-8.2810, -35.9710),
    },
    {
      'name': 'Santa Rosa',
      'city': 'Caruaru, PE',
      'address': 'Av. Agamenon Magalhães, 1200',
      'coords': LatLng(-8.2830, -35.9750),
    },
    {
      'name': 'Boa Viagem',
      'city': 'Recife, PE',
      'address': 'Av. Boa Viagem, 3100',
      'coords': LatLng(-8.1250, -34.8980),
    },
    {
      'name': 'Casa Forte',
      'city': 'Recife, PE',
      'address': 'Praça de Casa Forte, 450',
      'coords': LatLng(-8.0320, -34.9180),
    },
    {
      'name': 'Centro Histórico',
      'city': 'Olinda, PE',
      'address': 'Rua do Amparo, 210',
      'coords': LatLng(-8.0130, -34.8550),
    },
    {
      'name': 'Bairro Universitário',
      'city': 'Garanhuns, PE',
      'address': 'Av. Rui Barbosa, 890',
      'coords': LatLng(-8.8900, -36.4920),
    },
    {
      'name': 'Orla Petrolina',
      'city': 'Petrolina, PE',
      'address': 'Av. Cardoso de Sá, 1500',
      'coords': LatLng(-9.3980, -40.5010),
    },
  ];

  final List<Map<String, dynamic>> _salons = const [
    {
      'id': 'salon-1',
      'name': 'Studio Noir Beleza & Estética',
      'category': 'Cabelo & Estética',
      'city': 'Palmares, PE',
      'address': 'Rua da Aurora, 140',
      'rating': 4.9,
      'reviews': 128,
      'featuredService': 'Corte Feminino + Escova Glow',
      'price': 'R\$ 75,00',
      'isOpen': true,
      'location': LatLng(-8.6833, -35.5922),
    },
    {
      'id': 'salon-2',
      'name': 'Barbearia Dom Pedro Imperial',
      'category': 'Barbearia',
      'city': 'Palmares, PE',
      'address': 'Av. Duque de Caxias, 420',
      'rating': 4.8,
      'reviews': 95,
      'featuredService': 'Barboterapia & Fade Navalhado',
      'price': 'R\$ 45,00',
      'isOpen': true,
      'location': LatLng(-8.6845, -35.5910),
    },
    {
      'id': 'salon-3',
      'name': 'Clínica Glow Estética Avançada',
      'category': 'Estética & Massagem',
      'city': 'Palmares, PE',
      'address': 'Praça Mauriti, 80',
      'rating': 5.0,
      'reviews': 74,
      'featuredService': 'Limpeza de Pele Profunda com Led',
      'price': 'R\$ 120,00',
      'isOpen': true,
      'location': LatLng(-8.6820, -35.5940),
    },
    {
      'id': 'salon-4',
      'name': 'Espaço VIP Hair Design',
      'category': 'Cabelo & Unhas',
      'city': 'Palmares, PE',
      'address': 'Av. Agamenon Magalhães, 520',
      'rating': 4.9,
      'reviews': 83,
      'featuredService': 'Selagem Orgânica & Manicure',
      'price': 'R\$ 135,00',
      'isOpen': true,
      'location': LatLng(-8.6890, -35.5890),
    },
    {
      'id': 'salon-5',
      'name': 'Glow Nails & Lash Studio',
      'category': 'Unhas & Sobrancelha',
      'city': 'Palmares, PE',
      'address': 'Rua José Bonifácio, 210',
      'rating': 4.8,
      'reviews': 62,
      'featuredService': 'Alongamento em Fibra + Brow Lamination',
      'price': 'R\$ 90,00',
      'isOpen': true,
      'location': LatLng(-8.6860, -35.5870),
    },

    {
      'id': 'salon-6',
      'name': 'Barbearia da Mata Sul',
      'category': 'Barbearia',
      'city': 'Água Preta, PE',
      'address': 'Rua da Matriz, 55',
      'rating': 4.7,
      'reviews': 49,
      'featuredService': 'Corte Social & Barba Tradicional',
      'price': 'R\$ 40,00',
      'isOpen': true,
      'location': LatLng(-8.7060, -35.5310),
    },
    {
      'id': 'salon-7',
      'name': 'Flor de Lis Spa & Cabelos',
      'category': 'Cabelo & Massagem',
      'city': 'Água Preta, PE',
      'address': 'Av. Barão de Garanhuns, 120',
      'rating': 4.9,
      'reviews': 58,
      'featuredService': 'Escova Modeladora & Drenagem',
      'price': 'R\$ 65,00',
      'isOpen': true,
      'location': LatLng(-8.7040, -35.5330),
    },

    {
      'id': 'salon-8',
      'name': 'Grand Royal Barber Shop',
      'category': 'Barbearia',
      'city': 'Caruaru, PE',
      'address': 'Av. Agamenon Magalhães, 1200',
      'rating': 4.9,
      'reviews': 210,
      'featuredService': 'Corte Degradê & Toalha Quente',
      'price': 'R\$ 60,00',
      'isOpen': true,
      'location': LatLng(-8.2830, -35.9750),
    },
    {
      'id': 'salon-9',
      'name': 'Maison de Beauté Caruaru',
      'category': 'Cabelo & Unhas',
      'city': 'Caruaru, PE',
      'address': 'Rua Silveira Martins, 340',
      'rating': 4.8,
      'reviews': 185,
      'featuredService': 'Alongamento em Gel & Esmaltação',
      'price': 'R\$ 110,00',
      'isOpen': true,
      'location': LatLng(-8.2810, -35.9710),
    },
    {
      'id': 'salon-10',
      'name': 'Studio Divas Cabelo & Estética',
      'category': 'Cabelo & Estética',
      'city': 'Caruaru, PE',
      'address': 'Rua Projetada, 75',
      'rating': 4.9,
      'reviews': 142,
      'featuredService': 'Cronograma Capilar Premium & Escova',
      'price': 'R\$ 130,00',
      'isOpen': true,
      'location': LatLng(-8.2750, -35.9680),
    },
    {
      'id': 'salon-11',
      'name': 'Espaço Renovar Dermo & Spa',
      'category': 'Estética & Massagem',
      'city': 'Caruaru, PE',
      'address': 'Rua 15 de Novembro, 410',
      'rating': 5.0,
      'reviews': 118,
      'featuredService': 'Peeling de Diamante & Massagem Sueca',
      'price': 'R\$ 150,00',
      'isOpen': true,
      'location': LatLng(-8.2855, -35.9725),
    },

    {
      'id': 'salon-12',
      'name': 'L\'Étoile Spa & Estética Premium',
      'category': 'Estética & Massagem',
      'city': 'Recife, PE',
      'address': 'Av. Boa Viagem, 3100',
      'rating': 5.0,
      'reviews': 310,
      'featuredService': 'Massagem Relaxante com Pedras Quentes',
      'price': 'R\$ 160,00',
      'isOpen': true,
      'location': LatLng(-8.1250, -34.8980),
    },
    {
      'id': 'salon-13',
      'name': 'Ateliê dos Cachos & Cor',
      'category': 'Cabelo',
      'city': 'Recife, PE',
      'address': 'Praça de Casa Forte, 450',
      'rating': 4.9,
      'reviews': 245,
      'featuredService': 'Corte a Seco Cachos & Tratamento Acidificante',
      'price': 'R\$ 95,00',
      'isOpen': true,
      'location': LatLng(-8.0320, -34.9180),
    },
    {
      'id': 'salon-14',
      'name': 'Doutor Barba Gentleman Club',
      'category': 'Barbearia',
      'city': 'Recife, PE',
      'address': 'Av. Conselheiro Aguiar, 1500',
      'rating': 4.8,
      'reviews': 190,
      'featuredService': 'Barboterapia com Ozônio & Pigmentação',
      'price': 'R\$ 70,00',
      'isOpen': true,
      'location': LatLng(-8.0980, -34.8870),
    },
    {
      'id': 'salon-15',
      'name': 'Royal Beauty Lounge',
      'category': 'Cabelo & Sobrancelha',
      'city': 'Recife, PE',
      'address': 'Rua da Hora, 620',
      'rating': 4.9,
      'reviews': 160,
      'featuredService': 'Design de Sobrancelha + Make Express',
      'price': 'R\$ 120,00',
      'isOpen': true,
      'location': LatLng(-8.0410, -34.9010),
    },

    {
      'id': 'salon-16',
      'name': 'Ateliê dos Cachos Olinda',
      'category': 'Cabelo',
      'city': 'Olinda, PE',
      'address': 'Rua do Amparo, 210',
      'rating': 5.0,
      'reviews': 130,
      'featuredService': 'Tratamento & Corte Especial Cachos',
      'price': 'R\$ 85,00',
      'isOpen': true,
      'location': LatLng(-8.0130, -34.8550),
    },
    {
      'id': 'salon-17',
      'name': 'Barbearia Quatro Cantos',
      'category': 'Barbearia',
      'city': 'Olinda, PE',
      'address': 'Rua de São Bento, 145',
      'rating': 4.8,
      'reviews': 112,
      'featuredService': 'Corte Clássico & Alinhamento de Barba',
      'price': 'R\$ 50,00',
      'isOpen': true,
      'location': LatLng(-8.0160, -34.8520),
    },

    {
      'id': 'salon-18',
      'name': 'Espaço Beleza & Arte Suíça',
      'category': 'Cabelo & Barba',
      'city': 'Garanhuns, PE',
      'address': 'Av. Rui Barbosa, 890',
      'rating': 4.9,
      'reviews': 105,
      'featuredService': 'Selagem Orgânica & Barboterapia',
      'price': 'R\$ 95,00',
      'isOpen': true,
      'location': LatLng(-8.8900, -36.4920),
    },
    {
      'id': 'salon-19',
      'name': 'Studio Bella Estética Avançada',
      'category': 'Estética & Unhas',
      'city': 'Garanhuns, PE',
      'address': 'Rua XV de Novembro, 102',
      'rating': 4.9,
      'reviews': 88,
      'featuredService': 'Revitalização Facial & Unhas em Gel',
      'price': 'R\$ 105,00',
      'isOpen': true,
      'location': LatLng(-8.8920, -36.4950),
    },

    {
      'id': 'salon-20',
      'name': 'Vale Estética & Bronze',
      'category': 'Estética & Sobrancelha',
      'city': 'Petrolina, PE',
      'address': 'Av. Cardoso de Sá, 1500',
      'rating': 4.8,
      'reviews': 140,
      'featuredService': 'Design de Sobrancelha & Peeling',
      'price': 'R\$ 70,00',
      'isOpen': true,
      'location': LatLng(-9.3980, -40.5010),
    },
    {
      'id': 'salon-21',
      'name': 'Barbearia do Sertão Velho Chico',
      'category': 'Barbearia',
      'city': 'Petrolina, PE',
      'address': 'Rua Souza Filho, 420',
      'rating': 4.9,
      'reviews': 96,
      'featuredService': 'Corte Navalhado & Barba Terapia',
      'price': 'R\$ 50,00',
      'isOpen': true,
      'location': LatLng(-9.3940, -40.5050),
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openLocationPicker() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalContext) {
        String filterQuery = '';
        double tempRadius = _radiusKm;
        LatLng tempCoords = _currentLocation;

        return StatefulBuilder(
          builder: (context, setModalState) {
            final theme = Theme.of(context);
            final colors = theme.colorScheme;

            final filteredLocations = _suggestedLocations.where((loc) {
              if (filterQuery.isEmpty) return true;
              final q = filterQuery.toLowerCase();
              return loc['name'].toString().toLowerCase().contains(q) ||
                  loc['city'].toString().toLowerCase().contains(q) ||
                  loc['address'].toString().toLowerCase().contains(q);
            }).toList();

            int salonsCountInRadius(double r, LatLng coords) {
              return _salons.where((s) {
                final d = _calculateDistanceKm(coords, s['location'] as LatLng);
                return d <= r;
              }).length;
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 36,
                            height: 4,
                            decoration: BoxDecoration(
                              color: colors.outline.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Onde você está?',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(modalContext),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          autofocus: false,
                          onChanged: (val) =>
                              setModalState(() => filterQuery = val.trim()),
                          decoration: InputDecoration(
                            hintText: 'Buscar cidade, bairro ou rua...',
                            prefixIcon: const Icon(Icons.search, size: 20),
                            filled: true,
                            fillColor: colors.surfaceContainerHighest
                                .withValues(alpha: 0.35),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: colors.outline.withValues(alpha: 0.3),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        InkWell(
                          onTap: () {
                            setState(() {
                              _currentAddress = 'Localização Atual (GPS)';
                              _currentCity = 'Palmares, PE';
                              _currentLocation = const LatLng(
                                -8.6833,
                                -35.5922,
                              );
                              _radiusKm = tempRadius;
                            });
                            if (_showMap) {
                              _mapController.move(_currentLocation, 14.5);
                            }
                            Navigator.pop(modalContext);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest.withValues(
                                alpha: 0.25,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: colors.outline.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.my_location,
                                  color: colors.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Usar minha localização atual (GPS)',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      Text(
                                        'Palmares, PE · Centro',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                              fontSize: 11,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Raio máximo: ${tempRadius.toInt()} km',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${salonsCountInRadius(tempRadius, tempCoords)} salões no alcance',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [5.0, 15.0, 30.0, 50.0, 100.0].map((r) {
                              final isSel = tempRadius == r;
                              final count = salonsCountInRadius(r, tempCoords);
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text('${r.toInt()} km ($count)'),
                                  selected: isSel,
                                  onSelected: (_) {
                                    setModalState(() => tempRadius = r);
                                    setState(() => _radiusKm = r);
                                  },
                                  selectedColor: colors.primary,
                                  labelStyle: TextStyle(
                                    color: isSel
                                        ? colors.onPrimary
                                        : colors.onSurface,
                                    fontWeight: isSel
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontSize: 12,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Cidades e Bairros Populares',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (filteredLocations.isEmpty && filterQuery.isNotEmpty)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors.primary.withValues(alpha: 0.15),
                              ),
                              child: Icon(
                                Icons.search,
                                size: 18,
                                color: colors.primary,
                              ),
                            ),
                            title: Text(
                              'Buscar por "$filterQuery"',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              'Definir como cidade ou região ativa',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right, size: 18),
                            onTap: () {
                              final q = filterQuery.toLowerCase();
                              final match = _salons.firstWhere(
                                (s) =>
                                    s['city'].toString().toLowerCase().contains(q) ||
                                    s['name'].toString().toLowerCase().contains(q),
                                orElse: () => _suggestedLocations.firstWhere(
                                  (l) => l['city'].toString().toLowerCase().contains(q),
                                  orElse: () => {
                                    'city': filterQuery,
                                    'location': _currentLocation,
                                  },
                                ),
                              );
                              final foundCoords = (match['location'] ??
                                  match['coords'] ??
                                  _currentLocation) as LatLng;

                              setState(() {
                                _currentCity = (match['city'] ?? filterQuery) as String;
                                _currentAddress = filterQuery;
                                _currentLocation = foundCoords;
                                _radiusKm = tempRadius;
                              });
                              if (_showMap) {
                                _mapController.move(_currentLocation, 14.0);
                              }
                              Navigator.pop(modalContext);
                            },
                          ),
                        ...filteredLocations.map((loc) {
                          final isCurrent = _currentAddress == loc['address'];

                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isCurrent
                                    ? colors.primary.withValues(alpha: 0.15)
                                    : colors.surfaceContainerHighest.withValues(
                                        alpha: 0.35,
                                      ),
                              ),
                              child: Icon(
                                Icons.location_city,
                                size: 18,
                                color: isCurrent
                                    ? colors.primary
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                            title: Text(
                              '${loc['name']} · ${loc['city']}',
                              style: TextStyle(
                                fontWeight: isCurrent
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              loc['address'] as String,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            trailing: isCurrent
                                ? Icon(
                                    Icons.check_circle,
                                    color: colors.primary,
                                    size: 20,
                                  )
                                : const Icon(Icons.chevron_right, size: 18),
                            onTap: () {
                              setState(() {
                                _currentAddress = loc['address'] as String;
                                _currentCity = loc['city'] as String;
                                _currentLocation = loc['coords'] as LatLng;
                                _radiusKm = tempRadius;
                              });
                              if (_showMap) {
                                _mapController.move(_currentLocation, 14.5);
                              }
                              Navigator.pop(modalContext);
                            },
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredSalons = _salons
        .map((s) {
          final loc = s['location'] as LatLng;
          final distKm = _calculateDistanceKm(_currentLocation, loc);
          return {
            ...s,
            'computedDist': distKm,
          };
        })
        .where((s) {
          final status = s['status'] as String? ?? 'APPROVED_ACTIVE';
          if (status != 'APPROVED_ACTIVE') {
            return false;
          }

          final distKm = s['computedDist'] as double;
          if (distKm > _radiusKm) {
            return false;
          }

          if (_selectedCategory != 'Todos') {
            final catQuery = _selectedCategory == 'Estética Facial'
                ? 'estética'
                : _selectedCategory.toLowerCase();
            if (!s['category'].toString().toLowerCase().contains(catQuery)) {
              return false;
            }
          }

          final query = _searchController.text.trim().toLowerCase();
          if (query.isNotEmpty) {
            final name = s['name'].toString().toLowerCase();
            final service = s['featuredService'].toString().toLowerCase();
            final city = s['city'].toString().toLowerCase();
            final address = s['address'].toString().toLowerCase();
            final category = s['category'].toString().toLowerCase();
            return name.contains(query) ||
                service.contains(query) ||
                city.contains(query) ||
                address.contains(query) ||
                category.contains(query);
          }
          return true;
        })
        .toList()
      ..sort((a, b) {
        final distA = a['computedDist'] as double;
        final distB = b['computedDist'] as double;
        return distA.compareTo(distB);
      });

    final isOffline = ref.watch(isOfflineProvider);
    final pendingSyncCount = ref.watch(offlineSyncControllerProvider).pendingItems.length;

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.stationaryGradient,
        ),
        child: SafeArea(
          bottom: false,
          child: NotificationListener<UserScrollNotification>(
            onNotification: (notification) {
              if (notification.direction == ScrollDirection.reverse) {
                if (ref.read(dockVisibilityProvider)) {
                  ref.read(dockVisibilityProvider.notifier).state = false;
                }
              } else if (notification.direction == ScrollDirection.forward ||
                  notification.metrics.pixels <= 10) {
                if (!ref.read(dockVisibilityProvider)) {
                  ref.read(dockVisibilityProvider.notifier).state = true;
                }
              }
              return false;
            },
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: _openLocationPicker,
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  height: 36,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF4F4F5),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: const Color(0xFFE4E4E7)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.location_on_rounded,
                                        size: 14,
                                        color: Colors.black,
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          '$_currentCity · $_currentAddress',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF09090B),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 16,
                                        color: Color(0xFF71717A),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () async {
                                final currentlyOffline = ref.read(isOfflineProvider);
                                ref.read(airplaneModeProvider.notifier).toggle();
                                if (currentlyOffline) {
                                  final synced = await ref
                                      .read(offlineSyncControllerProvider.notifier)
                                      .syncPendingOperations();
                                  if (context.mounted && synced > 0) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '$synced reserva(s) sincronizada(s)!',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                              child: Container(
                                height: 36,
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  color: isOffline
                                      ? AppColors.obsidianBlack
                                      : const Color(0xFFF4F4F5),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isOffline
                                        ? AppColors.obsidianBlack
                                        : const Color(0xFFE4E4E7),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: isOffline ? Colors.white : const Color(0xFF22C55E),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isOffline ? 'Offline ($pendingSyncCount)' : 'Online',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: isOffline
                                            ? Colors.white
                                            : const Color(0xFF09090B),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 36,
                              height: 36,
                              decoration: const BoxDecoration(
                                color: Color(0xFF09090B),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Text(
                                  'D',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'BEM-VINDO AO GLOW',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.4,
                                      color: Color(0xFF71717A),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Olá, Douglas',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.7,
                                      color: Color(0xFF09090B),
                                    ),
                                  ),
                                  SizedBox.shrink(
                                    child: Opacity(
                                      opacity: 0.0,
                                      child: Text('Bom dia,\nDouglas'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (isOffline) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.canvasAlabaster,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.storage_rounded,
                                  size: 15,
                                  color: AppColors.obsidianBlack,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Modo Offline Ativo · Catálogo via cache Drift SQLite.',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (_showMap) ...[
                          const SizedBox(height: 12),
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0.0, end: 1.0),
                            duration: const Duration(milliseconds: 380),
                            curve: Curves.easeOutCubic,
                            builder: (context, val, child) {
                              return Opacity(
                                opacity: val,
                                child: Transform.translate(
                                  offset: Offset(0, 10 * (1.0 - val)),
                                  child: child,
                                ),
                              );
                            },
                            child: Container(
                              height: 200,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(color: const Color(0xFFE4E4E7)),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                children: [
                                  FlutterMap(
                                    mapController: _mapController,
                                    options: MapOptions(
                                      initialCenter: _currentLocation,
                                      initialZoom: 14.0,
                                    ),
                                    children: [
                                      TileLayer(
                                        urlTemplate:
                                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                        userAgentPackageName: 'app.glow.mobile',
                                      ),
                                      MarkerLayer(
                                        markers: [
                                          Marker(
                                            point: _currentLocation,
                                            width: 32,
                                            height: 32,
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.black,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: Colors.white,
                                                  width: 2.0,
                                                ),
                                                boxShadow: const [
                                                  BoxShadow(
                                                    color: Colors.black26,
                                                    blurRadius: 6,
                                                    offset: Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: const Icon(
                                                Icons.my_location,
                                                size: 16,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          ...filteredSalons.map((s) {
                                            final isSelected =
                                                s['id'] == _highlightedSalonId;
                                            return Marker(
                                              point: s['location'] as LatLng,
                                              width: isSelected ? 42 : 34,
                                              height: isSelected ? 42 : 34,
                                              child: GestureDetector(
                                                onTap: () {
                                                  setState(
                                                    () => _highlightedSalonId =
                                                        s['id'] as String,
                                                  );
                                                  _mapController.move(
                                                    s['location'] as LatLng,
                                                    15.0,
                                                  );
                                                },
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    color: isSelected
                                                        ? Colors.black
                                                        : Colors.white,
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                      color: isSelected
                                                          ? Colors.white
                                                          : Colors.black,
                                                      width: isSelected ? 2.5 : 1.5,
                                                    ),
                                                    boxShadow: const [
                                                      BoxShadow(
                                                        color: Colors.black26,
                                                        blurRadius: 6,
                                                        offset: Offset(0, 2),
                                                      ),
                                                    ],
                                                  ),
                                                  child: Icon(
                                                    Icons.storefront_outlined,
                                                    size: isSelected ? 20 : 16,
                                                    color: isSelected
                                                        ? Colors.white
                                                        : Colors.black,
                                                  ),
                                                ),
                                              ),
                                            );
                                          }),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Positioned(
                                    top: 12,
                                    left: 12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.obsidianBlack,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        'Raio ${_radiusKm.toInt()} km · GPS Ativo',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _DiscoverStickyFilterDelegate(
                    searchController: _searchController,
                    onSearchChanged: (_) => setState(() {}),
                    categories: _categories,
                    selectedCategory: _selectedCategory,
                    onCategorySelected: (cat) => setState(() => _selectedCategory = cat),
                    establishmentCount: filteredSalons.length,
                    radiusKm: _radiusKm,
                    showMap: _showMap,
                    onToggleMap: () {
                      setState(() => _showMap = !_showMap);
                      if (_showMap) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _mapController.move(_currentLocation, 14.0);
                        });
                      }
                    },
                  ),
                ),
                    if (filteredSalons.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.location_off_outlined,
                                size: 44,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Nenhum estabelecimento encontrado',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Aumente o raio (${_radiusKm.toInt()} km) ou busque outra cidade.',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 16),
                              FilledButton.tonal(
                                onPressed: _openLocationPicker,
                                child: const Text('Ajustar Raio / Localização'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((context, index) {
                            final salon = filteredSalons[index];
                            final distKm = salon['computedDist'] as double;
                            final distLabel = distKm < 1.0
                                ? '${(distKm * 1000).round()} m'
                                : '${distKm.toStringAsFixed(1)} km';

                            final isHighlighted =
                                salon['id'] == _highlightedSalonId;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: AppColors.canvasWhite,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isHighlighted
                                      ? AppColors.obsidianBlack
                                      : AppColors.borderLight,
                                  width: isHighlighted ? 2.0 : 1.0,
                                ),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(24),
                                onTap: () {
                                  ref
                                      .read(bookingFlowProvider.notifier)
                                      .selectSalon(salon);
                                  context.go(AppRoutes.salon);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (isHighlighted)
                                        Container(
                                          margin: const EdgeInsets.only(bottom: 10),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.obsidianBlack,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.location_on,
                                                size: 11,
                                                color: Colors.white,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Selecionado no Mapa • $distLabel',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 42,
                                            height: 42,
                                            decoration: BoxDecoration(
                                              color: AppColors.canvasAlabaster,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border.all(
                                                color: AppColors.borderLight,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.storefront_outlined,
                                              size: 20,
                                              color: AppColors.obsidianBlack,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        salon['name'] as String,
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          fontSize: 13,
                                                          color: AppColors
                                                              .textPrimary,
                                                        ),
                                                        overflow:
                                                            TextOverflow.ellipsis,
                                                        maxLines: 1,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 4),
                                                    const Icon(
                                                      Icons.verified,
                                                      size: 14,
                                                      color:
                                                          AppColors.obsidianBlack,
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  '${salon['address']} · ${salon['city']} · $distLabel',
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
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.obsidianBlack,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.star,
                                                  size: 12,
                                                  color: Colors.white,
                                                ),
                                                const SizedBox(width: 3),
                                                Text(
                                                  salon['rating'].toString(),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      const Divider(
                                        height: 1,
                                        color: AppColors.borderLight,
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              salon['featuredService'] as String,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12,
                                                color: AppColors.textPrimary,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            salon['price'] as String,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13,
                                              color: AppColors.obsidianBlack,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }, childCount: filteredSalons.length),
                        ),
                      ),
                    const SliverPadding(
                      padding: EdgeInsets.only(bottom: 120),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
  }
}

class _DiscoverStickyFilterDelegate extends SliverPersistentHeaderDelegate {
  _DiscoverStickyFilterDelegate({
    required this.searchController,
    required this.onSearchChanged,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.establishmentCount,
    required this.radiusKm,
    required this.showMap,
    required this.onToggleMap,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final List<Map<String, dynamic>> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final int establishmentCount;
  final double radiusKm;
  final bool showMap;
  final VoidCallback onToggleMap;

  static const double _headerHeight = 156.0;

  @override
  double get minExtent => _headerHeight;

  @override
  double get maxExtent => _headerHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      height: _headerHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: shrinkOffset > 0 || overlapsContent
                ? const Color(0xFFF4F4F5)
                : Colors.transparent,
            width: 1.0,
          ),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 48,
            child: TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Buscar salões, cortes, barbearias...',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF71717A),
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  size: 18,
                  color: Color(0xFF71717A),
                ),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 16),
                        onPressed: () {
                          searchController.clear();
                          onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFFF4F4F5),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFE4E4E7), width: 1),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFE4E4E7), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFF09090B), width: 1),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final label = cat['label'] as String;
                final icon = cat['icon'] as IconData;
                final isSelected = label == selectedCategory;

                return GestureDetector(
                  onTap: () => onCategorySelected(label),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF09090B)
                          : const Color(0xFFF4F4F5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF09090B)
                            : const Color(0xFFE4E4E7),
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icon,
                          size: 13,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF71717A),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF09090B),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 26,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '$establishmentCount estabelecimentos no raio de ${radiusKm.toInt()} km',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                      color: Color(0xFF71717A),
                      letterSpacing: 0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onToggleMap,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          showMap
                              ? Icons.unfold_less_rounded
                              : Icons.unfold_more_rounded,
                          size: 13,
                          color: AppColors.obsidianBlack,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          showMap ? 'Compactar' : 'Expandir Mapa',
                          style: const TextStyle(
                            color: AppColors.obsidianBlack,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _DiscoverStickyFilterDelegate oldDelegate) => true;
}
