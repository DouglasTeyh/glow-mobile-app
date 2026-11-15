import 'package:flutter/material.dart';
import 'package:glow/core/theme/app_colors.dart';

class BentoCardData {
  const BentoCardData({
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    this.isDark = false,
    this.onTap,
  });

  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final bool isDark;
  final VoidCallback? onTap;
}

class AsymmetricBentoPair extends StatelessWidget {
  const AsymmetricBentoPair({
    super.key,
    required this.left,
    required this.right,
  });

  final BentoCardData left;
  final BentoCardData right;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _BentoCard(data: left),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _BentoCard(data: right),
        ),
      ],
    );
  }
}

class _BentoCard extends StatelessWidget {
  const _BentoCard({
    required this.data,
  });

  final BentoCardData data;

  @override
  Widget build(BuildContext context) {
    final bg = data.isDark ? AppColors.obsidianBlack : AppColors.canvasAlabaster;
    final fg = data.isDark ? AppColors.canvasWhite : AppColors.textPrimary;
    final muted = data.isDark ? AppColors.textMuted : AppColors.textSecondary;
    final border = data.isDark ? AppColors.borderDark : AppColors.borderLight;

    return InkWell(
      onTap: data.onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        height: 132,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    data.title.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  data.icon,
                  size: 16,
                  color: muted,
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                data.value,
                style: TextStyle(
                  color: fg,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            if (data.subtitle != null)
              Text(
                data.subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              )
            else
              const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}

