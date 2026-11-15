import 'package:flutter/material.dart';

class FloatingCapsuleDockItem {
  final IconData icon;
  final String label;

  const FloatingCapsuleDockItem({
    required this.icon,
    required this.label,
  });
}

class FloatingCapsuleDock extends StatelessWidget {
  const FloatingCapsuleDock({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.isVisible = true,
    this.items = const [
      FloatingCapsuleDockItem(icon: Icons.explore_outlined, label: 'Explorar'),
      FloatingCapsuleDockItem(icon: Icons.calendar_today_outlined, label: 'Reservas'),
      FloatingCapsuleDockItem(icon: Icons.person_outline_rounded, label: 'Perfil'),
    ],
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isVisible;
  final List<FloatingCapsuleDockItem> items;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 6),
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          offset: isVisible ? Offset.zero : const Offset(0, 1.8),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: isVisible ? 1.0 : 0.0,
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF09090B),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: const Color(0xFF27272A), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.28),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    _CapsuleItem(
                      item: items[i],
                      isSelected: currentIndex == i,
                      onTap: () => onTap(i),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CapsuleItem extends StatelessWidget {
  const _CapsuleItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final FloatingCapsuleDockItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        height: 46,
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 16 : 0),
        constraints: const BoxConstraints(minWidth: 46),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFF18181B),
          borderRadius: BorderRadius.circular(23),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              item.icon,
              color: isSelected ? Colors.black : const Color(0xFF71717A),
              size: 20,
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SizeTransition(
                    sizeFactor: animation,
                    axis: Axis.horizontal,
                    child: child,
                  ),
                ),
                child: isSelected
                    ? Padding(
                        key: ValueKey('label_${item.label}'),
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                      )
                    : SizedBox.shrink(
                        key: ValueKey('empty_${item.label}'),
                        child: Opacity(
                          opacity: 0.0,
                          child: Text(
                            item.label,
                            style: const TextStyle(fontSize: 1),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
