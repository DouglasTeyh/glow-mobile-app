import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../../shared/widgets/glow_text_field.dart';
import 'force_password_change_screen.dart';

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
          if (email.contains('helena') || email.contains('gestor') || email.contains('dono') || email.contains('owner')) {
            context.go(AppRoutes.ownerDashboard);
            return;
          }
          if (email.contains('first') || email.contains('trocar') || email.contains('novo')) {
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

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                Text(
                  'Glow',
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Marketplace de estética com reserva garantida via Pix.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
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
                    child: const Text('Esqueci minha senha'),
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
                  icon: const Icon(Icons.app_registration_rounded),
                  label: const Text('Cadastrar Estabelecimento (Parceiro)'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: colors.outline.withValues(alpha: 0.4),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'ATALHOS DE AVALIAÇÃO',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          letterSpacing: 1.0,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: colors.outline.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.person, size: 16),
                      label: const Text('Cliente'),
                      onPressed: () {
                        _emailController.text = 'cliente@glow.app';
                        _handleLogin(destination: AppRoutes.discover);
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.content_cut, size: 16),
                      label: const Text('Profissional'),
                      onPressed: () {
                        _emailController.text = 'lucas272006.studionoirbeleza@glow.com';
                        _handleLogin(destination: AppRoutes.employeeDashboard);
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.admin_panel_settings, size: 16),
                      label: const Text('Gestor / Dono'),
                      onPressed: () {
                        _emailController.text = 'helena151990.studionoirbeleza@glow.com';
                        _handleLogin(destination: AppRoutes.ownerDashboard);
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.shield_outlined, size: 16),
                      label: const Text('SuperAdmin'),
                      onPressed: () {
                        _emailController.text = 'admin@glow.com';
                        _handleLogin(destination: AppRoutes.adminApprovals);
                      },
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.lock_reset, size: 16),
                      label: const Text('1º Acesso @glow.com'),
                      onPressed: () {
                        _emailController.text = 'novo.lucas272006.studionoir@glow.com';
                        _handleLogin();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
