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
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        name: AppRoutes.forgotPasswordName,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        name: AppRoutes.dashboardName,
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.discover,
        name: AppRoutes.discoverName,
        builder: (context, state) => const DiscoverScreen(),
      ),
      GoRoute(
        path: AppRoutes.salon,
        name: AppRoutes.salonName,
        builder: (context, state) => const SalonProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.service,
        name: AppRoutes.serviceName,
        builder: (context, state) => const ServiceDetailsScreen(),
      ),
      GoRoute(
        path: AppRoutes.schedule,
        name: AppRoutes.scheduleName,
        builder: (context, state) => const ScheduleSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        name: AppRoutes.checkoutName,
        builder: (context, state) => const CheckoutPixScreen(),
      ),
      GoRoute(
        path: AppRoutes.scanner,
        name: AppRoutes.scannerName,
        builder: (context, state) => const QrScannerScreen(),
      ),
      GoRoute(
        path: AppRoutes.execution,
        name: AppRoutes.executionName,
        builder: (context, state) => const ExecutionSignatureScreen(),
      ),
      GoRoute(
        path: AppRoutes.history,
        name: AppRoutes.historyName,
        builder: (context, state) => const HistoryReceiptsScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: AppRoutes.profileName,
        builder: (context, state) => const ProfileQrCodesScreen(),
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
