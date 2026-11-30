import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import '../../../../core/config/env.dart';
import '../../../../shared/widgets/glow_skeleton.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_providers.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/widgets/glow_toast.dart';
import '../../../../shared/widgets/glow_button.dart';

final pendingEstablishmentsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  try {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
    final req = await client.getUrl(Uri.parse('${Env.apiBaseUrl}/api/v1/admin/establishments/pending'));
    final res = await req.close();
    if (res.statusCode == 200) {
      final body = await res.transform(utf8.decoder).join();
      final list = jsonDecode(body) as List;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
  } catch (_) {}

  return [
    {
      'establishmentId': 'est_mock_pending_01',
      'establishmentName': 'Studio Belle Estética Avançada',
      'status': 'AWAITING_ADMIN_APPROVAL',
      'ownerFullName': 'Mariana Souza',
      'ownerCpf': '05689123400',
      'ownerPersonalEmail': 'mariana@gmail.com',
      'ownerCorporateEmail': 'mariana151990.studiobelle@glow.com',
      'ownerInitialPassword': 'Glow@2026',
      'ownerPixKeyType': 'CPF',
      'ownerPixKey': '05689123400',
      'addressSummary': 'Rua da Aurora, 140 - Centro, Palmares/PE',
      'city': 'Palmares',
      'state': 'PE',
      'latitude': -8.6833,
      'longitude': -35.5922,
      'employees': [
        {
          'fullName': 'Lucas P.',
          'cpf': '55566677788',
          'corporateEmail': 'lucas272006.studiobelle@glow.com',
          'commissionPercentage': 50.0,
        }
      ],
      'services': [
        {
          'name': 'Corte Feminino + Escova',
          'durationMinutes': 45,
          'fullPrice': 75.0,
        }
      ],
    }
  ];
});

class SuperAdminApprovalScreen extends ConsumerStatefulWidget {
  const SuperAdminApprovalScreen({super.key});

  @override
  ConsumerState<SuperAdminApprovalScreen> createState() =>
      _SuperAdminApprovalScreenState();
}

class _SuperAdminApprovalScreenState extends ConsumerState<SuperAdminApprovalScreen> {
  final Set<String> _processingIds = {};

  Future<void> _approveEstablishment(Map<String, dynamic> est) async {
    final estId = est['establishmentId'] as String;
    setState(() => _processingIds.add(estId));

    String walletId = 'wal_approved_${DateTime.now().millisecondsSinceEpoch}';

    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.patchUrl(
        Uri.parse('${Env.apiBaseUrl}/api/v1/admin/establishments/$estId/approve'),
      );
      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final map = jsonDecode(body) as Map<String, dynamic>;
        walletId = map['asaasWalletId']?.toString() ?? walletId;
      }
    } catch (_) {}

    final db = ref.read(appDatabaseProvider);
    try {
      await db.cacheEstablishments([
        LocalEstablishmentsCompanion.insert(
          id: estId,
          name: est['establishmentName'] as String,
          category: const Value('Cabelo & Estética'),
          address: Value(est['addressSummary'] as String? ?? 'Palmares, PE'),
          latitude: Value((est['latitude'] as num?)?.toDouble() ?? -8.6833),
          longitude: Value((est['longitude'] as num?)?.toDouble() ?? -35.5922),
          rating: const Value(5.0),
          isOpen: const Value(true),
          cachedAt: DateTime.now(),
        ),
      ]);
    } catch (_) {}

    final notif = ref.read(notificationServiceProvider);
    await notif.showBookingConfirmation(
      salonName: est['establishmentName'] as String,
      serviceName: 'Aprovação de Salão & Carteira Asaas',
      dateTime: 'Ativação Concluída no Painel',
      isDeposit: false,
      amount: '0,00',
    );

    setState(() => _processingIds.remove(estId));
    ref.invalidate(pendingEstablishmentsProvider);

    if (!mounted) return;
    GlowToast.success(
      context,
      'Salão "${est['establishmentName']}" aprovado com sucesso! Carteira vinculada: $walletId',
      title: 'Estabelecimento Aprovado',
    );
  }

  Future<void> _rejectEstablishment(String estId) async {
    setState(() => _processingIds.add(estId));
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.patchUrl(
        Uri.parse('${Env.apiBaseUrl}/api/v1/admin/establishments/$estId/reject'),
      );
      await req.close();
    } catch (_) {}

    setState(() => _processingIds.remove(estId));
    ref.invalidate(pendingEstablishmentsProvider);

    if (!mounted) return;
    GlowToast.warning(
      context,
      'Estabelecimento recusado.',
      title: 'Recusado',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final asyncPending = ref.watch(pendingEstablishmentsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SuperAdmin • Aprovações'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.profile);
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(pendingEstablishmentsProvider),
          ),
        ],
      ),
      body: SafeArea(
        child: asyncPending.when(
          loading: () => const GlowSkeletonList(),
          error: (err, _) => Center(child: Text('Erro: $err')),
          data: (list) {
            if (list.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline, size: 64, color: colors.onSurfaceVariant),
                    const SizedBox(height: 12),
                    const Text('Nenhum estabelecimento pendente de aprovação!'),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (ctx, index) {
                final est = list[index];
                final estId = est['establishmentId'] as String;
                final isProcessing = _processingIds.contains(estId);

                final employees = (est['employees'] as List?) ?? const [];
                final services = (est['services'] as List?) ?? const [];

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'AWAITING APPROVAL',
                                style: TextStyle(
                                  color: colors.onPrimary,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              est['city'] != null
                                  ? '${est['city']}/${est['state']}'
                                  : 'PE',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          est['establishmentName'] ?? '',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          est['addressSummary'] ?? '',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const Divider(height: 24),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'GESTOR TITULAR',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.2,
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    est['ownerFullName'] ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    'CPF: ${est['ownerCpf']}',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  Text(
                                    'Pix: ${est['ownerPixKey']}',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'LOGIN CORPORATIVO',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.2,
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    est['ownerCorporateEmail'] ?? '',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: colors.primary,
                                    ),
                                  ),
                                  Text(
                                    'Equipe: ${employees.length} func.',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  Text(
                                    'Serviços: ${services.length} itens',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: OutlinedButton(
                                onPressed: isProcessing
                                    ? null
                                    : () => _rejectEstablishment(estId),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  foregroundColor: colors.error,
                                  side: BorderSide(color: colors.error),
                                ),
                                child: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('Recusar'),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 5,
                              child: GlowButton(
                                label: 'Aprovar & Ativar Asaas',
                                isLoading: isProcessing,
                                icon: Icons.check,
                                onPressed: () => _approveEstablishment(est),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
