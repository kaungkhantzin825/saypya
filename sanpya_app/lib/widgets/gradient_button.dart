import 'package:flutter/material.dart';
import '../core/constants.dart';

/// Full-width gradient call-to-action with an inline spinner.
///
/// Login and register each had their own near-identical copy of this, both
/// using a translucent teal glow that was tuned for a dark background.
///
/// It now matches the Material 3 button shape (a stadium/pill, exactly like
/// `FilledButton`) and enforces the 48dp minimum touch target, so a gradient
/// button and a themed `FilledButton` can sit side by side without looking
/// like two different design systems.
class GradientButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;

  const GradientButton({
    super.key,
    required this.label,
    this.loading = false,
    required this.onPressed,
    this.icon,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = !loading && onPressed != null;
    final shape = StadiumBorder(
      side: enabled
          ? BorderSide.none
          : const BorderSide(color: AppConstants.outlineVariant),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: SizedBox(
        width: double.infinity,
        height: height < AppConstants.minTouchTarget
            ? AppConstants.minTouchTarget
            : height,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: shape,
            gradient: enabled ? AppConstants.cyanTealGradient : null,
            color: enabled ? null : AppConstants.surfaceContainerHigh,
            shadows: enabled
                ? [
                    BoxShadow(
                      color: AppConstants.tealDeep.withValues(alpha: 0.28),
                      blurRadius: 14,
                      spreadRadius: -2,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: ElevatedButton(
            onPressed: enabled ? onPressed : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              disabledBackgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: Colors.white,
              shape: shape,
              padding: const EdgeInsets.symmetric(horizontal: 24),
            ),
            child: loading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 19, color: Colors.white),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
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
