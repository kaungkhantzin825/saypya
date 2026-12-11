import 'package:flutter/material.dart';
import '../core/constants.dart';

/// The app's standard surface card.
///
/// This began as a dark-theme glassmorphism card: it filled with
/// `cardDark.withValues(alpha: 0.45)` and cast a `Colors.black.withValues(alpha: 0.25)`
/// blur-20 shadow. Once the palette was flipped to light, that fill was white
/// at 45% over a near-white scaffold — effectively invisible — and the shadow
/// read as a dirty smudge. Every screen that used it looked washed out.
///
/// It is now an opaque surface with a hairline border and a two-layer soft
/// shadow. The constructor is unchanged, so existing call sites keep working.
///
/// The default radius is the Material 3 `large` shape (16dp) and the border
/// uses the M3 `outlineVariant` role, which is what Material specifies for a
/// divider-strength edge on a surface.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? color;
  final Border? border;
  final List<BoxShadow>? boxShadow;

  /// Retained only for source compatibility with existing call sites.
  /// Ignored: the surface is opaque, so a backdrop blur would cost a layer and
  /// change nothing on screen.
  final double blurSigma;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = AppConstants.radiusLg,
    this.color,
    this.border,
    this.boxShadow,
    this.blurSigma = 15.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: color ?? AppConstants.cardDark,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border ??
            Border.all(color: AppConstants.outlineVariant, width: 1),
        boxShadow: boxShadow ?? AppConstants.cardShadow,
      ),
      child: child,
    );
  }
}
