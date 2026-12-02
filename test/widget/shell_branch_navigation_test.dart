import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:glow/app/router/app_router.dart';
import 'package:glow/app/router/app_routes.dart';
import 'package:glow/features/auth/presentation/providers/auth_providers.dart';
import 'package:glow/features/history/presentation/screens/history_receipts_screen.dart';
import 'package:glow/features/profile/presentation/screens/profile_qr_codes_screen.dart';

const _testCustomer = AuthUserProfile(
  userId: 'usr_test',
  fullName: 'Cliente Teste',
  email: 'teste@glow.app',
  cpfCnpj: '11144477735',
  phone: '81999990000',
  role: 'CUSTOMER',
);

void main() {
  testWidgets('Navegacao para /history renderiza HistoryReceiptsScreen sem tela branca', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialAuthUserProfileProvider.overrideWithValue(_testCustomer),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(appRouterProvider);
            return MaterialApp.router(routerConfig: router);
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    router.go(AppRoutes.history);
    await tester.pumpAndSettle();

    expect(find.byType(HistoryReceiptsScreen), findsOneWidget);
    expect(find.text('Histórico & Recibos'), findsOneWidget);
    expect(find.text('RECIBOS & COMPROVANTES'), findsOneWidget);
  });

  testWidgets('Navegacao para /profile renderiza ProfileQrCodesScreen sem tela branca', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialAuthUserProfileProvider.overrideWithValue(_testCustomer),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(appRouterProvider);
            return MaterialApp.router(routerConfig: router);
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    router.go(AppRoutes.profile);
    await tester.pumpAndSettle();

    expect(find.byType(ProfileQrCodesScreen), findsOneWidget);
    expect(find.text('Meu Perfil'), findsOneWidget);
    expect(find.text('Editar nome e WhatsApp'), findsOneWidget);
    expect(find.text('Sair da Conta'), findsOneWidget);
  });

  testWidgets('Alternancia entre abas no dock renderiza conteudo visivel em cada branch', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          initialAuthUserProfileProvider.overrideWithValue(_testCustomer),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(appRouterProvider);
            return MaterialApp.router(routerConfig: router);
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    router.go(AppRoutes.discover);
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byIcon(Icons.calendar_today_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('Histórico & Recibos'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Meu Perfil'), findsOneWidget);
  });
}
