import 'package:flutter/material.dart';

enum GlowButtonVariant { primary, secondary, text }

class GlowButton extends StatefulWidget {
  const GlowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = GlowButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final GlowButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool fullWidth;

  @override
  State<GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<GlowButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final enabled = widget.onPressed != null && !widget.isLoading;

    final child = widget.isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.variant == GlowButtonVariant.primary
                    ? colors.onPrimary
                    : colors.primary,
              ),
            ),
          )
        : Row(
            mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 18),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    letterSpacing: -0.1,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          );

    final minSize = Size(widget.fullWidth ? double.infinity : 48, 52);

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: Tooltip(
        message: widget.label,
        child: Listener(
          onPointerDown: enabled ? (_) => setState(() => _isPressed = true) : null,
          onPointerUp: enabled ? (_) => setState(() => _isPressed = false) : null,
          onPointerCancel: enabled ? (_) => setState(() => _isPressed = false) : null,
          child: AnimatedScale(
            scale: _isPressed ? 0.985 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutCubic,
            child: switch (widget.variant) {
              GlowButtonVariant.primary => FilledButton(
                onPressed: widget.isLoading ? null : widget.onPressed,
                style: FilledButton.styleFrom(
                  minimumSize: minSize,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: child,
              ),
              GlowButtonVariant.secondary => OutlinedButton(
                onPressed: widget.isLoading ? null : widget.onPressed,
                style: OutlinedButton.styleFrom(
                  minimumSize: minSize,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  foregroundColor: colors.primary,
                  side: BorderSide(color: colors.outline, width: 1.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: child,
              ),
              GlowButtonVariant.text => TextButton(
                onPressed: widget.isLoading ? null : widget.onPressed,
                style: TextButton.styleFrom(
                  minimumSize: minSize,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  foregroundColor: colors.primary,
                ),
                child: child,
              ),
            },
          ),
        ),
      ),
    );
  }
}
