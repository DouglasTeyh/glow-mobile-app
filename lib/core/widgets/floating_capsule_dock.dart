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
    this.items = const [
      FloatingCapsuleDockItem(icon: Icons.explore_outlined, label: 'Explorar'),
      FloatingCapsuleDockItem(icon: Icons.calendar_today_outlined, label: 'Reservas'),
      FloatingCapsuleDockItem(icon: Icons.person_outline_rounded, label: 'Perfil'),
    ],
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<FloatingCapsuleDockItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF09090B),
        borderRadius: BorderRadius.circular(36),
        border: Border.all(color: const Color(0xFF27272A), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (int i = 0; i < items.length; i++)
            _CapsuleItem(
              item: items[i],
              isSelected: currentIndex == i,
              onTap: () => onTap(i),
            ),
        ],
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
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: 44,
        padding: isSelected
            ? const EdgeInsets.symmetric(horizontal: 14)
            : EdgeInsets.zero,
        decoration: isSelected
            ? BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              )
            : null,
        child: isSelected
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item.icon,
                    color: Colors.black,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              )
            : SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        item.icon,
                        color: const Color(0xFF71717A),
                        size: 20,
                      ),
                      Opacity(
                        opacity: 0.0,
                        child: Text(
                          item.label,
                          style: const TextStyle(fontSize: 1),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
