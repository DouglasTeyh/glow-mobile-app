import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../../shared/widgets/glow_text_field.dart';

class AuthMustChangePasswordNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  @override
  set state(bool value) => super.state = value;
}

final authMustChangePasswordProvider =
    NotifierProvider<AuthMustChangePasswordNotifier, bool>(
  AuthMustChangePasswordNotifier.new,
);

class AuthActiveUserEmailNotifier extends Notifier<String> {
  @override
  String build() => 'usuario@glow.com';

  @override
  set state(String value) => super.state = value;
}

final authActiveUserEmailProvider =
    NotifierProvider<AuthActiveUserEmailNotifier, String>(
  AuthActiveUserEmailNotifier.new,
);

class ForcePasswordChangeScreen extends ConsumerStatefulWidget {
  const ForcePasswordChangeScreen({super.key});

  @override
  ConsumerState<ForcePasswordChangeScreen> createState() =>
      _ForcePasswordChangeScreenState();
}

class _ForcePasswordChangeScreenState
    extends ConsumerState<ForcePasswordChangeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      Future.delayed(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        ref.read(authMustChangePasswordProvider.notifier).state = false;
        setState(() => _isLoading = false);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Senha redefinida com sucesso! Acesso liberado.'),
            backgroundColor: Colors.black,
          ),
        );

        context.go(AppRoutes.dashboard);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final corporateEmail = ref.watch(authActiveUserEmailProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.lock_reset,
                        color: colors.onPrimary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PRIMEIRO ACESSO',
                            style: theme.textTheme.labelSmall?.copyWith(
                              letterSpacing: 2.0,
                              fontWeight: FontWeight.w700,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            'Redefinição Obrigatória',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colors.outline.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Conta Corporativa GLOW',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        corporateEmail,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontFamily: 'monospace',
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Por motivos de segurança, você deve cadastrar uma nova senha pessoal antes de acessar o painel.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GlowTextField(
                  label: 'Senha Inicial (Recebida)',
                  hintText: '••••••••',
                  controller: _currentPasswordController,
                  isPassword: true,
                  prefixIcon: Icons.key_outlined,
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Informe a senha inicial provisória';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                GlowTextField(
                  label: 'Nova Senha',
                  hintText: '••••••••',
                  controller: _newPasswordController,
                  isPassword: true,
                  prefixIcon: Icons.lock_outline,
                  validator: (v) {
                    if (v == null || v.length < 6) {
                      return 'A nova senha deve ter no mínimo 6 caracteres';
                    }
                    if (v == _currentPasswordController.text) {
                      return 'A nova senha não pode ser igual à senha provisória';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                GlowTextField(
                  label: 'Confirmar Nova Senha',
                  hintText: '••••••••',
                  controller: _confirmPasswordController,
                  isPassword: true,
                  prefixIcon: Icons.check_circle_outline,
                  validator: (v) {
                    if (v != _newPasswordController.text) {
                      return 'As senhas não coincidem';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                GlowButton(
                  label: 'Salvar Senha & Acessar',
                  isLoading: _isLoading,
                  icon: Icons.shield_outlined,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
