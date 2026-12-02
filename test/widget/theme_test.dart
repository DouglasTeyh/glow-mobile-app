import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/app/theme/app_theme.dart';
import 'package:glow/app/theme/theme_provider.dart';
import 'package:glow/shared/widgets/glow_bottom_nav.dart';

void main() {
  test('ThemeModeNotifier toggles theme correctly', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(themeModeProvider), ThemeMode.light);

    container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
    expect(container.read(themeModeProvider), ThemeMode.dark);

    container.read(themeModeProvider.notifier).toggleTheme();
    expect(container.read(themeModeProvider), ThemeMode.light);
  });

  testWidgets('GlowBottomNav renders cleanly in dark theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          bottomNavigationBar: GlowBottomNav(currentIndex: 0),
        ),
      ),
    );

    expect(find.byType(GlowBottomNav), findsOneWidget);
    expect(find.text('Explorar'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          bottomNavigationBar: GlowBottomNav(currentIndex: 1),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Reservas'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          bottomNavigationBar: GlowBottomNav(currentIndex: 2),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Perfil'), findsOneWidget);
  });
}

