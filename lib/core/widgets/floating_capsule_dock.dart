import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FloatingCapsuleDockItem {
  final IconData icon;
  final String label;
  final Key? key;

  const FloatingCapsuleDockItem({
    required this.icon,
    required this.label,
    this.key,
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
    final bg = Theme.of(context).scaffoldBackgroundColor;
    return Align(
      alignment: Alignment.bottomCenter,
      child: SizedBox(
        width: double.infinity,
        height: 180,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            if (isVisible)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.35, 0.72, 1.0],
                        colors: [
                          bg.withValues(alpha: 0.0),
                          bg.withValues(alpha: 0.25),
                          bg.withValues(alpha: 0.85),
                          bg,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          SafeArea(
        top: false,
        bottom: false,
        child: AnimatedSlide(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          offset: isVisible ? Offset.zero : const Offset(0, 1.8),
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: isVisible ? 1.0 : 0.0,
            child: Container(
              margin: const EdgeInsets.fromLTRB(28, 0, 28, 28),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF242424),
                borderRadius: BorderRadius.circular(38),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.14),
                  width: 1,
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  const gap = 8.0;
                  const unselectedWidth = 58.0;
                  const selectedWidth = 122.0;
                  final count = items.length;
                  final totalWidth =
                      selectedWidth + (count - 1) * (unselectedWidth + gap);
                  final clampedIndex = currentIndex.clamp(0, count - 1);

                  double itemLeft(int i) {
                    if (i <= clampedIndex) {
                      return i * (unselectedWidth + gap);
                    }
                    return (i - 1) * (unselectedWidth + gap) +
                        selectedWidth +
                        gap;
                  }

                  return SizedBox(
                    width: totalWidth,
                    height: 58,
                    child: Stack(
                      children: [
                        for (int i = 0; i < count; i++)
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOutCubic,
                            left: itemLeft(i),
                            top: 0,
                            bottom: 0,
                            width: i == clampedIndex
                                ? selectedWidth
                                : unselectedWidth,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: const Color(0xFF2E2E2E),
                                borderRadius: BorderRadius.circular(29),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.08),
                                  width: 1,
                                ),
                              ),
                            ),
                          ),
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeOutCubic,
                          left: clampedIndex * (unselectedWidth + gap),
                          top: 0,
                          bottom: 0,
                          width: selectedWidth,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xFFB8EB0E),
                              borderRadius: BorderRadius.circular(29),
                              border: Border.all(
                                color: const Color(0xFFB8EB0E),
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                        for (int i = 0; i < count; i++)
                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOutCubic,
                            left: itemLeft(i),
                            top: 0,
                            bottom: 0,
                            width: i == clampedIndex
                                ? selectedWidth
                                : unselectedWidth,
                            child: _CapsuleItem(
                              item: items[i],
                              isSelected: clampedIndex == i,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                onTap(i);
                              },
                            ),
                          ),
                      ],
                    ),
                  );
                },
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

class _CapsuleItem extends StatefulWidget {
  const _CapsuleItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final FloatingCapsuleDockItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_CapsuleItem> createState() => _CapsuleItemState();
}

class _CapsuleItemState extends State<_CapsuleItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.item.label,
      button: true,
      selected: widget.isSelected,
      child: Tooltip(
        message: widget.item.label,
        child: GestureDetector(
          key: widget.item.key,
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _isPressed ? 0.96 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutCubic,
            child: Container(
              height: 58,
              padding: EdgeInsets.symmetric(
                horizontal: widget.isSelected ? 14 : 0,
              ),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(29),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final showLabel =
                      widget.isSelected && constraints.maxWidth >= 88;
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        widget.item.icon,
                        color: widget.isSelected
                            ? const Color(0xFF242424)
                            : const Color(0xFFA1A1AA),
                        size: 24,
                      ),
                      if (showLabel) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            widget.item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF242424),
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
