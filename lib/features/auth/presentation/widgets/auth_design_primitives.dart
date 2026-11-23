import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class EditorialWaveClipper extends CustomClipper<Path> {
  const EditorialWaveClipper();

  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 36);
    final firstControl = Offset(size.width * 0.28, size.height + 6);
    final firstEnd = Offset(size.width * 0.62, size.height - 22);
    path.quadraticBezierTo(
      firstControl.dx,
      firstControl.dy,
      firstEnd.dx,
      firstEnd.dy,
    );
    final secondControl = Offset(size.width * 0.88, size.height - 46);
    final secondEnd = Offset(size.width, size.height - 24);
    path.quadraticBezierTo(
      secondControl.dx,
      secondControl.dy,
      secondEnd.dx,
      secondEnd.dy,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class SilkContourPainter extends CustomPainter {
  const SilkContourPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int i = 0; i < 5; i++) {
      final path = Path();
      final startY = size.height * (0.15 + i * 0.16);
      path.moveTo(0, startY);
      path.cubicTo(
        size.width * 0.35,
        startY - 35 + (i * 12),
        size.width * 0.65,
        startY + 45 - (i * 10),
        size.width,
        startY - 18 + (i * 14),
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MonochromeEmblemPainter extends CustomPainter {
  const MonochromeEmblemPainter({this.color = const Color(0xFF09090B)});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width * 0.5, 0);
    path.quadraticBezierTo(size.width, size.height * 0.3, size.width * 0.5, size.height);
    path.quadraticBezierTo(0, size.height * 0.3, size.width * 0.5, 0);
    canvas.drawPath(path, fillPaint);

    final strokePaint = Paint()
      ..color = color.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(size.width * 0.5, 0),
      Offset(size.width * 0.5, size.height),
      strokePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GoogleLogoPainter extends CustomPainter {
  const GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.36;
    final strokeWidth = size.width * 0.17;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -math.pi * 0.72, math.pi * 0.48, false, paint);

    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -math.pi * 0.24, math.pi * 0.44, false, paint);

    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, math.pi * 0.20, math.pi * 0.54, false, paint);

    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, math.pi * 0.74, math.pi * 0.54, false, paint);

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    final barHeight = strokeWidth;
    final barRect = Rect.fromLTWH(
      center.dx - strokeWidth * 0.1,
      center.dy - barHeight / 2,
      radius + strokeWidth * 0.1,
      barHeight,
    );
    canvas.drawRect(barRect, barPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class OfficialGoogleSignInButton extends StatelessWidget {
  const OfficialGoogleSignInButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE4E4E7), width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CustomPaint(painter: GoogleLogoPainter()),
          ),
        ),
      ),
    );
  }
}

class OfficialAppleSignInButton extends StatelessWidget {
  const OfficialAppleSignInButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: const Color(0xFF09090B),
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF27272A), width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.14),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Center(
          child: Icon(Icons.apple, size: 26, color: Colors.white),
        ),
      ),
    );
  }
}

class SocialAuthRow extends StatelessWidget {
  const SocialAuthRow({
    super.key,
    required this.onGoogleTap,
    this.onAppleTap,
  });

  final VoidCallback onGoogleTap;
  final VoidCallback? onAppleTap;

  @override
  Widget build(BuildContext context) {
    final isApplePlatform = defaultTargetPlatform == TargetPlatform.iOS;

    return Column(
      children: [
        Row(
          children: [
            const Expanded(
              child: Divider(color: Color(0xFFE4E4E7), thickness: 1.0),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                'Ou continue com',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF71717A),
                ),
              ),
            ),
            const Expanded(
              child: Divider(color: Color(0xFFE4E4E7), thickness: 1.0),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OfficialGoogleSignInButton(onTap: onGoogleTap),
            if (isApplePlatform) ...[
              const SizedBox(width: 16),
              OfficialAppleSignInButton(onTap: onAppleTap ?? () {}),
            ],
          ],
        ),
      ],
    );
  }
}

