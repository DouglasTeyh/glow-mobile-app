import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../../shared/widgets/glow_text_field.dart';
import '../providers/auth_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'cliente@glow.app');
  final _passwordController = TextEditingController(text: '123456');
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin({String? destination}) {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      final email = _emailController.text.trim().toLowerCase();
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!mounted) return;
        setState(() => _isLoading = false);

        if (email.endsWith('@glow.com')) {
          ref.read(authActiveUserEmailProvider.notifier).state = email;
          if (email.startsWith('admin')) {
            context.go(AppRoutes.adminApprovals);
            return;
          }
          if (email.contains('helena') ||
              email.contains('gestor') ||
              email.contains('dono') ||
              email.contains('owner')) {
            context.go(AppRoutes.ownerDashboard);
            return;
          }
          if (email.contains('first') ||
              email.contains('trocar') ||
              email.contains('novo')) {
            ref.read(authMustChangePasswordProvider.notifier).state = true;
            context.go(AppRoutes.forcePasswordChange);
            return;
          }
          context.go(AppRoutes.employeeDashboard);
          return;
        }

        context.go(destination ?? AppRoutes.discover);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    Center(
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: colors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'G',
                          style: TextStyle(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.w900,
                            fontSize: 26,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: Text(
                        'Glow',
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 6.0,
                          fontSize: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text(
                        'HAUTE BEAUTÉ & SALON APPOINTMENTS',
                        style: theme.textTheme.labelSmall?.copyWith(
                          letterSpacing: 2.2,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),
                    GlowTextField(
                      label: 'E-mail',
                      hintText: 'seu@email.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.email_outlined,
                      validator: (value) {
                        if (value == null || !value.contains('@')) {
                          return 'Informe um e-mail válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    GlowTextField(
                      label: 'Senha',
                      hintText: '••••••••',
                      controller: _passwordController,
                      isPassword: true,
                      prefixIcon: Icons.lock_outline,
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return 'A senha deve ter no mínimo 6 caracteres';
                        }
                        return null;
                      },
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.go(AppRoutes.forgotPassword),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 0,
                            vertical: 8,
                          ),
                        ),
                        child: Text(
                          'Esqueci minha senha',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    GlowButton(
                      label: 'Entrar',
                      isLoading: _isLoading,
                      icon: Icons.arrow_forward,
                      onPressed: () => _handleLogin(),
                    ),
                    const SizedBox(height: 12),
                    GlowButton(
                      label: 'Continuar com Google',
                      variant: GlowButtonVariant.secondary,
                      icon: Icons.g_mobiledata_rounded,
                      onPressed: () => _handleLogin(),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () => context.push(AppRoutes.onboarding),
                      icon: const Icon(Icons.storefront_outlined, size: 18),
                      label: const Text(
                        'Cadastrar Estabelecimento (Parceiro)',
                        style: TextStyle(
                          fontSize: 12,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                        foregroundColor: colors.primary,
                        side: BorderSide(color: colors.outline, width: 1.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: colors.outline,
                            thickness: 1.0,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            'ATALHOS DE ACESSO RÁPIDO',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: 9.5,
                              letterSpacing: 2.0,
                              fontWeight: FontWeight.w800,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: colors.outline,
                            thickness: 1.0,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        _buildRoleChip(
                          label: 'Cliente',
                          icon: Icons.person_outline,
                          isDark: isDark,
                          colors: colors,
                          onTap: () {
                            _emailController.text = 'cliente@glow.app';
                            _handleLogin(destination: AppRoutes.discover);
                          },
                        ),
                        _buildRoleChip(
                          label: 'Profissional',
                          icon: Icons.content_cut_outlined,
                          isDark: isDark,
                          colors: colors,
                          onTap: () {
                            _emailController.text =
                                'lucas272006.studionoirbeleza@glow.com';
                            _handleLogin(
                              destination: AppRoutes.employeeDashboard,
                            );
                          },
                        ),
                        _buildRoleChip(
                          label: 'Dono / Gestor',
                          icon: Icons.business_center_outlined,
                          isDark: isDark,
                          colors: colors,
                          onTap: () {
                            _emailController.text =
                                'helena151990.studionoirbeleza@glow.com';
                            _handleLogin(destination: AppRoutes.ownerDashboard);
                          },
                        ),
                        _buildRoleChip(
                          label: 'SuperAdmin',
                          icon: Icons.shield_outlined,
                          isDark: isDark,
                          colors: colors,
                          onTap: () {
                            _emailController.text = 'admin@glow.com';
                            _handleLogin(destination: AppRoutes.adminApprovals);
                          },
                        ),
                        _buildRoleChip(
                          label: '1º Acesso @glow.com',
                          icon: Icons.lock_reset_outlined,
                          isDark: isDark,
                          colors: colors,
                          onTap: () {
                            _emailController.text =
                                'novo.lucas272006.studionoir@glow.com';
                            _handleLogin();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoleChip({
    required String label,
    required IconData icon,
    required bool isDark,
    required ColorScheme colors,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF18181B) : const Color(0xFFF4F4F5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
              width: 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: colors.primary),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                  color: colors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
