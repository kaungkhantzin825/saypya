import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppConstants {
  /// Base API URL.
  ///
  /// Override it at run/build time without editing code:
  ///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
  ///
  /// Handy values:
  ///   Android emulator  → http://10.0.2.2:8000/api
  ///   iOS sim / web     → http://127.0.0.1:8000/api
  ///   Production        → https://sanpyalearning.com/api  (the default)
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://sanpyalearning.com/api',
  );

  // Auth keys for SharedPreferences
  static const String tokenKey = 'auth_token';
  static const String userKey = 'auth_user';

  // Currency formatting helper for Myanmar Kyat
  static String formatPrice(double price) {
    final formatter = NumberFormat('#,###', 'en_US');
    return '${formatter.format(price)} Ks';
  }

  // ─────────────────────────────────────────────────────────
  //  Light palette
  //
  //  The `*Dark` names are historical — this app is a light theme. The values
  //  are the light surfaces; renaming them would touch every screen, so the
  //  names stayed and the comments carry the truth.
  // ─────────────────────────────────────────────────────────
  static const Color primaryTeal = Color(0xFF0D9488); // Teal
  static const Color secondaryCyan = Color(0xFF06B6D4); // Cyan

  /// Teal dark enough for text/icons on white. `primaryTeal` and
  /// `secondaryCyan` are both too light to read as small type on a light
  /// surface (cyan on white is ~2:1, well under the 4.5:1 floor).
  static const Color tealDeep = Color(0xFF0F766E);
  static const Color bgDark = Color(0xFFF8FAFC); // Scaffold background (near-white)
  static const Color cardDark = Color(0xFFFFFFFF); // Card surface (white)
  static const Color textPrimary = Color(0xFF0F172A); // Primary text (deep slate)
  static const Color textSecondary = Color(0xFF64748B); // Secondary text (slate gray)
  static const Color accentGreen = Color(0xFF10B981); // Emerald Green
  static const Color accentRed = Color(0xFFEF4444); // Red
  static const Color accentGold = Color(0xFFF59E0B); // Amber/Gold for CTAs

  /// Hairline border for surfaces. The old value was 7% black, which is
  /// invisible against `bgDark` — cards had no visible edge at all.
  static const Color glassBorder = Color(0x1F0F172A);

  /// Slightly stronger border for elements that need to read as tappable.
  static const Color strongBorder = Color(0x330F172A);

  /// Muted fill for chips, pills and unselected options.
  static const Color subtleFill = Color(0xFFF1F5F9);

  /// Bottom padding a tab body needs so its last item stays reachable: the
  /// scaffold uses `extendBody`, so content flows *behind* the 68px floating
  /// nav bar (+12px margin, + safe area). Lists that only padded `vertical: 10`
  /// had their last card permanently hidden under the bar.
  static const double navClearance = 96.0;

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryTeal, Color(0xFF0F766E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cyanTealGradient = LinearGradient(
    colors: [secondaryCyan, primaryTeal],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [bgDark, Color(0xFFE2E8F0)], // Clean light gradient
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ─────────────────────────────────────────────────────────
  //  Elevation
  //
  //  These replace `Colors.black.withValues(alpha: 0.25)` + blur 20, which was
  //  written for a dark background and read as a dirty smudge on white. A
  //  light UI needs two stacked, low-alpha, tightly-offset shadows.
  // ─────────────────────────────────────────────────────────
  static List<BoxShadow> get cardShadow => const [
        BoxShadow(
          color: Color(0x140F172A), // 8% slate
          blurRadius: 16,
          spreadRadius: -4,
          offset: Offset(0, 6),
        ),
        BoxShadow(
          color: Color(0x0A0F172A), // 4% slate
          blurRadius: 3,
          offset: Offset(0, 1),
        ),
      ];

  /// Stronger elevation for the floating bottom navigation bar.
  static List<BoxShadow> get navShadow => const [
        BoxShadow(
          color: Color(0x1F0F172A),
          blurRadius: 24,
          spreadRadius: -6,
          offset: Offset(0, 10),
        ),
        BoxShadow(
          color: Color(0x0F0F172A),
          blurRadius: 4,
          offset: Offset(0, 1),
        ),
      ];

  // ─────────────────────────────────────────────────────────
  //  Material 3 tokens
  //
  //  Google's Material 3 defines a fixed shape scale and a fixed set of
  //  "surface container" roles instead of ad-hoc greys. Using the real scale
  //  is what makes a screen read as Material rather than merely rounded.
  // ─────────────────────────────────────────────────────────

  /// M3 shape scale (extraSmall → extraLarge).
  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 28;

  /// M3 minimum touch target. Interactive elements below this fail the
  /// accessibility guidance and feel cramped on phones.
  static const double minTouchTarget = 48;

  /// M3 surface-container roles, light scheme. `surface` is the card face;
  /// the containers step away from it as elevation rises.
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF7FAFA);
  static const Color surfaceContainer = Color(0xFFF1F5F4);
  static const Color surfaceContainerHigh = Color(0xFFEAEFEE);
  static const Color surfaceContainerHighest = Color(0xFFE4EAE9);

  /// M3 outline roles. `outline` is for boundaries that must be perceived;
  /// `outlineVariant` is for decorative dividers.
  static const Color outline = Color(0xFF94A3B8);
  static const Color outlineVariant = Color(0xFFE2E8F0);

  /// Tonal containers — the M3 way to tint a surface without a gradient.
  static const Color primaryContainer = Color(0xFFCCFBF1);
  static const Color onPrimaryContainer = Color(0xFF042F2E);
  static const Color secondaryContainer = Color(0xFFCFFAFE);
  static const Color onSecondaryContainer = Color(0xFF083344);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color onErrorContainer = Color(0xFF7F1D1D);

  /// M3 motion. `standard` is the workhorse easing; `emphasized` is for
  /// entrances and anything the user is meant to notice.
  static const Duration motionFast = Duration(milliseconds: 150);
  static const Duration motionMedium = Duration(milliseconds: 250);
  static const Duration motionSlow = Duration(milliseconds: 400);
  static const Curve motionStandard = Cubic(0.2, 0.0, 0.0, 1.0);
  static const Curve motionEmphasized = Cubic(0.05, 0.7, 0.1, 1.0);
}
