import 'package:flutter/material.dart';

enum GlowToastType { success, error, info, warning }

abstract final class GlowToast {
  static void show(
    BuildContext context, {
    required String message,
    String? title,
    GlowToastType type = GlowToastType.info,
    Duration duration = const Duration(seconds: 4),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();

    final Color accentColor;
    final Color badgeBg;
    final IconData icon;
    final String defaultTitle;

    switch (type) {
      case GlowToastType.error:
        accentColor = const Color(0xFFEF4444);
        badgeBg = const Color(0x28EF4444);
        icon = Icons.error_outline_rounded;
        defaultTitle = 'Atenção';
        break;
      case GlowToastType.success:
        accentColor = const Color(0xFF10B981);
        badgeBg = const Color(0x2810B981);
        icon = Icons.check_circle_outline_rounded;
        defaultTitle = 'Sucesso';
        break;
      case GlowToastType.warning:
        accentColor = const Color(0xFFF59E0B);
        badgeBg = const Color(0x28F59E0B);
        icon = Icons.warning_amber_rounded;
        defaultTitle = 'Aviso';
        break;
      case GlowToastType.info:
        accentColor = const Color(0xFFFFFFFF);
        badgeBg = const Color(0x20FFFFFF);
        icon = Icons.info_outline_rounded;
        defaultTitle = 'Informação';
        break;
    }

    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        duration: duration,
        padding: EdgeInsets.zero,
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF09090B),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.65),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.40),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: accentColor.withValues(alpha: 0.15),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: badgeBg,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(icon, color: accentColor, size: 20),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title ?? defaultTitle,
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message,
                      style: const TextStyle(
                        color: Color(0xFFF4F4F5),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void error(BuildContext context, String message, {String? title}) =>
      show(context, message: message, title: title, type: GlowToastType.error);

  static void success(BuildContext context, String message, {String? title}) =>
      show(context, message: message, title: title, type: GlowToastType.success);

  static void info(BuildContext context, String message, {String? title}) =>
      show(context, message: message, title: title, type: GlowToastType.info);

  static void warning(BuildContext context, String message, {String? title}) =>
      show(context, message: message, title: title, type: GlowToastType.warning);
}
