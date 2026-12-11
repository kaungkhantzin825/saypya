import 'package:flutter/material.dart';
import '../core/constants.dart';

/// The Sanpya logo on a white disc with a soft teal glow.
///
/// Shared by the login and register screens, which each had their own copy
/// (both using a dark-theme shadow that read as a smudge on the light scaffold).
class BrandMark extends StatelessWidget {
  final double size;

  const BrandMark({super.key, this.size = 66});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppConstants.cardDark,
        shape: BoxShape.circle,
        border: Border.all(color: AppConstants.glassBorder),
        boxShadow: [
          BoxShadow(
            color: AppConstants.primaryTeal.withValues(alpha: 0.18),
            blurRadius: 22,
            spreadRadius: -4,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/sanpya_logo.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
