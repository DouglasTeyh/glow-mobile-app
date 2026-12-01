import 'dart:async';

import 'package:flutter/material.dart';

/// Non-interactive full-bleed background image carousel with cross-fade
/// transitions, subtle Ken Burns zoom-in/out motion, and a bottom gradient
/// fading into palette black (`#242424`).
class AnimatedBackgroundCarousel extends StatefulWidget {
  const AnimatedBackgroundCarousel({
    super.key,
    this.images = defaultOnboardingImages,
    this.displayDuration = const Duration(seconds: 5),
    this.transitionDuration = const Duration(milliseconds: 1400),
  });

  static const List<String> defaultOnboardingImages = [
    'assets/images/onboarding/Gemini_Generated_Image_a19fcsa19fcsa19f.jpg',
    'assets/images/onboarding/Gemini_Generated_Image_g7rvi0g7rvi0g7rv.jpg',
    'assets/images/onboarding/Gemini_Generated_Image_l35cjel35cjel35c.jpg',
    'assets/images/onboarding/Gemini_Generated_Image_pa4f1hpa4f1hpa4f.jpg',
    'assets/images/onboarding/Gemini_Generated_Image_wl3xdawl3xdawl3x.jpg',
  ];

  final List<String> images;
  final Duration displayDuration;
  final Duration transitionDuration;

  @override
  State<AnimatedBackgroundCarousel> createState() =>
      _AnimatedBackgroundCarouselState();
}

class _AnimatedBackgroundCarouselState extends State<AnimatedBackgroundCarousel>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  Timer? _timer;
  late final AnimationController _zoomController;
  late final Animation<double> _zoomAnimation;

  @override
  void initState() {
    super.initState();
    _zoomController = AnimationController(
      vsync: this,
      duration: widget.displayDuration + widget.transitionDuration,
    )..repeat(reverse: true);

    _zoomAnimation = Tween<double>(begin: 1.0, end: 1.09).animate(
      CurvedAnimation(parent: _zoomController, curve: Curves.easeInOut),
    );

    if (widget.images.length > 1) {
      _timer = Timer.periodic(widget.displayDuration, (_) {
        if (!mounted) return;
        setState(() {
          _currentIndex = (_currentIndex + 1) % widget.images.length;
        });
      });
    }
  }

  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      for (final path in widget.images) {
        precacheImage(AssetImage(path), context);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _zoomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.images.isEmpty) {
      return const ColoredBox(color: Color(0xFF242424));
    }

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _zoomAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _zoomAnimation.value,
                child: child,
              );
            },
            child: AnimatedSwitcher(
              duration: widget.transitionDuration,
              switchInCurve: Curves.easeInOut,
              switchOutCurve: Curves.easeInOut,
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    ...previousChildren,
                    ?currentChild,
                  ],
                );
              },
              child: ColorFiltered(
                key: ValueKey<String>(widget.images[_currentIndex]),
                colorFilter: const ColorFilter.matrix(<double>[
                  0.2126, 0.7152, 0.0722, 0, 0,
                  0.2126, 0.7152, 0.0722, 0, 0,
                  0.2126, 0.7152, 0.0722, 0, 0,
                  0, 0, 0, 1, 0,
                ]),
                child: Image.asset(
                  widget.images[_currentIndex],
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
          ),
          // Gradient from middle-downwards into palette black (#242424)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.48, 0.82, 1.0],
                colors: [
                  Colors.transparent,
                  Colors.transparent,
                  Color(0xEB242424),
                  Color(0xFF242424),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
