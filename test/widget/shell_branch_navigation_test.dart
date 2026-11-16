import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:glow/app/router/app_router.dart';
import 'package:glow/app/router/app_routes.dart';
import 'package:glow/features/history/presentation/screens/history_receipts_screen.dart';
import 'package:glow/features/profile/presentation/screens/profile_qr_codes_screen.dart';

void main() {
  testWidgets('Navegacao para /history renderiza HistoryReceiptsScreen sem tela branca', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(appRouterProvider);
            return MaterialApp.router(routerConfig: router);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    router.go(AppRoutes.history);
    await tester.pumpAndSettle();

    expect(find.byType(HistoryReceiptsScreen), findsOneWidget);
    expect(find.text('HISTÓRICO & RECIBOS'), findsOneWidget);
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
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(appRouterProvider);
            return MaterialApp.router(routerConfig: router);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    router.go(AppRoutes.profile);
    await tester.pumpAndSettle();

    expect(find.byType(ProfileQrCodesScreen), findsOneWidget);
    expect(find.text('MEU PERFIL'), findsOneWidget);
    expect(find.text('CONTA & SEGURANÇA'), findsOneWidget);
    expect(find.text('ATALHOS & GESTÃO DO ECOSSISTEMA'), findsOneWidget);
  });

  testWidgets('Alternancia entre abas no dock renderiza conteudo visivel em cada branch', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late GoRouter router;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            router = ref.watch(appRouterProvider);
            return MaterialApp.router(routerConfig: router);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    router.go(AppRoutes.discover);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reservas').first, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('HISTÓRICO & RECIBOS'), findsOneWidget);

    await tester.tap(find.text('Perfil').first, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('MEU PERFIL'), findsOneWidget);
  });
}
