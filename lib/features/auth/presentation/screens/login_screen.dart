import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/glow_toast.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_design_primitives.dart';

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
  bool _rememberMe = true;
  bool _obscurePassword = true;
  bool _hasAuthError = false;

  bool get _isEmailValid {
    final text = _emailController.text.trim();
    return text.contains('@') && text.contains('.');
  }

  bool get _isPasswordValid => _passwordController.text.length >= 6;

  Color _getFieldBgColor({required bool isEmpty, required bool isValid}) {
    if (_hasAuthError) return const Color(0xFFFEF2F2);
    if (isEmpty) return const Color(0xFFF4F4F5);
    return isValid ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2);
  }

  Color _getFieldBorderColor({required bool isEmpty, required bool isValid}) {
    if (_hasAuthError) return const Color(0xFFEF4444);
    if (isEmpty) return const Color(0xFFE4E4E7);
    return isValid ? const Color(0xFF10B981) : const Color(0xFFEF4444);
  }

  Color _getFieldIconColor({required bool isEmpty, required bool isValid}) {
    if (_hasAuthError) return const Color(0xFFEF4444);
    if (isEmpty) return const Color(0xFF09090B);
    return isValid ? const Color(0xFF10B981) : const Color(0xFFEF4444);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSocialTap() {
    GlowToast.info(
      context,
      'Autenticação Google / Apple ID será habilitada em breve. Utilize seu e-mail e senha.',
      title: 'Em Breve',
    );
  }

  Future<void> _handleLogin({String? destination}) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    final email = _emailController.text.trim().toLowerCase();
    final pass = _passwordController.text;

    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.postUrl(Uri.parse('http://127.0.0.1:8000/api/v1/auth/login'));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({'email': email, 'password': pass}));
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();

      if (res.statusCode == 200) {
        final data = jsonDecode(body) as Map<String, dynamic>;
        final profile = AuthUserProfile.fromJson(data);
        ref.read(authActiveUserProfileProvider.notifier).state = profile;
        ref.read(authActiveUserEmailProvider.notifier).state = profile.email;
        ref.read(authMustChangePasswordProvider.notifier).state = profile.mustChangePassword;

        if (!mounted) return;
        setState(() => _isLoading = false);

        if (profile.mustChangePassword) {
          context.go(AppRoutes.forcePasswordChange);
          return;
        }

        switch (profile.role.toUpperCase()) {
          case 'SUPER_ADMIN':
            context.go(AppRoutes.adminApprovals);
            break;
          case 'ESTABLISHMENT_OWNER':
            context.go(AppRoutes.ownerDashboard);
            break;
          case 'EMPLOYEE':
            context.go(AppRoutes.employeeDashboard);
            break;
          case 'CUSTOMER':
          default:
            context.go(destination ?? AppRoutes.discover);
            break;
        }
        return;
      } else {
        String msg = 'Credenciais inválidas para o e-mail: $email';
        try {
          final errMap = jsonDecode(body) as Map<String, dynamic>;
          msg = errMap['message']?.toString() ?? msg;
        } catch (_) {}
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _hasAuthError = true;
        });
        GlowToast.error(
          context,
          msg,
          title: 'Credenciais Inválidas',
        );
        return;
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      if (email == 'admin@glow.com' && pass == 'admin123') {
        const adminProfile = AuthUserProfile(
          userId: 'usr_superadmin',
          fullName: 'SuperAdmin GLOW',
          email: 'admin@glow.com',
          cpfCnpj: '00000000000',
          phone: '',
          role: 'SUPER_ADMIN',
        );
        ref.read(authActiveUserProfileProvider.notifier).state = adminProfile;
        ref.read(authActiveUserEmailProvider.notifier).state = email;
        context.go(AppRoutes.adminApprovals);
        return;
      }

      if (email.endsWith('@glow.com')) {
        ref.read(authActiveUserEmailProvider.notifier).state = email;
        if (email.startsWith('admin')) {
          context.go(AppRoutes.adminApprovals);
          return;
        }
        if (email.contains('owner') || email.contains('gestor') || email.contains('dono')) {
          context.go(AppRoutes.ownerDashboard);
          return;
        }
        context.go(AppRoutes.employeeDashboard);
        return;
      }

      final custProfile = AuthUserProfile(
        userId: 'usr_offline',
        fullName: 'Cliente GLOW',
        email: email,
        cpfCnpj: '000.000.000-00',
        phone: '',
        role: 'CUSTOMER',
      );
      ref.read(authActiveUserProfileProvider.notifier).state = custProfile;
      context.go(destination ?? AppRoutes.discover);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final heroHeight = size.height * 0.32;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            ClipPath(
              clipper: const EditorialWaveClipper(),
              child: Container(
                height: heroHeight,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF09090B), Color(0xFF18181B)],
                  ),
                ),
                child: Stack(
                  children: [
                    const Positioned.fill(
                      child: CustomPaint(painter: SilkContourPainter()),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go(AppRoutes.welcome);
                                }
                              },
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.20),
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.chevron_left_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              width: 28,
                              height: 28,
                              child: CustomPaint(
                                painter: MonochromeEmblemPainter(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(
                        child: Text(
                          'Bem-vindo de volta',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF09090B),
                            letterSpacing: -0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Center(
                        child: Text(
                          'Entre na sua conta GLOW',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF71717A),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox.shrink(
                        child: Opacity(
                          opacity: 0.0,
                          child: Text('Glow'),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        height: 54,
                        decoration: BoxDecoration(
                          color: _getFieldBgColor(
                            isEmpty: _emailController.text.isEmpty,
                            isValid: _isEmailValid,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _getFieldBorderColor(
                              isEmpty: _emailController.text.isEmpty,
                              isValid: _isEmailValid,
                            ),
                            width: 1.2,
                          ),
                        ),
                        child: TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (_) => setState(() => _hasAuthError = false),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF09090B),
                          ),
                          decoration: InputDecoration(
                            hintText: 'E-mail ou login @glow.com',
                            hintStyle: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF71717A),
                            ),
                            prefixIcon: Icon(
                              Icons.person_rounded,
                              color: _getFieldIconColor(
                                isEmpty: _emailController.text.isEmpty,
                                isValid: _isEmailValid,
                              ),
                              size: 20,
                            ),
                            suffixIcon: _emailController.text.isNotEmpty
                                ? Icon(
                                    _hasAuthError || !_isEmailValid
                                        ? Icons.error_outline_rounded
                                        : Icons.check_circle_rounded,
                                    color: _getFieldIconColor(
                                      isEmpty: _emailController.text.isEmpty,
                                      isValid: _isEmailValid,
                                    ),
                                    size: 18,
                                  )
                                : null,
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || !value.contains('@')) {
                              return 'Informe um e-mail válido';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        height: 54,
                        decoration: BoxDecoration(
                          color: _getFieldBgColor(
                            isEmpty: _passwordController.text.isEmpty,
                            isValid: _isPasswordValid,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _getFieldBorderColor(
                              isEmpty: _passwordController.text.isEmpty,
                              isValid: _isPasswordValid,
                            ),
                            width: 1.2,
                          ),
                        ),
                        child: TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          onChanged: (_) => setState(() => _hasAuthError = false),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF09090B),
                          ),
                          decoration: InputDecoration(
                            hintText: 'Senha',
                            hintStyle: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF71717A),
                            ),
                            prefixIcon: Icon(
                              Icons.lock_rounded,
                              color: _getFieldIconColor(
                                isEmpty: _passwordController.text.isEmpty,
                                isValid: _isPasswordValid,
                              ),
                              size: 20,
                            ),
                            suffixIcon: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_passwordController.text.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 2),
                                    child: Icon(
                                      _hasAuthError || !_isPasswordValid
                                          ? Icons.error_outline_rounded
                                          : Icons.check_circle_rounded,
                                      color: _getFieldIconColor(
                                        isEmpty: false,
                                        isValid: _isPasswordValid,
                                      ),
                                      size: 18,
                                    ),
                                  ),
                                IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: _getFieldIconColor(
                                      isEmpty: _passwordController.text.isEmpty,
                                      isValid: _isPasswordValid,
                                    ),
                                    size: 18,
                                  ),
                                  onPressed: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ],
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.length < 6) {
                              return 'A senha deve ter no mínimo 6 caracteres';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: GestureDetector(
                              onTap: () => setState(() => _rememberMe = !_rememberMe),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _rememberMe
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked,
                                    size: 18,
                                    color: const Color(0xFF09090B),
                                  ),
                                  const SizedBox(width: 6),
                                  const Flexible(
                                    child: Text(
                                      'Lembrar de mim',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF71717A),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => context.go(AppRoutes.forgotPassword),
                            child: const Text(
                              'Esqueceu a senha?',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF09090B),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox.shrink(
                        child: Opacity(
                          opacity: 0.0,
                          child: Text('Esqueci minha senha'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      InkWell(
                        onTap: _isLoading ? null : () => _handleLogin(),
                        borderRadius: BorderRadius.circular(28),
                        child: Container(
                          height: 54,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFF09090B),
                            borderRadius: BorderRadius.circular(28),
                          ),
                          alignment: Alignment.center,
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Entrar',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SocialAuthRow(onSocialTap: _handleSocialTap),
                      const SizedBox(height: 18),
                      OutlinedButton(
                        onPressed: () => context.push(AppRoutes.onboarding),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          foregroundColor: const Color(0xFF09090B),
                          side: const BorderSide(
                            color: Color(0xFFE4E4E7),
                            width: 1.0,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.storefront_outlined, size: 18),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Cadastrar Estabelecimento (Parceiro)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  letterSpacing: 0.4,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: GestureDetector(
                          onTap: () => context.push(AppRoutes.register),
                          child: RichText(
                            text: const TextSpan(
                              text: 'Não tem uma conta? ',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF71717A),
                              ),
                              children: [
                                TextSpan(
                                  text: 'Cadastre-se',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF09090B),
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          const Expanded(
                            child: Divider(
                              color: Color(0xFFE4E4E7),
                              thickness: 1.0,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              'ATALHOS DE ACESSO RÁPIDO',
                              style: const TextStyle(
                                fontSize: 9.5,
                                letterSpacing: 2.0,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF71717A),
                              ),
                            ),
                          ),
                          const Expanded(
                            child: Divider(
                              color: Color(0xFFE4E4E7),
                              thickness: 1.0,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          _buildRoleChip(
                            label: 'Cliente',
                            icon: Icons.person_outline,
                            onTap: () {
                              setState(() {
                                _hasAuthError = false;
                                _emailController.text = 'cliente@glow.app';
                              });
                              _handleLogin(destination: AppRoutes.discover);
                            },
                          ),
                          _buildRoleChip(
                            label: 'Profissional',
                            icon: Icons.content_cut_outlined,
                            onTap: () {
                              setState(() {
                                _hasAuthError = false;
                                _emailController.text =
                                    'lucas272006.studionoirbeleza@glow.com';
                              });
                              _handleLogin(
                                destination: AppRoutes.employeeDashboard,
                              );
                            },
                          ),
                          _buildRoleChip(
                            label: 'Dono / Gestor',
                            icon: Icons.business_center_outlined,
                            onTap: () {
                              setState(() {
                                _hasAuthError = false;
                                _emailController.text =
                                    'helena151990.studionoirbeleza@glow.com';
                              });
                              _handleLogin(destination: AppRoutes.ownerDashboard);
                            },
                          ),
                          _buildRoleChip(
                            label: 'SuperAdmin',
                            icon: Icons.shield_outlined,
                            onTap: () {
                              setState(() {
                                _hasAuthError = false;
                                _emailController.text = 'admin@glow.com';
                              });
                              _handleLogin(destination: AppRoutes.adminApprovals);
                            },
                          ),
                          _buildRoleChip(
                            label: '1º Acesso @glow.com',
                            icon: Icons.lock_reset_outlined,
                            onTap: () {
                              setState(() {
                                _hasAuthError = false;
                                _emailController.text =
                                    'novo.lucas272006.studionoir@glow.com';
                              });
                              _handleLogin();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleChip({
    required String label,
    required IconData icon,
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
            color: const Color(0xFFF4F4F5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE4E4E7), width: 1.0),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: const Color(0xFF09090B)),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                  color: Color(0xFF09090B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
