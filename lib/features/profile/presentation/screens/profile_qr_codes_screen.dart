import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/theme_provider.dart';
import '../../../../core/database/database_providers.dart';
import '../../../../core/services/glow_pdf_service.dart';
import '../../../../core/widgets/glow_toast.dart';
import '../../../../shared/widgets/glow_bottom_nav.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class ProfileQrCodesScreen extends ConsumerStatefulWidget {
  const ProfileQrCodesScreen({super.key});

  @override
  ConsumerState<ProfileQrCodesScreen> createState() =>
      _ProfileQrCodesScreenState();
}

class _ProfileQrCodesScreenState extends ConsumerState<ProfileQrCodesScreen> {
  final _pixKeyController = TextEditingController(
    text: 'douglas.tranquilino@pix.ifpe.edu.br',
  );
  bool _notificationsEnabled = true;
  Timer? _dockDebounceTimer;

  @override
  void dispose() {
    _dockDebounceTimer?.cancel();
    _pixKeyController.dispose();
    super.dispose();
  }

  Future<void> _printQrCode() async {
    try {
      await GlowPdfService.showBalcaoQrViewer(
        context,
        salonName: 'Studio Noir Beleza & Estética',
        qrData: 'GLOW-CHECKIN-EST-001',
        address: 'Rua da Aurora · Centro, Palmares, PE',
      );
    } catch (e) {
      if (mounted) {
        GlowToast.error(
          context,
          'Erro ao emitir documento para impressão: $e',
          title: 'Falha na Impressão',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final user = ref.watch(authActiveUserProfileProvider);
    final email = user?.email.isNotEmpty == true
        ? user!.email
        : ref.watch(authActiveUserEmailProvider);
    final name = user?.fullName.isNotEmpty == true
        ? user!.fullName
        : 'Douglas Tranquilino';
    final role = user?.roleDisplay ?? 'Cliente GLOW';
    final cpf = user?.cpfCnpj.isNotEmpty == true ? user!.cpfCnpj : '000.000.000-00';

    return SafeArea(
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
                _dockDebounceTimer = Timer(const Duration(milliseconds: 180), () {
                  if (mounted && !ref.read(dockVisibilityProvider)) {
                    ref.read(dockVisibilityProvider.notifier).state = true;
                  }
                });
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Meu Perfil',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: const Color(0xFF242424),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'CONTA & SEGURANÇA',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Membro Verified',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.outline.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: colors.surfaceContainerHighest,
                        child: Icon(
                          Icons.person,
                          size: 36,
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              email,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'CPF: $cpf',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colors.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                role,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: colors.onPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'ATALHOS & GESTÃO DO ECOSSISTEMA',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Material(
                  color: colors.surface,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: colors.outline.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.storefront_outlined),
                        title: const Text('Cadastrar Meu Estabelecimento'),
                        subtitle: const Text('Assistente de 4 passos para novo salão'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(AppRoutes.onboarding),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.dashboard_outlined),
                        title: const Text('Painel do Proprietário'),
                        subtitle: const Text('Métricas, equipe e vales de adiantamento'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(AppRoutes.ownerDashboard),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.badge_outlined),
                        title: const Text('Portal do Profissional'),
                        subtitle: const Text('Saldos, pedidos de vale e bloqueios de agenda'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(AppRoutes.employeeDashboard),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.verified_user_outlined),
                        title: const Text('Curadoria SuperAdmin (Aprovar Salões)'),
                        subtitle: const Text('Aprovação de novos estabelecimentos e Asaas'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(AppRoutes.adminApprovals),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'CHAVE PIX PARA REPASSES',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _pixKeyController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.pix_outlined),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.check),
                      tooltip: 'Salvar Chave Pix',
                      onPressed: () {
                        GlowToast.success(
                          context,
                          'Chave Pix atualizada com sucesso!',
                          title: 'Chave Pix Salva',
                        );
                      },
                    ),
                    filled: true,
                    fillColor: colors.surfaceContainerHighest.withValues(
                      alpha: 0.35,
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
                const SizedBox(height: 24),
                Text(
                  'QR CODE DO BALCÃO (CHECK-IN PRESENCIAL)',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.outline.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: QrImageView(
                          data: 'GLOW_CHECKIN_USER_${user?.userId ?? "42"}_PALMARES',
                          version: QrVersions.auto,
                          size: 180,
                          backgroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Apresente este código na recepção do salão para confirmação de presença e liquidação instantânea.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.print_outlined, size: 16),
                        label: const Text('Exportar QR para Impressão'),
                        onPressed: _printQrCode,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'CONFIGURAÇÕES & ACESSIBILIDADE',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Material(
                  color: colors.surface,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: colors.outline.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Lembretes e Notificações'),
                        subtitle: const Text(
                          'Avisos de slots e prazo de cancelamento',
                        ),
                        value: _notificationsEnabled,
                        onChanged: (val) =>
                            setState(() => _notificationsEnabled = val),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Tema Escuro'),
                        subtitle: const Text(
                          'Estética Monochrome Luxury dark mode',
                        ),
                        value: ref.watch(themeModeProvider) == ThemeMode.dark,
                        onChanged: (val) {
                          ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(val ? ThemeMode.dark : ThemeMode.light);
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Modo Avião (Simulador Offline)'),
                        subtitle: Text(
                          ref.watch(isOfflineProvider)
                              ? 'Lendo cache local Drift SQLite · ${ref.watch(offlineSyncControllerProvider).pendingItems.length} na fila'
                              : 'Conectado · Sincronização automática ativa',
                        ),
                        value: ref.watch(airplaneModeProvider),
                        onChanged: (val) async {
                          ref
                              .read(airplaneModeProvider.notifier)
                              .setAirplaneMode(val);
                          if (!val) {
                            final synced = await ref
                                .read(offlineSyncControllerProvider.notifier)
                                .syncPendingOperations();
                            if (context.mounted && synced > 0) {
                              GlowToast.success(
                                context,
                                '$synced operação(ões) da fila offline sincronizada(s) com sucesso!',
                                title: 'Sincronização Drift',
                              );
                            }
                          }
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        title: const Text('Painel Gerencial'),
                        subtitle: const Text(
                          'Mudar para visão de gestor / salão',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.go(AppRoutes.dashboard),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GlowButton(
                  label: 'Sair da Conta (Logout)',
                  variant: GlowButtonVariant.secondary,
                  icon: Icons.logout,
                  onPressed: () {
                    ref.read(authActiveUserProfileProvider.notifier).state = null;
                    ref.read(authMustChangePasswordProvider.notifier).state = false;
                    context.go(AppRoutes.login);
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      );
  }
}
