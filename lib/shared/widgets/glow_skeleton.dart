import 'package:flutter/material.dart';

/// Animated shimmer skeleton placeholder matching the `#F7F7F7` / `#242424` palette.
class GlowSkeletonBox extends StatefulWidget {
  const GlowSkeletonBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius = 14,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  State<GlowSkeletonBox> createState() => _GlowSkeletonBoxState();
}

class _GlowSkeletonBoxState extends State<GlowSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final slide = _controller.value * 2 - 1;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(slide - 1, 0),
              end: Alignment(slide + 1, 0),
              colors: const [
                Color(0xFFEAEAE8),
                Color(0xFFF7F7F7),
                Color(0xFFEAEAE8),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Reusable skeleton list for card-based screens.
class GlowSkeletonList extends StatelessWidget {
  const GlowSkeletonList({
    super.key,
    this.itemCount = 4,
    this.padding = const EdgeInsets.all(20),
  });

  final int itemCount;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (_, _) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF242424).withValues(alpha: 0.08),
          ),
        ),
        child: const Row(
          children: [
            GlowSkeletonBox(width: 52, height: 52, borderRadius: 16),
            SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlowSkeletonBox(width: 160, height: 16, borderRadius: 8),
                  SizedBox(height: 8),
                  GlowSkeletonBox(height: 12, borderRadius: 6),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
