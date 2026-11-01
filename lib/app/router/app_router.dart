import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/booking/presentation/screens/schedule_selection_screen.dart';
import '../../features/catalog/presentation/screens/discover_screen.dart';
import '../../features/catalog/presentation/screens/salon_profile_screen.dart';
import '../../features/catalog/presentation/screens/service_details_screen.dart';
import '../../features/checkin/presentation/screens/qr_scanner_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/execution/presentation/screens/execution_signature_screen.dart';
import '../../features/history/presentation/screens/history_receipts_screen.dart';
import '../../features/payment/presentation/screens/checkout_pix_screen.dart';
import '../../features/profile/presentation/screens/profile_qr_codes_screen.dart';
import 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.login,
    routes: [
      GoRoute(path: '/', redirect: (context, state) => AppRoutes.login),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        pageBuilder: (context, state) =>
            _buildFadePage(key: state.pageKey, child: const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: AppRoutes.forgotPasswordName,
        pageBuilder: (context, state) => _buildSlideUpPage(
          key: state.pageKey,
          child: const ForgotPasswordScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        name: AppRoutes.dashboardName,
        pageBuilder: (context, state) =>
            _buildFadePage(key: state.pageKey, child: const DashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.discover,
        name: AppRoutes.discoverName,
        pageBuilder: (context, state) =>
            _buildFadePage(key: state.pageKey, child: const DiscoverScreen()),
      ),
      GoRoute(
        path: AppRoutes.salon,
        name: AppRoutes.salonName,
        pageBuilder: (context, state) => _buildSlidePushPage(
          key: state.pageKey,
          child: const SalonProfileScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.service,
        name: AppRoutes.serviceName,
        pageBuilder: (context, state) => _buildSlidePushPage(
          key: state.pageKey,
          child: const ServiceDetailsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.schedule,
        name: AppRoutes.scheduleName,
        pageBuilder: (context, state) => _buildSlidePushPage(
          key: state.pageKey,
          child: const ScheduleSelectionScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        name: AppRoutes.checkoutName,
        pageBuilder: (context, state) => _buildSlidePushPage(
          key: state.pageKey,
          child: const CheckoutPixScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.scanner,
        name: AppRoutes.scannerName,
        pageBuilder: (context, state) => _buildSlideUpPage(
          key: state.pageKey,
          child: const QrScannerScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.execution,
        name: AppRoutes.executionName,
        pageBuilder: (context, state) => _buildSlidePushPage(
          key: state.pageKey,
          child: const ExecutionSignatureScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.history,
        name: AppRoutes.historyName,
        pageBuilder: (context, state) => _buildFadePage(
          key: state.pageKey,
          child: const HistoryReceiptsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: AppRoutes.profileName,
        pageBuilder: (context, state) => _buildFadePage(
          key: state.pageKey,
          child: const ProfileQrCodesScreen(),
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('GLOW')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_outlined, size: 48),
            const SizedBox(height: 16),
            Text('Rota não encontrada: ${state.uri.path}'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go(AppRoutes.login),
              child: const Text('Voltar ao início'),
            ),
          ],
        ),
      ),
    ),
  );
});

Page<dynamic> _buildFadePage({required LocalKey key, required Widget child}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 240),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      final scaleAnimation = Tween<double>(
        begin: 0.985,
        end: 1.0,
      ).animate(curved);

      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(scale: scaleAnimation, child: child),
      );
    },
  );
}

Page<dynamic> _buildSlidePushPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 280),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final offsetAnimation = Tween<Offset>(
        begin: const Offset(0.20, 0.0),
        end: Offset.zero,
      ).animate(curved);
      final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: animation, curve: const Interval(0.0, 0.8)),
      );

      return SlideTransition(
        position: offsetAnimation,
        child: FadeTransition(opacity: fadeAnimation, child: child),
      );
    },
  );
}

Page<dynamic> _buildSlideUpPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final offsetAnimation = Tween<Offset>(
        begin: const Offset(0.0, 0.12),
        end: Offset.zero,
      ).animate(curved);
      final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curved);

      return SlideTransition(
        position: offsetAnimation,
        child: FadeTransition(opacity: fadeAnimation, child: child),
      );
    },
  );
}
