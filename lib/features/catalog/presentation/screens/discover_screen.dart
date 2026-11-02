import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_bottom_nav.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key, this.showStandaloneNav = true});

  final bool showStandaloneNav;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final MapController _mapController = MapController();
  final _searchController = TextEditingController();

  String _selectedCategory = 'Todos';
  double _radiusKm = 5.0;
  bool _showMap = true;

  // iFood-style location state
  String _currentAddress = 'Rua da Aurora, 140';
  String _currentCity = 'Palmares, PE';
  LatLng _currentLocation = const LatLng(-8.6833, -35.5922);

  final List<Map<String, dynamic>> _categories = const [
    {'label': 'Todos', 'icon': Icons.auto_awesome},
    {'label': 'Cabelo', 'icon': Icons.content_cut},
    {'label': 'Barba', 'icon': Icons.face_retouching_natural},
    {'label': 'Unhas', 'icon': Icons.brush_outlined},
    {'label': 'Estética', 'icon': Icons.spa_outlined},
    {'label': 'Sobrancelha', 'icon': Icons.remove_red_eye_outlined},
    {'label': 'Massagem', 'icon': Icons.self_improvement_outlined},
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
      'name': 'Santa Rosa',
      'city': 'Caruaru, PE',
      'address': 'Av. Agamenon Magalhães, 1200',
      'coords': LatLng(-8.2830, -35.9750),
    },
    {
      'name': 'Maurício de Nassau',
      'city': 'Caruaru, PE',
      'address': 'Rua Silveira Martins, 340',
      'coords': LatLng(-8.2810, -35.9710),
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
  ];

  final List<Map<String, dynamic>> _salons = const [
    {
      'id': 'salon-1',
      'name': 'Studio Noir Beleza',
      'category': 'Cabelo & Estética',
      'city': 'Palmares, PE',
      'address': 'Rua da Aurora, 140',
      'distance': '800 m',
      'rating': 4.9,
      'featuredService': 'Corte + Escova',
      'price': 'R\$ 75,00',
      'isOpen': true,
      'location': LatLng(-8.6833, -35.5922),
    },
    {
      'id': 'salon-2',
      'name': 'Barbearia Imperial',
      'category': 'Barbearia',
      'city': 'Palmares, PE',
      'address': 'Av. Duque de Caxias, 420',
      'distance': '1.2 km',
      'rating': 4.8,
      'featuredService': 'Barboterapia Tradicional',
      'price': 'R\$ 45,00',
      'isOpen': true,
      'location': LatLng(-8.6845, -35.5910),
    },
    {
      'id': 'salon-3',
      'name': 'Clínica Glow Estética',
      'category': 'Estética Avançada',
      'city': 'Palmares, PE',
      'address': 'Praça Mauriti, 80',
      'distance': '1.8 km',
      'rating': 5.0,
      'featuredService': 'Limpeza de Pele Profunda',
      'price': 'R\$ 120,00',
      'isOpen': true,
      'location': LatLng(-8.6820, -35.5940),
    },
    {
      'id': 'salon-4',
      'name': 'Grand Royal Barber',
      'category': 'Barbearia',
      'city': 'Caruaru, PE',
      'address': 'Av. Agamenon Magalhães, 1200',
      'distance': '900 m',
      'rating': 4.9,
      'featuredService': 'Corte Masculino Degradê',
      'price': 'R\$ 60,00',
      'isOpen': true,
      'location': LatLng(-8.2830, -35.9750),
    },
    {
      'id': 'salon-5',
      'name': 'Maison de Beauté',
      'category': 'Cabelo & Unhas',
      'city': 'Caruaru, PE',
      'address': 'Rua Silveira Martins, 340',
      'distance': '1.5 km',
      'rating': 4.8,
      'featuredService': 'Alongamento em Gel',
      'price': 'R\$ 110,00',
      'isOpen': true,
      'location': LatLng(-8.2810, -35.9710),
    },
    {
      'id': 'salon-6',
      'name': 'L\'Étoile Spa & Estética',
      'category': 'Estética & Massagem',
      'city': 'Recife, PE',
      'address': 'Av. Boa Viagem, 3100',
      'distance': '1.1 km',
      'rating': 5.0,
      'featuredService': 'Massagem Relaxante com Pedras',
      'price': 'R\$ 160,00',
      'isOpen': true,
      'location': LatLng(-8.1250, -34.8980),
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
                        // Drag Handle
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
                        // Search bar inside modal
                        TextField(
                          autofocus: false,
                          onChanged: (val) =>
                              setModalState(() => filterQuery = val.trim()),
                          decoration: InputDecoration(
                            hintText: 'Buscar rua, bairro ou cidade...',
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
                        // Current GPS button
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
                            _mapController.move(_currentLocation, 14.5);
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
                                        'Usar minha localização atual',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      Text(
                                        'Ativa o GPS para encontrar salões próximos',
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
                        // Search Radius selector
                        Text(
                          'Raio máximo de busca: ${tempRadius.toInt()} km',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [2.0, 5.0, 10.0, 20.0].map((r) {
                            final isSel = tempRadius == r;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text('${r.toInt()} km'),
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
                        const SizedBox(height: 16),
                        Text(
                          'Cidades e Bairros Populares',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Location list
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
                              _mapController.move(_currentLocation, 14.5);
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // Filter salons by location, category and search query
    final filteredSalons = _salons.where((s) {
      // City / region filter
      final salonCity = s['city'].toString().toLowerCase();
      final selectedCityRoot = _currentCity
          .split(',')
          .first
          .trim()
          .toLowerCase();
      if (!salonCity.contains(selectedCityRoot) &&
          _currentAddress != 'Localização Atual (GPS)') {
        return false;
      }

      // Category filter
      if (_selectedCategory != 'Todos' &&
          !s['category'].toString().toLowerCase().contains(
            _selectedCategory.toLowerCase(),
          )) {
        return false;
      }

      // Query filter
      final query = _searchController.text.trim().toLowerCase();
      if (query.isNotEmpty) {
        final name = s['name'].toString().toLowerCase();
        final service = s['featuredService'].toString().toLowerCase();
        return name.contains(query) || service.contains(query);
      }
      return true;
    }).toList();

    return Scaffold(
      body: Stack(
        children: [
          // Camada 1: O conteúdo rolável do ecrã ocupando todo o espaço
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DESCOBRIR SALÕES',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // iFood-Style Location Selector Bar
                        InkWell(
                          onTap: _openLocationPicker,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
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
                                  Icons.location_on,
                                  size: 20,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              _currentAddress,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            size: 18,
                                            color: colors.primary,
                                          ),
                                        ],
                                      ),
                                      Text(
                                        '$_currentCity · Raio ${_radiusKm.toInt()} km ativo',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                              fontSize: 11,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    _showMap
                                        ? Icons.view_list
                                        : Icons.map_outlined,
                                  ),
                                  tooltip: _showMap
                                      ? 'Ocultar mapa'
                                      : 'Exibir mapa',
                                  onPressed: () =>
                                      setState(() => _showMap = !_showMap),
                                ),
                              ],
                            ),
                          ),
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
                            fillColor: colors.surfaceContainerHighest
                                .withValues(alpha: 0.4),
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
                        const SizedBox(height: 14),
                        // Categories Carousel as CIRCLES with ICONS
                        SizedBox(
                          height: 84,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _categories.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, index) {
                              final cat = _categories[index];
                              final label = cat['label'] as String;
                              final icon = cat['icon'] as IconData;
                              final isSelected = label == _selectedCategory;

                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedCategory = label),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 200,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      width: 54,
                                      height: 54,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isSelected
                                            ? colors.primary
                                            : colors.surfaceContainerHighest
                                                  .withValues(alpha: 0.35),
                                        border: Border.all(
                                          color: isSelected
                                              ? colors.primary
                                              : colors.outline.withValues(
                                                  alpha: 0.25,
                                                ),
                                          width: isSelected ? 2 : 1,
                                        ),
                                        boxShadow: isSelected
                                            ? [
                                                BoxShadow(
                                                  color: colors.primary
                                                      .withValues(alpha: 0.25),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 3),
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: Center(
                                        child: Icon(
                                          icon,
                                          size: 24,
                                          color: isSelected
                                              ? colors.onPrimary
                                              : colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? colors.onSurface
                                            : colors.onSurfaceVariant,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ],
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
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      clipBehavior: Clip.none,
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
                                mapController: _mapController,
                                options: MapOptions(
                                  initialCenter: _currentLocation,
                                  initialZoom: 14.5,
                                ),
                                children: [
                                  TileLayer(
                                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                    userAgentPackageName: 'app.glow.mobile',
                                  ),
                                  MarkerLayer(
                                    markers: [
                                      // User location pin
                                      Marker(
                                        point: _currentLocation,
                                        width: 32,
                                        height: 32,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.blueAccent,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2.5,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: 0.3,
                                                ),
                                                blurRadius: 6,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: const Icon(
                                            Icons.person_pin_circle,
                                            size: 18,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      // Salons pins
                                      ...filteredSalons.map((s) {
                                        return Marker(
                                          point: s['location'] as LatLng,
                                          width: 36,
                                          height: 36,
                                          child: GestureDetector(
                                            onTap: () =>
                                                context.go(AppRoutes.salon),
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: colors.primary,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: colors.onPrimary,
                                                  width: 2,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black
                                                        .withValues(
                                                          alpha: 0.25,
                                                        ),
                                                    blurRadius: 6,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                              child: Icon(
                                                Icons.store,
                                                size: 18,
                                                color: colors.onPrimary,
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (filteredSalons.isEmpty)
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.location_off_outlined,
                                    size: 48,
                                    color: colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Nenhum estabelecimento encontrado',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tente aumentar o raio de busca ou selecionar outra cidade.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  FilledButton.tonal(
                                    onPressed: _openLocationPicker,
                                    child: const Text('Alterar Localização'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.only(
                              top: 16,
                              left: 16,
                              right: 16,
                              bottom: 120, // espaço livre para o último card passar acima da navbar flutuante ao rolar
                            ),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final salon = filteredSalons[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 14),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: BorderSide(
                                      color: colors.outline.withValues(
                                        alpha: 0.3,
                                      ),
                                    ),
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () => context.go(AppRoutes.salon),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                width: 44,
                                                height: 44,
                                                decoration: BoxDecoration(
                                                  color: colors
                                                      .surfaceContainerHighest,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: const Icon(
                                                  Icons.storefront,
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
                                                      style: theme
                                                          .textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      '${salon['address']} · ${salon['distance']}',
                                                      style: theme
                                                          .textTheme
                                                          .bodySmall
                                                          ?.copyWith(
                                                            color: colors
                                                                .onSurfaceVariant,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: colors.primary,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons.star,
                                                      size: 14,
                                                      color: colors.onPrimary,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      salon['rating']
                                                          .toString(),
                                                      style: TextStyle(
                                                        color: colors.onPrimary,
                                                        fontWeight:
                                                            FontWeight.bold,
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
                                          const SizedBox(height: 12),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  salon['featuredService']
                                                      as String,
                                                  style: theme
                                                      .textTheme
                                                      .bodyMedium
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                              Text(
                                                salon['price'] as String,
                                                style: theme
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w800,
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
          ),

          // Camada 2: A Navbar Flutuante suspensa por cima
          if (widget.showStandaloneNav)
            const Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: GlowBottomNav(currentIndex: 0),
            ),
        ],
      ),
    );
  }
}
