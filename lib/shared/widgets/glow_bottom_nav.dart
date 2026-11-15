import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_routes.dart';
import '../../core/widgets/floating_capsule_dock.dart';

class GlowBottomNav extends StatelessWidget {
  const GlowBottomNav({super.key, required this.currentIndex, this.onTap});

  final int currentIndex;
  final ValueChanged<int>? onTap;

  static const _routes = [
    AppRoutes.discover,
    AppRoutes.history,
    AppRoutes.profile,
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      left: false,
      right: false,
      bottom: true,
      child: FloatingCapsuleDock(
        currentIndex: currentIndex,
        onTap: (index) {
          if (onTap != null) {
            onTap!(index);
          } else if (currentIndex != index) {
            context.go(_routes[index]);
          }
        },
      ),
    );
  }
}
