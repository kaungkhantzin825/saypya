import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants.dart';

/// Material 3 theme.
///
/// The app is a single light theme. `darkTheme` deliberately returns the same
/// ThemeData: the palette was designed light-first and the OS being in dark
/// mode must not flip the app into surfaces it has no colours for.
///
/// Everything here follows Google's Material 3 guidance:
///  * the colour scheme is **generated from a seed** with `ColorScheme.fromSeed`
///    and then pinned to the brand teal, so the tonal roles
///    (`surfaceContainer*`, `outlineVariant`, `onSurfaceVariant` …) are the
///    real M3 roles rather than hand-picked greys;
///  * type comes from `Typography.material2021` (the M3 scale) re-dressed in
///    Poppins, so sizes/line-heights/letter-spacing are the spec values;
///  * shapes come from the M3 shape scale in [AppConstants];
///  * buttons are pills (M3's `StadiumBorder`) and every interactive control
///    gets a >=48dp touch target.
class AppTheme {
  /// The brand seed. `tealDeep` (#0F766E) is used rather than the lighter
  /// `primaryTeal` because white text on it measures ~5.5:1 — above the 4.5:1
  /// WCAG AA floor. `primaryTeal` (#0D9488) only reaches ~3.7:1, so it stays a
  /// decorative/accent colour for gradients.
  static ColorScheme get _scheme {
    return ColorScheme.fromSeed(
      seedColor: AppConstants.tealDeep,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppConstants.tealDeep,
      onPrimary: Colors.white,
      primaryContainer: AppConstants.primaryContainer,
      onPrimaryContainer: AppConstants.onPrimaryContainer,
      // Cyan is far too light to carry white text (~2:1); the M3 pair keeps
      // `onSecondary` dark so a tonal cyan chip stays legible.
      secondary: AppConstants.secondaryCyan,
      onSecondary: AppConstants.onSecondaryContainer,
      secondaryContainer: AppConstants.secondaryContainer,
      onSecondaryContainer: AppConstants.onSecondaryContainer,
      tertiary: AppConstants.accentGold,
      onTertiary: const Color(0xFF3B2400),
      error: AppConstants.accentRed,
      onError: Colors.white,
      errorContainer: AppConstants.errorContainer,
      onErrorContainer: AppConstants.onErrorContainer,
      surface: AppConstants.cardDark,
      onSurface: AppConstants.textPrimary,
      onSurfaceVariant: AppConstants.textSecondary,
      surfaceContainerLowest: AppConstants.surfaceContainerLowest,
      surfaceContainerLow: AppConstants.surfaceContainerLow,
      surfaceContainer: AppConstants.surfaceContainer,
      surfaceContainerHigh: AppConstants.surfaceContainerHigh,
      surfaceContainerHighest: AppConstants.surfaceContainerHighest,
      outline: AppConstants.outline,
      outlineVariant: AppConstants.outlineVariant,
    );
  }

  /// The M3 type scale in Poppins.
  ///
  /// `Typography.material2021()` supplies the spec metrics; `poppinsTextTheme`
  /// swaps the family without touching them. Sizes are then nudged for this
  /// app's dense list layouts (body sits at 15/14/12 rather than 16/14/12).
  static TextTheme _textTheme(ColorScheme scheme) {
    final m3 = Typography.material2021(colorScheme: scheme).black;

    return GoogleFonts.poppinsTextTheme(m3)
        .apply(
          bodyColor: AppConstants.textPrimary,
          displayColor: AppConstants.textPrimary,
        )
        .copyWith(
          headlineLarge: GoogleFonts.poppins(
            fontSize: 30,
            height: 1.25,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
            color: AppConstants.textPrimary,
          ),
          headlineMedium: GoogleFonts.poppins(
            fontSize: 26,
            height: 1.28,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
            color: AppConstants.textPrimary,
          ),
          headlineSmall: GoogleFonts.poppins(
            fontSize: 23,
            height: 1.3,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
            color: AppConstants.textPrimary,
          ),
          titleLarge: GoogleFonts.poppins(
            fontSize: 21,
            height: 1.3,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
            color: AppConstants.textPrimary,
          ),
          titleMedium: GoogleFonts.poppins(
            fontSize: 16,
            height: 1.4,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
            color: AppConstants.textPrimary,
          ),
          titleSmall: GoogleFonts.poppins(
            fontSize: 14,
            height: 1.4,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
            color: AppConstants.textPrimary,
          ),
          bodyLarge: GoogleFonts.poppins(
            fontSize: 15,
            height: 1.5,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.15,
            color: AppConstants.textPrimary,
          ),
          bodyMedium: GoogleFonts.poppins(
            fontSize: 14,
            height: 1.45,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.15,
            color: AppConstants.textSecondary,
          ),
          bodySmall: GoogleFonts.poppins(
            fontSize: 12,
            height: 1.4,
            fontWeight: FontWeight.w400,
            letterSpacing: 0.2,
            color: AppConstants.textSecondary,
          ),
          labelLarge: GoogleFonts.poppins(
            fontSize: 14,
            height: 1.35,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
            color: AppConstants.textPrimary,
          ),
          labelMedium: GoogleFonts.poppins(
            fontSize: 12,
            height: 1.35,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            color: AppConstants.textSecondary,
          ),
          labelSmall: GoogleFonts.poppins(
            fontSize: 11,
            height: 1.35,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            color: AppConstants.textSecondary,
          ),
        );
  }

  /// M3 pill shape for buttons.
  static const StadiumBorder _pill = StadiumBorder();

  static ThemeData get lightTheme {
    final scheme = _scheme;
    final textTheme = _textTheme(scheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppConstants.bgDark,
      primaryColor: AppConstants.tealDeep,
      visualDensity: VisualDensity.standard,

      // `pageTransitionsTheme` is deliberately NOT overridden. Flutter 3.38's
      // defaults are already the Material 3 answers — Android gets
      // `PredictiveBackPageTransitionsBuilder` (the predictive-back gesture)
      // and iOS/macOS keep the native Cupertino slide. Setting the map by hand
      // would replace those with something worse.

      appBarTheme: AppBarThemeData(
        backgroundColor: AppConstants.bgDark,
        foregroundColor: AppConstants.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: AppConstants.textPrimary, size: 22),
      ),

      cardTheme: CardThemeData(
        color: AppConstants.cardDark,
        surfaceTintColor: Colors.transparent,
        shadowColor: const Color(0x140F172A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
          side: const BorderSide(color: AppConstants.outlineVariant),
        ),
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
      ),

      // Flutter 3.38 renamed these for the ThemeData properties:
      // `InputDecorationTheme` -> `InputDecorationThemeData`, and
      // `AppBarTheme` -> `AppBarThemeData` (`AppBarTheme` is now the
      // InheritedTheme wrapper and is NOT assignable here).
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppConstants.surfaceContainerLow,
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppConstants.textSecondary),
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppConstants.textSecondary),
        floatingLabelStyle: textTheme.labelMedium?.copyWith(
          color: AppConstants.tealDeep,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: AppConstants.textSecondary,
        suffixIconColor: AppConstants.textSecondary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: const BorderSide(color: AppConstants.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: const BorderSide(color: AppConstants.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: const BorderSide(color: AppConstants.tealDeep, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: const BorderSide(color: AppConstants.accentRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: const BorderSide(color: AppConstants.accentRed, width: 2),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppConstants.tealDeep,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppConstants.surfaceContainerHigh,
          disabledForegroundColor: AppConstants.textSecondary,
          elevation: 0,
          minimumSize: const Size(64, AppConstants.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: _pill,
          textStyle: textTheme.labelLarge,
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.tealDeep,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppConstants.surfaceContainerHigh,
          disabledForegroundColor: AppConstants.textSecondary,
          elevation: 0,
          minimumSize: const Size(64, AppConstants.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: _pill,
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppConstants.tealDeep,
          side: const BorderSide(color: AppConstants.outline),
          minimumSize: const Size(64, AppConstants.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: _pill,
          textStyle: textTheme.labelLarge,
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppConstants.tealDeep,
          minimumSize: const Size(48, AppConstants.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: _pill,
          textStyle: textTheme.labelLarge,
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppConstants.textPrimary,
          minimumSize: const Size(AppConstants.minTouchTarget, AppConstants.minTouchTarget),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppConstants.tealDeep,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        ),
      ),

      // The Material 3 bottom navigation bar (kept themed even though the app
      // draws its own floating pill bar, so any future NavigationBar matches).
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppConstants.cardDark,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppConstants.primaryContainer,
        elevation: 0,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            color: selected ? AppConstants.tealDeep : AppConstants.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? AppConstants.tealDeep : AppConstants.textSecondary,
          );
        }),
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            ),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelMedium),
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppConstants.surfaceContainer,
        selectedColor: AppConstants.primaryContainer,
        surfaceTintColor: Colors.transparent,
        side: const BorderSide(color: AppConstants.outlineVariant),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        // M3 chips use the small radius, not a full pill.
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        ),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: AppConstants.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: AppConstants.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? Colors.white : null),
        trackColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? AppConstants.tealDeep : null),
        trackOutlineColor: const WidgetStatePropertyAll(AppConstants.outline),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? AppConstants.tealDeep : null),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusXs),
        ),
        side: const BorderSide(color: AppConstants.outline, width: 1.6),
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected) ? AppConstants.tealDeep : null),
      ),

      sliderTheme: const SliderThemeData(
        activeTrackColor: AppConstants.tealDeep,
        thumbColor: AppConstants.tealDeep,
        inactiveTrackColor: AppConstants.surfaceContainerHigh,
      ),

      tabBarTheme: TabBarThemeData(
        labelColor: AppConstants.tealDeep,
        unselectedLabelColor: AppConstants.textSecondary,
        indicatorColor: AppConstants.tealDeep,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: AppConstants.outlineVariant,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppConstants.cardDark,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        ),
        titleTextStyle: textTheme.titleMedium?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: textTheme.bodyMedium,
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppConstants.cardDark,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: AppConstants.outlineVariant,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppConstants.radiusXl),
          ),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF1E293B),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        actionTextColor: const Color(0xFF5EEAD4),
        behavior: SnackBarBehavior.floating,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        ),
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: Colors.white),
        waitDuration: const Duration(milliseconds: 400),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: AppConstants.cardDark,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        ),
        textStyle: textTheme.bodyMedium?.copyWith(color: AppConstants.textPrimary),
      ),

      dividerTheme: const DividerThemeData(
        color: AppConstants.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppConstants.tealDeep,
        linearTrackColor: AppConstants.surfaceContainerHigh,
        circularTrackColor: AppConstants.surfaceContainerHigh,
      ),

      listTileTheme: ListTileThemeData(
        iconColor: AppConstants.textSecondary,
        textColor: AppConstants.textPrimary,
        minVerticalPadding: 12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        ),
        titleTextStyle: textTheme.titleSmall,
        subtitleTextStyle: textTheme.bodySmall,
      ),

      splashFactory: InkSparkle.splashFactory,
    );
  }

  static ThemeData get darkTheme => lightTheme;
}
