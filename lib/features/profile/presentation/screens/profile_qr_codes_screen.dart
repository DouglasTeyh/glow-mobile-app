import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_bottom_nav.dart';
import '../../../../shared/widgets/glow_button.dart';

class ProfileQrCodesScreen extends StatefulWidget {
  const ProfileQrCodesScreen({super.key, this.showStandaloneNav = true});

  final bool showStandaloneNav;

  @override
  State<ProfileQrCodesScreen> createState() => _ProfileQrCodesScreenState();
}

class _ProfileQrCodesScreenState extends State<ProfileQrCodesScreen> {
  final _pixKeyController = TextEditingController(
    text: 'douglas.tranquilino@pix.ifpe.edu.br',
  );
  bool _notificationsEnabled = true;
  bool _darkMode = false;

  @override
  void dispose() {
    _pixKeyController.dispose();
    super.dispose();
  }

  void _printQrCode() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Comprovante vetorial do QR Code de balcão pronto para impressão!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                clipBehavior: Clip.none,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'MEU PERFIL',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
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
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        Text(
                          'Membro Verified',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // User Card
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
                                  'Douglas Tranquilino',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'douglas@glow.app',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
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
                                    'Gestor & Desenvolvedor',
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
                    // Pix Key Section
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
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Chave Pix atualizada com sucesso!',
                                ),
                              ),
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
                    // QR Code Balcão Section
                    Text(
                      'QR CODE DO BALCÃO (CHECK-IN PRESENCIAL)',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: colors.outline.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: QrImageView(
                                data: 'GLOW-BALCAO-STUDIO-NOIR-140',
                                version: QrVersions.auto,
                                size: 140,
                                backgroundColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Código: GLOW-BALCAO-STUDIO-NOIR-140',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Fixe este QR Code no balcão de entrada do salão para que os clientes efetuem check-in rápido pela câmera do app.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.print_outlined, size: 16),
                            label: const Text('Exportar QR para Impressão'),
                            onPressed: _printQrCode,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Preferences & Toggles
                    Text(
                      'CONFIGURAÇÕES & ACESSIBILIDADE',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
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
                            value: _darkMode,
                            onChanged: (val) => setState(() => _darkMode = val),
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
                      onPressed: () => context.go(AppRoutes.login),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
          if (widget.showStandaloneNav)
            const Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: GlowBottomNav(currentIndex: 2),
            ),
        ],
      ),
    );
  }
}
