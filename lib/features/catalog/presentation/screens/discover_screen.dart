import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_bottom_nav.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  String _selectedCategory = 'Todos';
  double _radiusKm = 5.0;
  bool _showMap = true;
  final _searchController = TextEditingController();

  final List<String> _categories = [
    'Todos',
    'Cabelo',
    'Barba',
    'Unhas',
    'Estética',
    'Sobrancelha',
  ];

  final List<Map<String, dynamic>> _salons = [
    {
      'id': 'salon-1',
      'name': 'Studio Noir Beleza',
      'category': 'Cabelo & Estética',
      'address': 'Rua da Aurora, 140',
      'distance': '800 m',
      'rating': 4.9,
      'featuredService': 'Corte + Escova',
      'price': 'R\$ 75,00',
      'isOpen': true,
      'location': const LatLng(-8.6833, -35.5922),
    },
    {
      'id': 'salon-2',
      'name': 'Barbearia Imperial',
      'category': 'Barbearia',
      'address': 'Av. Duque de Caxias, 420',
      'distance': '1.2 km',
      'rating': 4.8,
      'featuredService': 'Barboterapia Tradicional',
      'price': 'R\$ 45,00',
      'isOpen': true,
      'location': const LatLng(-8.6845, -35.5910),
    },
    {
      'id': 'salon-3',
      'name': 'Clínica Glow Estética',
      'category': 'Estética Avançada',
      'address': 'Praça Mauriti, 80',
      'distance': '1.8 km',
      'rating': 5.0,
      'featuredService': 'Limpeza de Pele Profunda',
      'price': 'R\$ 120,00',
      'isOpen': true,
      'location': const LatLng(-8.6820, -35.5940),
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final filteredSalons = _salons.where((s) {
      if (_selectedCategory != 'Todos' &&
          !s['category'].toString().toLowerCase().contains(
            _selectedCategory.toLowerCase(),
          )) {
        return false;
      }
      final query = _searchController.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        final name = s['name'].toString().toLowerCase();
        final service = s['featuredService'].toString().toLowerCase();
        return name.contains(query) || service.contains(query);
      }
      return true;
    }).toList();

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'TELA 04',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'DESCOBRIR SALÕES',
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(
                          _showMap ? Icons.view_list : Icons.map_outlined,
                        ),
                        tooltip: _showMap ? 'Ocultar mapa' : 'Exibir mapa',
                        onPressed: () => setState(() => _showMap = !_showMap),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        'Palmares, PE · Raio ${_radiusKm.toInt()} km ativo',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      PopupMenuButton<double>(
                        initialValue: _radiusKm,
                        onSelected: (val) => setState(() => _radiusKm = val),
                        child: Text(
                          'Alterar raio',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 3.0, child: Text('3 km')),
                          const PopupMenuItem(value: 5.0, child: Text('5 km')),
                          const PopupMenuItem(
                            value: 10.0,
                            child: Text('10 km'),
                          ),
                          const PopupMenuItem(
                            value: 20.0,
                            child: Text('20 km'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Buscar cortes, sobrancelhas...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: colors.surfaceContainerHighest.withValues(
                        alpha: 0.4,
                      ),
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
                  const SizedBox(height: 12),
                  // Categories Carousel
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final cat = _categories[index];
                        final isSelected = cat == _selectedCategory;
                        return ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? colors.onPrimary
                                : colors.onSurface,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.normal,
                            fontSize: 12,
                          ),
                          backgroundColor: colors.surfaceContainerHighest
                              .withValues(alpha: 0.3),
                          selectedColor: colors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Map or Salons List
            Expanded(
              child: CustomScrollView(
                slivers: [
                  if (_showMap)
                    SliverToBoxAdapter(
                      child: Container(
                        height: 160,
                        margin: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: colors.outline.withValues(alpha: 0.3),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: FlutterMap(
                          options: const MapOptions(
                            initialCenter: LatLng(-8.6833, -35.5922),
                            initialZoom: 14.5,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'app.glow.mobile',
                            ),
                            MarkerLayer(
                              markers: _salons.map((s) {
                                return Marker(
                                  point: s['location'] as LatLng,
                                  width: 36,
                                  height: 36,
                                  child: GestureDetector(
                                    onTap: () => context.go(AppRoutes.salon),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: colors.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: colors.onPrimary,
                                          width: 2,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.store,
                                        size: 18,
                                        color: colors.onPrimary,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final salon = filteredSalons[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: colors.outline.withValues(alpha: 0.3),
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => context.go(AppRoutes.salon),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: colors.surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.storefront_outlined,
                                          color: colors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              salon['name'] as String,
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${salon['address']} · ${salon['distance']}',
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color:
                                                        colors.onSurfaceVariant,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colors.primary,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.star,
                                              size: 14,
                                              color: colors.onPrimary,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${salon['rating']}',
                                              style: TextStyle(
                                                color: colors.onPrimary,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  const Divider(height: 1),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        salon['featuredService'] as String,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      Text(
                                        salon['price'] as String,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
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
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const GlowBottomNav(currentIndex: 0),
    );
  }
}
