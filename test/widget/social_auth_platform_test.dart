import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/features/auth/presentation/widgets/auth_design_primitives.dart';

void main() {
  testWidgets('SocialAuthRow displays both Google and Apple ID buttons on iOS',
      (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SocialAuthRow(
            onGoogleTap: () {},
            onAppleTap: () {},
          ),
        ),
      ),
    );

    expect(find.byType(OfficialGoogleSignInButton), findsOneWidget);
    expect(find.byType(OfficialAppleSignInButton), findsOneWidget);

    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('SocialAuthRow displays ONLY Google button on Android',
      (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SocialAuthRow(
            onGoogleTap: () {},
            onAppleTap: () {},
          ),
        ),
      ),
    );

    expect(find.byType(OfficialGoogleSignInButton), findsOneWidget);
    expect(find.byType(OfficialAppleSignInButton), findsNothing);

    debugDefaultTargetPlatformOverride = null;
  });
}
