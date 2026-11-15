import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_design_primitives.dart';

class AuthWelcomeScreen extends ConsumerWidget {
  const AuthWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF09090B),
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: SilkContourPainter()),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.15),
                          ),
                        ),
                        child: const Text(
                          'G L O W',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 4.0,
                          ),
                        ),
                      ),
                      const SizedBox(
                        width: 28,
                        height: 28,
                        child: CustomPaint(
                          painter: MonochromeEmblemPainter(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Text(
                    'O melhor app\npara a sua\nbeleza & estilo',
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.12,
                      letterSpacing: -1.0,
                    ),
                  ),
                  const SizedBox(height: 36),
                  InkWell(
                    onTap: () => context.go(AppRoutes.login),
                    borderRadius: BorderRadius.circular(28),
                    child: Container(
                      height: 54,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Entrar',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: TextButton(
                      onPressed: () => context.push(AppRoutes.register),
                      child: const Text(
                        'Criar uma conta',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildRolePill(
                        context: context,
                        ref: ref,
                        label: 'Cliente',
                        email: 'cliente@glow.app',
                        route: AppRoutes.discover,
                      ),
                      _buildRolePill(
                        context: context,
                        ref: ref,
                        label: 'Dono',
                        email: 'helena151990.studionoirbeleza@glow.com',
                        route: AppRoutes.ownerDashboard,
                      ),
                      _buildRolePill(
                        context: context,
                        ref: ref,
                        label: 'Funcionário @glow.com',
                        email: 'lucas272006.studionoirbeleza@glow.com',
                        route: AppRoutes.employeeDashboard,
                      ),
                      _buildRolePill(
                        context: context,
                        ref: ref,
                        label: 'SuperAdmin',
                        email: 'admin@glow.com',
                        route: AppRoutes.adminApprovals,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRolePill({
    required BuildContext context,
    required WidgetRef ref,
    required String label,
    required String email,
    required String route,
  }) {
    return InkWell(
      onTap: () {
        ref.read(authActiveUserEmailProvider.notifier).state = email;
        context.go(route);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

