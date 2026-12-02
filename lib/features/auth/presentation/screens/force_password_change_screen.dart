import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/config/env.dart';
import '../../../../core/widgets/glow_toast.dart';
import '../../../../shared/widgets/glow_button.dart';
import '../../../../shared/widgets/glow_text_field.dart';
import '../providers/auth_providers.dart';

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

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);

    final email = ref.read(authActiveUserProfileProvider)?.email ??
        ref.read(authActiveUserEmailProvider) ??
        '';
    final role =
        ref.read(authActiveUserProfileProvider)?.role.toUpperCase() ?? '';

    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 6);
      final req = await client.postUrl(
        Uri.parse('${Env.apiBaseUrl}/api/v1/auth/change-password'),
      );
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({
        'email': email.trim().toLowerCase(),
        'oldPassword': _currentPasswordController.text,
        'newPassword': _newPasswordController.text,
      }));
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      client.close();

      if (!mounted) return;
      if (res.statusCode == 200) {
        ref.read(authMustChangePasswordProvider.notifier).state = false;
        setState(() => _isLoading = false);
        GlowToast.success(
          context,
          'Senha redefinida com sucesso! Acesso liberado.',
          title: 'Senha Atualizada',
        );
        if (role == 'ESTABLISHMENT_OWNER') {
          context.go(AppRoutes.ownerDashboard);
        } else if (role == 'EMPLOYEE') {
          context.go(AppRoutes.employeeDashboard);
        } else if (role == 'SUPER_ADMIN') {
          context.go(AppRoutes.adminApprovals);
        } else {
          context.go(AppRoutes.discover);
        }
        return;
      }

      String msg = 'Não foi possível atualizar a senha.';
      try {
        final decoded = jsonDecode(body) as Map<String, dynamic>;
        msg = decoded['message']?.toString() ?? msg;
      } catch (_) {}
      setState(() => _isLoading = false);
      GlowToast.error(context, msg, title: 'Erro ao redefinir senha');
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      GlowToast.error(
        context,
        'Falha de conexão com o servidor. Tente novamente.',
        title: 'Erro de Rede',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final corporateEmail = ref.watch(authActiveUserEmailProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'PRIMEIRO ACESSO',
          style: theme.textTheme.labelMedium?.copyWith(
            letterSpacing: 2.0,
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF18181B)
                            : const Color(0xFFFAFAFA),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF27272A)
                              : const Color(0xFFE4E4E7),
                          width: 1.0,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: colors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.shield_outlined,
                                  color: colors.onPrimary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'CONTA CORPORATIVA GLOW',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        fontSize: 9.5,
                                        letterSpacing: 1.6,
                                        fontWeight: FontWeight.w700,
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      corporateEmail,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: colors.onSurface,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Divider(
                            color: isDark
                                ? const Color(0xFF27272A)
                                : const Color(0xFFE4E4E7),
                            thickness: 1.0,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Por políticas de segurança da plataforma, você deve substituir a senha provisória por uma senha pessoal para liberar seu acesso definitivo.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.4,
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
                      label: 'Nova Senha Pessoal',
                      hintText: '••••••••',
                      controller: _newPasswordController,
                      isPassword: true,
                      prefixIcon: Icons.lock_outline,
                      validator: (v) {
                        if (v == null || v.length < 6) {
                          return 'A nova senha deve ter no mínimo 6 caracteres';
                        }
                        if (v == _currentPasswordController.text) {
                          return 'A nova senha não pode ser igual à provisória';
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
                      icon: Icons.arrow_forward,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
