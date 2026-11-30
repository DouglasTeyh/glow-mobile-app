import 'dart:ui';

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
    return Align(
      alignment: Alignment.bottomCenter,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          if (isVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 145,
              child: IgnorePointer(
                child: ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.58, 1.0],
                    colors: [Colors.transparent, Colors.black, Colors.black],
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: ClipRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0x00F7F7F7),
                              Color(0xCCFFFFFF),
                            ],
                          ),
                        ),
                      ),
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
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < items.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    if (currentIndex == i)
                      Flexible(
                        child: _CapsuleItem(
                          item: items[i],
                          isSelected: true,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onTap(i);
                          },
                        ),
                      )
                    else
                      SizedBox(
                        width: 58,
                        height: 58,
                        child: _CapsuleItem(
                          item: items[i],
                          isSelected: false,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onTap(i);
                          },
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
        ),
        ],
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
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              height: 58,
              padding: EdgeInsets.symmetric(
                horizontal: widget.isSelected ? 18 : 0,
              ),
              constraints: const BoxConstraints(minWidth: 58),
              decoration: BoxDecoration(
                color: widget.isSelected
                    ? const Color(0xFFB8EB0E)
                    : const Color(0xFF2E2E2E),
                borderRadius: BorderRadius.circular(29),
                border: Border.all(
                  color: widget.isSelected
                      ? const Color(0xFFB8EB0E)
                      : Colors.white.withValues(alpha: 0.08),
                  width: 1,
                ),
              ),
              child: Row(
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
                  if (widget.isSelected) ...[
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        widget.item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF242424),
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ] else
                    SizedBox.shrink(
                      child: Text(widget.item.label),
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
