# sanpya_app — Flutter mobile client

Student-only Flutter app in `sanpya_app/`, talking to the same Laravel API the web app uses.
Splash → login/register → bottom nav (courses / dashboard / my-courses / profile) → course detail →
lesson → exam → exam result. No instructor/admin surface.

## Architecture

- **Language:** bilingual `my`/`en` via `core/language_service.dart` — `tr('key', args:)` plus
  `LanguageService().currentLanguage` (a `ValueNotifier`). All user-facing strings must go through
  `tr()`, including empty/error states.
- **Theme:** `core/theme.dart` — a **light Material 3** theme, built with Flutter 3.38's `*ThemeData`
  classes (`AppBarThemeData`, `InputDecorationThemeData`, …). The scheme comes from
  `ColorScheme.fromSeed(tealDeep)` plus brand overrides, so the real M3 tonal roles
  (`surfaceContainer*`, `outlineVariant`, `onSurfaceVariant`) exist. Type is
  `Typography.material2021` re-dressed in Poppins; buttons are stadium/pill. Palette, the M3 shape
  scale (`radiusXs`…`radiusXl`), `minTouchTarget`, surface-container/outline roles and motion curves
  live in `core/constants.dart`, alongside `AppConstants.formatPrice()` (MMK, `Ks`).
  **`primary` is `tealDeep` (#0F766E, 5.47:1 on white) — `primaryTeal` (#0D9488) is only 3.74:1 and is
  decorative only. `onSecondary` is dark, because white on cyan is ~2:1.** Headings must not carry
  negative letter-spacing (it collides Myanmar stacked diacritics). `pageTransitionsTheme` is
  deliberately not overridden — Flutter 3.38 already defaults to the M3 predictive-back transition.
- **Design system** (`lib/widgets/`): `glass_bottom_nav.dart` (`GlassBottomNav` + `NavDestination`),
  `state_views.dart` (`LoadingView` / `EmptyView` / `ErrorView`), `gradient_button.dart`,
  `brand_mark.dart`, `glass_card.dart` (opaque surface + 2-layer shadow — no `BackdropFilter`),
  `gradient_header.dart` (soft teal tint, real back button). Use these rather than hand-rolled
  `Container` + `BoxDecoration`.
- **Networking:** `services/api_service.dart` (Bearer Sanctum token; throws `ApiException(message,
  {statusCode})` from `_handleResponse`) + `services/auth_service.dart` (SharedPreferences).
- **`baseUrl`** is `String.fromEnvironment('API_BASE_URL', defaultValue: 'https://sanpyalearning.com/api')`
  — production by default, overridable with `flutter run --dart-define=API_BASE_URL=http://…/api`.

## ✅ Static analysis WORKS here — use `.workbuddy-ai/dart-analyze.py`

The Flutter/Dart CLI itself is unusable, but the **real analyzer can still be run**. Do not fall back
to guessing.

**Root cause:** Dart's `Process.start` captures output through **Windows named pipes**, and the sandbox
blocks named-pipe creation — so *anything Dart spawns* dies with
`CreateFile failed 231 (All pipe instances are busy)`. That is why `flutter`, `flutter pub get` and
`dart analyze` (which spawns `dartaotruntime.exe`) all fail, while `dart format` works (it is
in-process). Bash and Python are unaffected because they use anonymous pipes. Disabling the sandbox
does not help. (`D:\flutter\flutter_windows_3.38.9-stable` is also a release zip with no git metadata,
so its tool tries to rebuild itself; the real checkout is `C:\flutter\src\flutter`.)

**The workaround:** launch the analysis server from Python and speak LSP to it over stdio.

```bash
cd sanpya_app
python ../.workbuddy-ai/dart-analyze.py .                    # errors + warnings, exit 1 on error
DART_ANALYZE_ALL=1 python ../.workbuddy-ai/dart-analyze.py . # include infos/hints
```

Traps that cost real time — don't rediscover them:
- The server defaults to **Dart's own protocol**; without `--protocol=lsp` it silently ignores every
  message and reports "0 files analyzed".
- Pass `--dart-sdk=<sdk>` and `--packages=<project>/.dart_tool/package_config.json`.
- Wait for **`$/analyzerStatus` → `isAnalyzing == false`**. A fixed quiet period exits early and
  under-reports (11 of 33 files).
- **Clean files are never published at all**, so "only N files reported" means the rest are clean.
  Confirmed with a probe file containing a deliberate undefined type.

Other useful checks:
- `dart format --output=none lib/ test/` — in-process parse check. **Always pass `--output=none`**;
  this repo is not format-clean and the default would rewrite ~28 files into an unrelated diff.
- Grep the SDK source to confirm API names: `.../flutter/lib/src/material/theme_data.dart` for
  `ThemeData` property types, `.../material/page_transitions_theme.dart` for transition builders.
- `flutter test` still **cannot** be run here — the test suite is written but the user must execute it.

## Flutter 3.38 renames that bite

- `ThemeData` now wants **`InputDecorationThemeData`** (not `InputDecorationTheme`) and
  **`AppBarThemeData`** (not `AppBarTheme` — that is the `InheritedTheme` wrapper and is *not*
  assignable). `CardThemeData`, `DialogThemeData`, `TabBarThemeData` follow the same pattern.
- `Color.withOpacity` is deprecated → use `withValues(alpha:)`.
- `WillPopScope` still exists (deprecated) so it compiles; `exam_screen.dart` still uses it.

## Light-theme gotcha

The palette is light, so **never assume a dark background**: `Colors.white` text on a near-white surface
is invisible, `Colors.white.withOpacity(0.1)` fills vanish, and black blur shadows muddy the card. Use
`AppConstants.textPrimary` for headings, `subtleFill` for progress tracks, `strongBorder` for hairlines,
and `cardShadow` / `navShadow` for elevation. This class of bug is invisible to the parser — grep for
`Colors.white` after any theme work.

## Known gaps

- `CourseDetailScreen._requestEnrollment()` is a **simulation** — spinner, 1 s wait, snackbar, no API
  call. There is no enroll endpoint in `routes/api.php`; the web equivalent is a real enrollment flow.
- `pubspec.yaml` carries an uncommitted `http_parser: ^4.0.2` entry (the lock file already resolves it
  at 4.1.2).
