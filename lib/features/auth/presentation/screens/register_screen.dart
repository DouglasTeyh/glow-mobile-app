import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/widgets/glow_toast.dart';
import '../../data/services/social_auth_service.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_design_primitives.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _cpfController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _agreeTerms = true;
  bool _obscurePassword = true;
  bool _hasRegisterError = false;

  Color get _fieldBgColor =>
      _hasRegisterError ? const Color(0xFFFEF2F2) : const Color(0xFFF4F4F5);
  Color get _fieldBorderColor =>
      _hasRegisterError ? const Color(0xFFEF4444) : const Color(0xFFE4E4E7);
  Color get _fieldIconColor =>
      _hasRegisterError ? const Color(0xFFEF4444) : const Color(0xFF09090B);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _cpfController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  final _socialAuthService = SocialAuthService();

  Future<void> _handleGoogleLogin() async {
    setState(() => _isLoading = true);
    final profile = await _socialAuthService.signInWithGoogle();
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (profile == null) {
      GlowToast.error(context, 'Não foi possível autenticar com o Google.', title: 'Google Sign In');
      return;
    }

    ref.read(authActiveUserProfileProvider.notifier).state = profile;
    ref.read(authActiveUserEmailProvider.notifier).state = profile.email;
    ref.read(authMustChangePasswordProvider.notifier).state = profile.mustChangePassword;
    context.go(AppRoutes.discover);
  }

  Future<void> _handleAppleLogin() async {
    setState(() => _isLoading = true);
    final profile = await _socialAuthService.signInWithApple();
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (profile == null) {
      GlowToast.error(context, 'Não foi possível autenticar com o Apple ID.', title: 'Apple Sign In');
      return;
    }

    ref.read(authActiveUserProfileProvider.notifier).state = profile;
    ref.read(authActiveUserEmailProvider.notifier).state = profile.email;
    ref.read(authMustChangePasswordProvider.notifier).state = profile.mustChangePassword;
    context.go(AppRoutes.discover);
  }

  Future<void> _handleRegister() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    final name = _nameController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    final cpf = _cpfController.text.trim();
    final phone = _phoneController.text.trim();
    final pass = _passwordController.text;

    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.postUrl(Uri.parse('http://127.0.0.1:8000/api/v1/auth/register'));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({
        'fullName': name,
        'email': email,
        'cpfCnpj': cpf.isNotEmpty ? cpf : '00000000000',
        'phone': phone.isNotEmpty ? phone : '81999999999',
        'password': pass,
        'role': 'CUSTOMER',
      }));
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();

      if (res.statusCode == 201 || res.statusCode == 200) {
        final data = jsonDecode(body) as Map<String, dynamic>;
        final profile = AuthUserProfile.fromJson(data);
        ref.read(authActiveUserProfileProvider.notifier).state = profile;
        ref.read(authActiveUserEmailProvider.notifier).state = profile.email;
        if (!mounted) return;
        setState(() => _isLoading = false);
        context.go(AppRoutes.discover);
        return;
      } else {
        String msg = 'Falha no cadastro';
        try {
          final errMap = jsonDecode(body) as Map<String, dynamic>;
          msg = errMap['message']?.toString() ?? msg;
        } catch (_) {}
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _hasRegisterError = true;
        });
        GlowToast.error(
          context,
          msg,
          title: 'Falha no Cadastro',
        );
        return;
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      final custProfile = AuthUserProfile(
        userId: 'usr_offline',
        fullName: name.isNotEmpty ? name : 'Cliente GLOW',
        email: email,
        cpfCnpj: cpf.isNotEmpty ? cpf : '000.000.000-00',
        phone: phone,
        role: 'CUSTOMER',
      );
      ref.read(authActiveUserProfileProvider.notifier).state = custProfile;
      ref.read(authActiveUserEmailProvider.notifier).state = email;
      context.go(AppRoutes.discover);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () => context.pop(),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F4F5),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE4E4E7)),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.chevron_left_rounded,
                              color: Color(0xFF09090B),
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 28,
                        height: 28,
                        child: CustomPaint(
                          painter: MonochromeEmblemPainter(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Center(
                    child: Text(
                      'Criar Conta',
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
                      'Crie sua nova conta GLOW',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF71717A),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _nameController,
                    onChanged: (_) => setState(() => _hasRegisterError = false),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF09090B),
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: _fieldBgColor,
                      hintText: 'Nome Completo',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF71717A),
                      ),
                      prefixIcon: Icon(
                        Icons.person_outline_rounded,
                        color: _fieldIconColor,
                        size: 20,
                      ),
                      suffixIcon: _hasRegisterError
                          ? const Icon(
                              Icons.error_outline_rounded,
                              color: Color(0xFFEF4444),
                              size: 18,
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _fieldBorderColor,
                          width: 1.0,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _fieldBorderColor,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _hasRegisterError
                              ? const Color(0xFFEF4444)
                              : const Color(0xFF09090B),
                              width: 1.5,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFEF4444),
                          width: 1.5,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFEF4444),
                          width: 1.5,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe seu nome completo';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (_) => setState(() => _hasRegisterError = false),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF09090B),
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: _fieldBgColor,
                      hintText: 'email@dominio.com',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF71717A),
                      ),
                      prefixIcon: Icon(
                        Icons.mail_outline_rounded,
                        color: _fieldIconColor,
                        size: 20,
                      ),
                      suffixIcon: _hasRegisterError
                          ? const Icon(
                              Icons.error_outline_rounded,
                              color: Color(0xFFEF4444),
                              size: 18,
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _fieldBorderColor,
                          width: 1.0,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _fieldBorderColor,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _hasRegisterError
                              ? const Color(0xFFEF4444)
                              : const Color(0xFF09090B),
                          width: 1.5,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFEF4444),
                          width: 1.5,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFEF4444),
                          width: 1.5,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || !value.contains('@')) {
                        return 'Informe um e-mail válido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _cpfController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() => _hasRegisterError = false),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF09090B),
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: _fieldBgColor,
                      hintText: 'CPF (opcional)',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF71717A),
                      ),
                      prefixIcon: Icon(
                        Icons.badge_outlined,
                        color: _fieldIconColor,
                        size: 20,
                      ),
                      suffixIcon: _hasRegisterError
                          ? const Icon(
                              Icons.error_outline_rounded,
                              color: Color(0xFFEF4444),
                              size: 18,
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _fieldBorderColor,
                          width: 1.0,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _fieldBorderColor,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _hasRegisterError
                              ? const Color(0xFFEF4444)
                              : const Color(0xFF09090B),
                          width: 1.5,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFEF4444),
                          width: 1.5,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFEF4444),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    onChanged: (_) => setState(() => _hasRegisterError = false),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF09090B),
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: _fieldBgColor,
                      hintText: 'Telefone / WhatsApp',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF71717A),
                      ),
                      prefixIcon: Icon(
                        Icons.phone_outlined,
                        color: _fieldIconColor,
                        size: 20,
                      ),
                      suffixIcon: _hasRegisterError
                          ? const Icon(
                              Icons.error_outline_rounded,
                              color: Color(0xFFEF4444),
                              size: 18,
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _fieldBorderColor,
                          width: 1.0,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _fieldBorderColor,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _hasRegisterError
                              ? const Color(0xFFEF4444)
                              : const Color(0xFF09090B),
                          width: 1.5,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFEF4444),
                          width: 1.5,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFEF4444),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    onChanged: (_) => setState(() => _hasRegisterError = false),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF09090B),
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: _fieldBgColor,
                      hintText: 'Senha',
                      hintStyle: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF71717A),
                      ),
                      prefixIcon: Icon(
                        Icons.lock_outline_rounded,
                        color: _fieldIconColor,
                        size: 20,
                      ),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_hasRegisterError)
                            const Padding(
                              padding: EdgeInsets.only(right: 2),
                              child: Icon(
                                Icons.error_outline_rounded,
                                color: Color(0xFFEF4444),
                                size: 18,
                              ),
                            ),
                          IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: _fieldIconColor,
                              size: 18,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ],
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _fieldBorderColor,
                          width: 1.0,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _fieldBorderColor,
                          width: 1.0,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: _hasRegisterError
                              ? const Color(0xFFEF4444)
                              : const Color(0xFF09090B),
                          width: 1.5,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFEF4444),
                          width: 1.5,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFEF4444),
                          width: 1.5,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.length < 6) {
                        return 'A senha deve ter no mínimo 6 caracteres';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: GestureDetector(
                          onTap: () => setState(() => _agreeTerms = !_agreeTerms),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _agreeTerms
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
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: _isLoading ? null : _handleRegister,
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
                              'Cadastrar',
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
                  SocialAuthRow(
                    onGoogleTap: _handleGoogleLogin,
                    onAppleTap: _handleAppleLogin,
                  ),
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
                            'Cadastrar meu Salão / Barbearia',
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
                      onTap: () => context.pop(),
                      child: RichText(
                        text: const TextSpan(
                          text: 'Já tem uma conta? ',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF71717A),
                          ),
                          children: [
                            TextSpan(
                              text: 'Entrar',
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
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
