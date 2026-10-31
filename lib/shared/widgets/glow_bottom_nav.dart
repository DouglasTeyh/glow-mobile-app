import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/app_routes.dart';

class GlowBottomNav extends StatelessWidget {
  const GlowBottomNav({super.key, required this.currentIndex});

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          height: 78,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(44),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.50),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(44),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
              child: Stack(
                children: [
                  // Base liquid glass body
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(44),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF333336).withValues(alpha: 0.72),
                          const Color(0xFF141416).withValues(alpha: 0.90),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.32),
                        width: 1.2,
                      ),
                    ),
                  ),

                  // Top specular curved reflection (liquid glass sheen)
                  Positioned(
                    top: 1,
                    left: 20,
                    right: 20,
                    height: 22,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(40),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.40),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Bottom subtle inner refraction
                  Positioned(
                    bottom: 1,
                    left: 24,
                    right: 24,
                    height: 12,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(40),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.35),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Navigation items
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 5,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _LiquidGlassNavItem(
                          label: 'Explorar',
                          isSelected: currentIndex == 0,
                          iconWidget: const Icon(
                            Icons.public,
                            size: 26,
                            color: Colors.white,
                          ),
                          onTap: () {
                            if (currentIndex != 0) {
                              context.go(AppRoutes.discover);
                            }
                          },
                        ),
                        _LiquidGlassNavItem(
                          label: 'Reservas',
                          isSelected: currentIndex == 1,
                          iconWidget: const _CalendarClockIcon(),
                          onTap: () {
                            if (currentIndex != 1) {
                              context.go(AppRoutes.history);
                            }
                          },
                        ),
                        _LiquidGlassNavItem(
                          label: 'Meu Perfil',
                          isSelected: currentIndex == 2,
                          iconWidget: const Icon(
                            Icons.account_circle,
                            size: 27,
                            color: Colors.white,
                          ),
                          onTap: () {
                            if (currentIndex != 2) {
                              context.go(AppRoutes.profile);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LiquidGlassNavItem extends StatelessWidget {
  const _LiquidGlassNavItem({
    required this.label,
    required this.isSelected,
    required this.iconWidget,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Widget iconWidget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Selected Liquid Glass Pod
              if (isSelected)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(34),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFFA0A0A5).withValues(alpha: 0.58),
                          const Color(0xFF6B6B70).withValues(alpha: 0.42),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.70),
                        width: 1.3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.30),
                          blurRadius: 6,
                          offset: const Offset(0, -1),
                        ),
                      ],
                    ),
                  ),
                ),

              // Specular oval highlight on top of selected capsule
              if (isSelected)
                Positioned(
                  top: 2,
                  left: 10,
                  right: 10,
                  height: 22,
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withValues(alpha: 0.82),
                            Colors.white.withValues(alpha: 0.10),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              // Content: Icon and Text
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Opacity(
                      opacity: isSelected ? 1.0 : 0.80,
                      child: iconWidget,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.85),
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        fontSize: 12.5,
                        letterSpacing: 0.2,
                        shadows: isSelected
                            ? [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.45),
                                  blurRadius: 4,
                                  offset: const Offset(0, 1),
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarClockIcon extends StatelessWidget {
  const _CalendarClockIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 27,
      height: 26,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned(
            left: 0,
            top: 0,
            child: Icon(Icons.calendar_month, size: 24, color: Colors.white),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(1),
              decoration: const BoxDecoration(
                color: Color(0xFF4A4A4E),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.access_time_filled,
                size: 11,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
