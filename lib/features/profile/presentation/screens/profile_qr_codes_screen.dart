import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/theme_provider.dart';
import '../../../../core/services/glow_pdf_service.dart';
import '../../../../core/widgets/glow_toast.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

const _kProfilePhotoKey = 'glow_profile_photo_path';

class ProfileQrCodesScreen extends ConsumerStatefulWidget {
  const ProfileQrCodesScreen({super.key});

  @override
  ConsumerState<ProfileQrCodesScreen> createState() =>
      _ProfileQrCodesScreenState();
}

class _ProfileQrCodesScreenState extends ConsumerState<ProfileQrCodesScreen> {
  bool _notificationsEnabled = true;
  Timer? _dockDebounceTimer;
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    _loadPhoto();
  }

  Future<void> _loadPhoto() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString(_kProfilePhotoKey);
    if (path != null && File(path).existsSync() && mounted) {
      setState(() => _photoPath = path);
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        imageQuality: 85,
      );
      if (picked == null) return;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kProfilePhotoKey, picked.path);
      if (mounted) setState(() => _photoPath = picked.path);
    } catch (_) {}
  }

  @override
  void dispose() {
    _dockDebounceTimer?.cancel();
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
    final user = ref.watch(authActiveUserProfileProvider);
    final fullName = user?.fullName.isNotEmpty == true
        ? user!.fullName
        : 'Visitante GLOW';
    final email = user?.email.isNotEmpty == true
        ? user!.email
        : 'sem-email@glow.app';
    final cpf = user?.cpfCnpj.isNotEmpty == true
        ? user!.cpfCnpj
        : '000.000.000-00';
    final role = user?.role ?? 'CLIENT';
    final isStaffOrOwner =
        role == 'OWNER' ||
        role == 'EMPLOYEE' ||
        role == 'STAFF' ||
        role == 'ADMIN';
    final initials = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .take(2)
        .map((e) => e[0].toUpperCase())
        .join();

    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;

    final cardColor = isDarkMode ? const Color(0xFF2E2E2E) : Colors.white;
    final textPrimary = isDarkMode ? const Color(0xFFF7F7F7) : const Color(0xFF242424);
    final textMuted = isDarkMode ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
    final borderCol = textPrimary.withValues(alpha: 0.08);

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF242424) : const Color(0xFFF7F7F7),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Meu Perfil',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 20),

              // Social-style centered profile card
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: borderCol),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickPhoto,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFB8EB0E),
                                width: 3,
                              ),
                            ),
                            child: ClipOval(
                              child: _photoPath != null
                                  ? Image.file(
                                      File(_photoPath!),
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      color: const Color(0xFF242424),
                                      alignment: Alignment.center,
                                      child: Text(
                                        initials.isEmpty ? 'G' : initials,
                                        style: const TextStyle(
                                          color: Color(0xFFB8EB0E),
                                          fontSize: 30,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: const Color(0xFFB8EB0E),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: cardColor,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 15,
                                color: Color(0xFF242424),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      fullName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'CPF: $cpf',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: textMuted,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF242424),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isStaffOrOwner ? 'Parceiro GLOW' : 'Cliente GLOW',
                        style: const TextStyle(
                          color: Color(0xFFB8EB0E),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Counter QR Code: ONLY for staff or establishment owners
              if (isStaffOrOwner) ...[
                const SizedBox(height: 22),
                const Text(
                  'QR Code do Balcão',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF242424),
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFF242424).withValues(alpha: 0.08),
                    ),
                  ),
                  child: Column(
                    children: [
                      QrImageView(
                        data: 'GLOW-CHECKIN-EST-001',
                        version: QrVersions.auto,
                        size: 168,
                        backgroundColor: Colors.white,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Apresente na recepção para confirmação de presença.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF71717A),
                        ),
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        onTap: _printQrCode,
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFB8EB0E),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            'Exportar QR para Impressão',
                            style: TextStyle(
                              color: Color(0xFF242424),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 22),
              Text(
                'Configurações',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: borderCol),
                ),
                child: Column(
                  children: [
                    SwitchListTile.adaptive(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 6,
                      ),
                      title: Text(
                        'Lembretes e Notificações',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        'Avisos de agendamentos e horários',
                        style: TextStyle(
                          fontSize: 12,
                          color: textMuted,
                        ),
                      ),
                      value: _notificationsEnabled,
                      activeTrackColor: const Color(0xFFB8EB0E),
                      activeThumbColor: const Color(0xFF242424),
                      onChanged: (v) =>
                          setState(() => _notificationsEnabled = v),
                    ),
                    Divider(
                      height: 1,
                      indent: 18,
                      endIndent: 18,
                      color: borderCol,
                    ),
                    SwitchListTile.adaptive(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 6,
                      ),
                      title: Text(
                        'Tema Escuro',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        'Alternar entre modo claro e escuro',
                        style: TextStyle(
                          fontSize: 12,
                          color: textMuted,
                        ),
                      ),
                      value: isDarkMode,
                      activeTrackColor: const Color(0xFFB8EB0E),
                      activeThumbColor: const Color(0xFF242424),
                      onChanged: (v) {
                        ref.read(themeModeProvider.notifier).state = v
                            ? ThemeMode.dark
                            : ThemeMode.light;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),
              InkWell(
                onTap: () {
                  ref.read(authActiveUserProfileProvider.notifier).state = null;
                  ref.read(authActiveUserEmailProvider.notifier).state = '';
                  context.go(AppRoutes.welcome);
                },
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFF242424),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  alignment: Alignment.center,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.logout_rounded, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Sair da Conta',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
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
    );
  }
}
