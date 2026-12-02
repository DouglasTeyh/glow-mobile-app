import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../features/admin/presentation/screens/superadmin_approval_screen.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/auth_welcome_screen.dart';
import '../../features/auth/presentation/screens/force_password_change_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/booking/presentation/screens/schedule_selection_screen.dart';
import '../../features/catalog/presentation/screens/discover_screen.dart';
import '../../features/catalog/presentation/screens/salon_profile_screen.dart';
import '../../features/catalog/presentation/screens/service_details_screen.dart';
import '../../features/checkin/presentation/screens/qr_scanner_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/execution/presentation/screens/execution_signature_screen.dart';
import '../../features/financial/presentation/screens/employee_dashboard_screen.dart';
import '../../features/financial/presentation/screens/owner_dashboard_screen.dart';
import '../../features/history/presentation/screens/history_receipts_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_wizard_screen.dart';
import '../../features/payment/presentation/screens/checkout_pix_screen.dart';
import '../../features/profile/presentation/screens/profile_qr_codes_screen.dart';
import '../../shared/widgets/glow_bottom_nav.dart';
import 'app_routes.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

const _publicRoutes = <String>{
  '/',
  AppRoutes.welcome,
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
  AppRoutes.onboarding,
};

const _authEntryRoutes = <String>{
  AppRoutes.welcome,
  AppRoutes.login,
  AppRoutes.register,
  AppRoutes.forgotPassword,
};

const _customerRoutes = <String>{
  AppRoutes.discover,
  AppRoutes.salon,
  AppRoutes.service,
  AppRoutes.schedule,
  AppRoutes.checkout,
  AppRoutes.history,
  AppRoutes.profile,
  AppRoutes.scanner,
  AppRoutes.execution,
};

const _ownerRoutes = <String>{
  AppRoutes.ownerDashboard,
  AppRoutes.profile,
  AppRoutes.onboarding,
  AppRoutes.dashboard,
  AppRoutes.scanner,
  AppRoutes.execution,
};

const _employeeRoutes = <String>{
  AppRoutes.employeeDashboard,
  AppRoutes.profile,
  AppRoutes.scanner,
  AppRoutes.execution,
};

String _homeForRole(String role) {
  switch (role.toUpperCase()) {
    case 'ESTABLISHMENT_OWNER':
      return AppRoutes.ownerDashboard;
    case 'EMPLOYEE':
      return AppRoutes.employeeDashboard;
    case 'SUPER_ADMIN':
      return AppRoutes.adminApprovals;
    case 'CUSTOMER':
    default:
      return AppRoutes.discover;
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: ref.read(authActiveUserProfileProvider) != null
        ? _homeForRole(ref.read(authActiveUserProfileProvider)!.role)
        : AppRoutes.welcome,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final mustChange = ref.watch(authMustChangePasswordProvider);
      if (mustChange && loc != AppRoutes.forcePasswordChange) {
        return AppRoutes.forcePasswordChange;
      }

      final user = ref.watch(authActiveUserProfileProvider);
      if (user == null) {
        if (_publicRoutes.contains(loc)) return null;
        return AppRoutes.welcome;
      }

      final role = user.role.toUpperCase();
      final isProfileIncomplete = role == 'CUSTOMER' &&
          (user.cpfCnpj.trim().isEmpty || user.phone.trim().isEmpty);
      if (isProfileIncomplete) {
        if (_publicRoutes.contains(loc)) return null;
        return AppRoutes.login;
      }

      final home = _homeForRole(user.role);
      if (_authEntryRoutes.contains(loc)) {
        return home;
      }

      if (role == 'SUPER_ADMIN') return null;
      if (role == 'ESTABLISHMENT_OWNER' && !_ownerRoutes.contains(loc)) {
        return home;
      }
      if (role == 'EMPLOYEE' && !_employeeRoutes.contains(loc)) {
        return home;
      }
      if (role == 'CUSTOMER' && !_customerRoutes.contains(loc)) {
        return home;
      }
      return null;
    },
    routes: [
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/',
        redirect: (context, state) => AppRoutes.login,
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.forcePasswordChange,
        name: AppRoutes.forcePasswordChangeName,
        pageBuilder: (context, state) => _buildSlideUpPage(
          key: state.pageKey,
          child: const ForcePasswordChangeScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.onboarding,
        name: AppRoutes.onboardingName,
        pageBuilder: (context, state) => _buildSlideUpPage(
          key: state.pageKey,
          child: const OnboardingWizardScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.adminApprovals,
        name: AppRoutes.adminApprovalsName,
        pageBuilder: (context, state) => _buildFadePage(
          key: state.pageKey,
          child: const SuperAdminApprovalScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.welcome,
        name: AppRoutes.welcomeName,
        pageBuilder: (context, state) =>
            _buildFadePage(key: state.pageKey, child: const AuthWelcomeScreen()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.register,
        name: AppRoutes.registerName,
        pageBuilder: (context, state) =>
            _buildSlideUpPage(key: state.pageKey, child: const RegisterScreen()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        pageBuilder: (context, state) =>
            _buildFadePage(key: state.pageKey, child: const LoginScreen()),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.forgotPassword,
        name: AppRoutes.forgotPasswordName,
        pageBuilder: (context, state) => _buildSlideUpPage(
          key: state.pageKey,
          child: const ForgotPasswordScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.dashboard,
        name: AppRoutes.dashboardName,
        pageBuilder: (context, state) =>
            _buildFadePage(key: state.pageKey, child: const DashboardScreen()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _ShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            preload: true,
            routes: [
              GoRoute(
                path: AppRoutes.discover,
                name: AppRoutes.discoverName,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: DiscoverScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            preload: true,
            routes: [
              GoRoute(
                path: AppRoutes.history,
                name: AppRoutes.historyName,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: HistoryReceiptsScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            preload: true,
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: AppRoutes.profileName,
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: ProfileQrCodesScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.salon,
        name: AppRoutes.salonName,
        pageBuilder: (context, state) => CupertinoPage<void>(
          key: state.pageKey,
          child: const SalonProfileScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.service,
        name: AppRoutes.serviceName,
        pageBuilder: (context, state) => CupertinoPage<void>(
          key: state.pageKey,
          child: const ServiceDetailsScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.schedule,
        name: AppRoutes.scheduleName,
        pageBuilder: (context, state) => CupertinoPage<void>(
          key: state.pageKey,
          child: const ScheduleSelectionScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.checkout,
        name: AppRoutes.checkoutName,
        pageBuilder: (context, state) => CupertinoPage<void>(
          key: state.pageKey,
          child: const CheckoutPixScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.scanner,
        name: AppRoutes.scannerName,
        pageBuilder: (context, state) => _buildSlideUpPage(
          key: state.pageKey,
          child: const QrScannerScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.execution,
        name: AppRoutes.executionName,
        pageBuilder: (context, state) => CupertinoPage<void>(
          key: state.pageKey,
          child: const ExecutionSignatureScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.ownerDashboard,
        name: AppRoutes.ownerDashboardName,
        pageBuilder: (context, state) => CupertinoPage<void>(
          key: state.pageKey,
          child: const OwnerDashboardScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: AppRoutes.employeeDashboard,
        name: AppRoutes.employeeDashboardName,
        pageBuilder: (context, state) => CupertinoPage<void>(
          key: state.pageKey,
          child: const EmployeeDashboardScreen(),
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Glow')),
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
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      final scaleAnimation = Tween<double>(
        begin: 0.96,
        end: 1.0,
      ).animate(curved);
      final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curved);

      return FadeTransition(
        opacity: fadeAnimation,
        child: ScaleTransition(scale: scaleAnimation, child: child),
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
    transitionDuration: const Duration(milliseconds: 360),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.fastOutSlowIn,
        reverseCurve: Curves.fastOutSlowIn,
      );
      final offsetAnimation = Tween<Offset>(
        begin: const Offset(0.0, 1.0),
        end: Offset.zero,
      ).animate(curved);

      return SlideTransition(position: offsetAnimation, child: child);
    },
  );
}

class _ShellScaffold extends ConsumerWidget {
  const _ShellScaffold({required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDockVisible = ref.watch(dockVisibilityProvider);
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.stationaryGradient,
            ),
            child: navigationShell,
          ),
          GlowBottomNav(
            currentIndex: navigationShell.currentIndex,
            isVisible: isDockVisible,
            onTap: (index) => navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            ),
          ),
        ],
      ),
    );
  }
}
