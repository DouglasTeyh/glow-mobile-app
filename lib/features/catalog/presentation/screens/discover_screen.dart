import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_providers.dart';
import '../../../../core/config/env.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/glow_bottom_nav.dart';
import '../../../booking/presentation/providers/booking_flow_provider.dart';

double _calculateDistanceKm(LatLng a, LatLng b) {
  const p = 0.017453292519943295;
  final c =
      0.5 -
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

  List<Map<String, dynamic>> _salons = [];
  Timer? _dockDebounceTimer;
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _initRealGps();
    _loadLiveEstablishments();
    _pollingTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) {
        _loadLiveEstablishments();
      }
    });
  }

  Future<void> _initRealGps() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      if (permission == LocationPermission.deniedForever) return;

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 6),
        ),
      );
      if (!mounted) return;
      final realLatLng = LatLng(pos.latitude, pos.longitude);
      setState(() {
        _currentLocation = realLatLng;
        _currentCity = 'Localização Atual';
        _currentAddress =
            '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
      });
      _mapController.move(realLatLng, 14.5);
      await _reverseGeocode(pos.latitude, pos.longitude);
    } catch (_) {}
  }

  Future<void> _reverseGeocode(double lat, double lon) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.getUrl(
        Uri.parse(
          'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=$lat&lon=$lon',
        ),
      );
      req.headers.set('User-Agent', 'GlowMobileApp/1.0');
      final res = await req.close();
      if (res.statusCode == 200) {
        final raw = await res.transform(utf8.decoder).join();
        final data = jsonDecode(raw) as Map<String, dynamic>;
        final addr = data['address'] as Map<String, dynamic>? ?? {};
        final suburb = (addr['suburb'] ?? addr['neighbourhood'] ?? '').toString().trim();
        final city = (addr['city'] ?? addr['town'] ?? addr['village'] ?? addr['municipality'] ?? '').toString().trim();
        final state = (addr['state'] ?? '').toString().trim();
        final uf = state.length == 2 ? state.toUpperCase() : _ufFromState(state);
        final parts = <String>[];
        if (suburb.isNotEmpty) parts.add(suburb);
        if (city.isNotEmpty) parts.add(uf.isNotEmpty ? '$city - $uf' : city);
        if (parts.isNotEmpty && mounted) {
          setState(() => _currentCity = parts.join(', '));
        }
      }
      client.close();
    } catch (_) {}
  }

  String _ufFromState(String state) {
    const map = {
      'Pernambuco': 'PE',
      'São Paulo': 'SP',
      'Rio de Janeiro': 'RJ',
      'Minas Gerais': 'MG',
      'Bahia': 'BA',
      'Ceará': 'CE',
      'Alagoas': 'AL',
      'Paraíba': 'PB',
      'Rio Grande do Norte': 'RN',
      'Sergipe': 'SE',
    };
    return map[state] ?? '';
  }

  @override
  void reassemble() {
    super.reassemble();
    _loadLiveEstablishments();
  }

  Future<void> _loadLiveEstablishments() async {
    try {
      final db = ref.read(appDatabaseProvider);
      final cached = await db.getCachedEstablishments();
      if (cached.isNotEmpty && mounted) {
        setState(() {
          _salons = cached
              .map(
                (c) => {
                  'id': c.id,
                  'name': c.name,
                  'category': c.category.isNotEmpty ? c.category : 'Cabelo',
                  'city': 'Palmares, PE',
                  'address': c.address,
                  'rating': c.rating > 0 ? c.rating : 5.0,
                  'reviews': 0,
                  'featuredService': 'Serviço cadastrado',
                  'price': 'A consultar',
                  'isOpen': c.isOpen,
                  'location': LatLng(
                    c.latitude ?? -8.6833,
                    c.longitude ?? -35.5897,
                  ),
                },
              )
              .toList();
        });
      }

      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.getUrl(Uri.parse('${Env.apiBaseUrl}/api/v1/establishments'));
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final list = jsonDecode(body) as List<dynamic>;
        final List<Map<String, dynamic>> loaded = [];
        final List<LocalEstablishmentsCompanion> dbCompanions = [];
        final now = DateTime.now();

        for (final item in list) {
          final map = item as Map<String, dynamic>;
          final estId = map['establishmentId']?.toString() ?? '';
          final name = map['establishmentName']?.toString() ?? '';
          final lat = (map['latitude'] as num?)?.toDouble() ?? -8.6833;
          final lng = (map['longitude'] as num?)?.toDouble() ?? -35.5897;
          final address = map['addressSummary']?.toString() ?? '';
          final city = map['city']?.toString() ?? 'Palmares, PE';

          String featSrv = 'Serviços cadastrados';
          String priceLabel = 'A consultar';
          if (map['services'] is List && (map['services'] as List).isNotEmpty) {
            final s0 = (map['services'] as List).first as Map<String, dynamic>;
            featSrv = s0['name']?.toString() ?? featSrv;
            final pr = (s0['fullPrice'] as num?)?.toDouble();
            if (pr != null) {
              priceLabel = 'R\$ ${pr.toStringAsFixed(2).replaceAll(".", ",")}';
            }
          }

          loaded.add({
            'id': estId,
            'name': name,
            'status': map['status']?.toString() ?? 'APPROVED_ACTIVE',
            'category': 'Cabelo & Estética',
            'city': city,
            'address': address,
            'rating': 5.0,
            'reviews': 0,
            'featuredService': featSrv,
            'price': priceLabel,
            'isOpen': true,
            'location': LatLng(lat, lng),
            'raw': map,
          });

          dbCompanions.add(
            LocalEstablishmentsCompanion.insert(
              id: estId,
              name: name,
              category: const Value('Cabelo & Estética'),
              address: Value(address),
              latitude: Value(lat),
              longitude: Value(lng),
              rating: const Value(5.0),
              isOpen: const Value(true),
              cachedAt: now,
            ),
          );
        }

        if (mounted) {
          setState(() {
            _salons = loaded;
          });
        }
        await db.cacheEstablishments(dbCompanions);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _dockDebounceTimer?.cancel();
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
                              _radiusKm = tempRadius;
                            });
                            Navigator.pop(modalContext);
                            _initRealGps();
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
                                        'Localização atual via GPS',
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
                            children: [5.0, 10.0, 15.0].map((r) {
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
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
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
                                    s['city'].toString().toLowerCase().contains(
                                      q,
                                    ) ||
                                    s['name'].toString().toLowerCase().contains(
                                      q,
                                    ),
                                orElse: () => _suggestedLocations.firstWhere(
                                  (l) => l['city']
                                      .toString()
                                      .toLowerCase()
                                      .contains(q),
                                  orElse: () => {
                                    'city': filterQuery,
                                    'location': _currentLocation,
                                  },
                                ),
                              );
                              final foundCoords =
                                  (match['location'] ??
                                          match['coords'] ??
                                          _currentLocation)
                                      as LatLng;

                              setState(() {
                                _currentCity =
                                    (match['city'] ?? filterQuery) as String;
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
    final filteredSalons =
        _salons
            .map((s) {
              final loc = s['location'] as LatLng;
              final distKm = _calculateDistanceKm(_currentLocation, loc);
              return {...s, 'computedDist': distKm};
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
                if (!s['category'].toString().toLowerCase().contains(
                  catQuery,
                )) {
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

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.stationaryGradient),
        child: SafeArea(
          bottom: false,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollUpdateNotification) {
                final delta = notification.scrollDelta;
                if (delta != null && delta > 2.0) {
                  if (ref.read(dockVisibilityProvider)) {
                    ref.read(dockVisibilityProvider.notifier).state = false;
                  }
                  _dockDebounceTimer?.cancel();
                  _dockDebounceTimer = Timer(
                    const Duration(milliseconds: 180),
                    () {
                      if (mounted && !ref.read(dockVisibilityProvider)) {
                        ref.read(dockVisibilityProvider.notifier).state = true;
                      }
                    },
                  );
                } else if (delta != null && delta < -1.0) {
                  _dockDebounceTimer?.cancel();
                  if (!ref.read(dockVisibilityProvider)) {
                    ref.read(dockVisibilityProvider.notifier).state = true;
                  }
                }
              } else if (notification is ScrollEndNotification ||
                  (notification is UserScrollNotification &&
                      notification.direction == ScrollDirection.idle)) {
                _dockDebounceTimer?.cancel();
                if (!ref.read(dockVisibilityProvider)) {
                  ref.read(dockVisibilityProvider.notifier).state = true;
                }
              }
              return false;
            },
            child: RefreshIndicator(
              onRefresh: _loadLiveEstablishments,
              color: Colors.black,
              backgroundColor: Colors.white,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Olá, ${ref.watch(authActiveUserProfileProvider)?.fullName.trim().split(RegExp(r'\s+')).firstOrNull ?? 'Visitante'}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.6,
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
                              const SizedBox(width: 12),
                              Flexible(
                                child: Semantics(
                                  label: 'Alterar localização atual',
                                  button: true,
                                  child: Tooltip(
                                    message:
                                        'Selecionar cidade e raio de busca',
                                    child: InkWell(
                                      onTap: _openLocationPicker,
                                      borderRadius: BorderRadius.circular(20),
                                      child: Container(
                                        height: 36,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF3F3F1),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFF09090B)
                                                .withValues(alpha: 0.1),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.location_on_rounded,
                                              size: 14,
                                              color: Color(0xFF09090B),
                                            ),
                                            const SizedBox(width: 5),
                                            Flexible(
                                              child: Text(
                                                _currentCity,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF09090B),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 2),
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
                                ),
                              ),
                            ],
                          ),
                          if (false && isOffline) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.canvasAlabaster,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.borderLight,
                                ),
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
                                  border: Border.all(
                                    color: const Color(0xFFE4E4E7),
                                  ),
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
                                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                          userAgentPackageName:
                                              'app.glow.mobile',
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
                                                  s['id'] ==
                                                  _highlightedSalonId;
                                              return Marker(
                                                point: s['location'] as LatLng,
                                                width: isSelected ? 42 : 34,
                                                height: isSelected ? 42 : 34,
                                                child: GestureDetector(
                                                  onTap: () {
                                                    setState(
                                                      () =>
                                                          _highlightedSalonId =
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
                                                        width: isSelected
                                                            ? 2.5
                                                            : 1.5,
                                                      ),
                                                      boxShadow: const [
                                                        BoxShadow(
                                                          color: Colors.black26,
                                                          blurRadius: 6,
                                                          offset: Offset(0, 2),
                                                        ),
                                                      ],
                                                    ),
                                                    child: () {
                                                      final rawMap = s['raw'] as Map<String, dynamic>?;
                                                      final logoB64 = rawMap?['logoBase64']?.toString() ?? '';
                                                      if (logoB64.isNotEmpty) {
                                                        try {
                                                          return ClipOval(
                                                            child: Image.memory(
                                                              base64Decode(logoB64),
                                                              fit: BoxFit.cover,
                                                            ),
                                                          );
                                                        } catch (_) {}
                                                      }
                                                      return Icon(
                                                        Icons.storefront_outlined,
                                                        size: isSelected ? 20 : 16,
                                                        color: isSelected ? Colors.white : Colors.black,
                                                      );
                                                    }(),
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
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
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
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 24,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${filteredSalons.length} estabelecimentos no raio de ${_radiusKm.toInt()} km',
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
                                  onTap: () {
                                    setState(() => _showMap = !_showMap);
                                    if (_showMap) {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                            _mapController.move(
                                              _currentLocation,
                                              14.0,
                                            );
                                          });
                                    }
                                  },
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
                                          _showMap
                                              ? Icons.unfold_less_rounded
                                              : Icons.unfold_more_rounded,
                                          size: 13,
                                          color: AppColors.obsidianBlack,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          _showMap
                                              ? 'Compactar'
                                              : 'Expandir Mapa',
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
                    ),
                  ),
                  SliverAppBar(
                    pinned: true,
                    floating: false,
                    automaticallyImplyLeading: false,
                    toolbarHeight: 122,
                    collapsedHeight: 122,
                    expandedHeight: 122,
                    backgroundColor: Colors.transparent,
                    surfaceTintColor: Colors.transparent,
                    elevation: 0,
                    flexibleSpace: FlexibleSpaceBar(
                      background: Container(
                        color: Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: 46,
                              child: TextField(
                                controller: _searchController,
                                onChanged: (_) => setState(() {}),
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText:
                                      'Buscar salões, cortes, barbearias...',
                                  hintStyle: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF71717A),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search,
                                    size: 18,
                                    color: Color(0xFF71717A),
                                  ),
                                  suffixIcon: _searchController.text.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.clear,
                                            size: 16,
                                          ),
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(() {});
                                          },
                                        )
                                      : null,
                                  filled: true,
                                  fillColor: const Color(0xFFFAFAFA),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color: const Color(0xFF09090B)
                                          .withValues(alpha: 0.12),
                                      width: 1,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color: const Color(0xFF09090B)
                                          .withValues(alpha: 0.12),
                                      width: 1,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF09090B),
                                      width: 1.4,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 36,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _categories.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final cat = _categories[index];
                                  final label = cat['label'] as String;
                                  final icon = cat['icon'] as IconData;
                                  final isSelected = label == _selectedCategory;

                                  return GestureDetector(
                                    onTap: () => setState(
                                      () => _selectedCategory = label,
                                    ),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFF09090B)
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: isSelected
                                              ? const Color(0xFF09090B)
                                              : const Color(0xFF09090B)
                                                    .withValues(alpha: 0.14),
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Icon(
                                            icon,
                                            size: 14,
                                            color: isSelected
                                                ? Colors.white
                                                : const Color(0xFF09090B),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            label,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              height: 1.0,
                                              fontWeight: FontWeight.w600,
                                              color: isSelected
                                                  ? Colors.white
                                                  : const Color(0xFF09090B),
                                              letterSpacing: -0.1,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (filteredSalons.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: const Color(0xFFE4E4E7),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 16,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFF4F4F5),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.storefront_outlined,
                                    size: 28,
                                    color: Color(0xFF09090B),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                const Text(
                                  'Nenhum estabelecimento encontrado',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                    color: Color(0xFF242424),
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  'Ainda não encontramos estabelecimentos neste raio de busca. Tente ampliar o raio ou escolher outra região.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFF71717A),
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                InkWell(
                                  onTap: () => setState(() => _radiusKm = 15.0),
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    height: 48,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFB8EB0E),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text(
                                      'Ampliar raio para 15 km',
                                      style: TextStyle(
                                        color: Color(0xFF242424),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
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
                            margin: const EdgeInsets.only(bottom: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isHighlighted
                                    ? const Color(0xFF09090B)
                                    : const Color(0xFF09090B)
                                          .withValues(alpha: 0.12),
                                width: isHighlighted ? 1.8 : 1.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () {
                                ref
                                    .read(bookingFlowProvider.notifier)
                                    .selectSalon(salon);
                                context.go(AppRoutes.salon);
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (isHighlighted)
                                      Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 10,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.obsidianBlack,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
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
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            border: Border.all(
                                              color: AppColors.borderLight,
                                            ),
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: () {
                                            final rawMap = salon['raw'] as Map<String, dynamic>?;
                                            final logoB64 = rawMap?['logoBase64']?.toString() ?? '';
                                            if (logoB64.isNotEmpty) {
                                              try {
                                                return Image.memory(
                                                  base64Decode(logoB64),
                                                  fit: BoxFit.cover,
                                                );
                                              } catch (_) {}
                                            }
                                            return const Icon(
                                              Icons.storefront_outlined,
                                              size: 20,
                                              color: AppColors.obsidianBlack,
                                            );
                                          }(),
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
                                                  color:
                                                      AppColors.textSecondary,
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
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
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
                                  ],
                                ),
                              ),
                            ),
                          );
                        }, childCount: filteredSalons.length),
                      ),
                    ),
                  const SliverPadding(padding: EdgeInsets.only(bottom: 120)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
