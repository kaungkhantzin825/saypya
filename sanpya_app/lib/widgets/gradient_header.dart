import 'package:flutter/material.dart';
import '../core/constants.dart';

/// Page title block used by the four authenticated tabs.
///
/// On the light theme the old treatment was invisible: a 40%-opacity teal wash
/// that read as nothing against the near-white scaffold, and a back button
/// filled with `Colors.white.withValues(alpha: 0.1)`. The gradient is now a soft teal
/// tint and the back button is a real surface with a border and shadow.
///
/// `height` is now a *minimum*: long titles or a large text scale grow the
/// header instead of clipping it.
class GradientHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final bool showBackButton;
  final double height;

  const GradientHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.showBackButton = false,
    this.height = 160.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: height),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        left: 20,
        right: 20,
        bottom: 16,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0x240D9488), // soft teal tint
            Color(0x0F06B6D4),
            Colors.transparent,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (showBackButton) ...[
                const _BackButton(),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Text(
                  title,
                  // No negative letter-spacing: Myanmar stacked diacritics
                  // collide when the glyphs are pulled together.
                  style: Theme.of(context).textTheme.headlineSmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (actions != null) ...actions!,
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Padding(
              padding: EdgeInsets.only(left: showBackButton ? 58 : 0),
              child: Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).backButtonTooltip,
      child: Material(
        color: AppConstants.cardDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          side: const BorderSide(color: AppConstants.outlineVariant),
        ),
        child: InkWell(
          onTap: () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          child: const SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 16,
              color: AppConstants.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
