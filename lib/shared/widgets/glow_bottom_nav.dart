import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_routes.dart';
import '../../core/widgets/floating_capsule_dock.dart';

class DockVisibilityNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  @override
  set state(bool value) => super.state = value;
}

final dockVisibilityProvider =
    NotifierProvider<DockVisibilityNotifier, bool>(
  DockVisibilityNotifier.new,
);

class GlowBottomNav extends StatelessWidget {
  const GlowBottomNav({
    super.key,
    required this.currentIndex,
    this.onTap,
    this.isVisible = true,
  });

  final int currentIndex;
  final ValueChanged<int>? onTap;
  final bool isVisible;

  static const _routes = [
    AppRoutes.discover,
    AppRoutes.history,
    AppRoutes.profile,
  ];

  @override
  Widget build(BuildContext context) {
    return FloatingCapsuleDock(
      currentIndex: currentIndex,
      isVisible: isVisible,
      onTap: (index) {
        if (onTap != null) {
          onTap!(index);
        } else if (currentIndex != index) {
          context.go(_routes[index]);
        }
      },
    );
  }
}
