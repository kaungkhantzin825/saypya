# Currency Change: USD to MMK (Myanmar Kyat)

## Summary
Changed app currency display from USD ($) to MMK (Myanmar Kyat) format across all price displays.

## Changes Made

### 1. Added Currency Formatting Helper
**File**: `lib/core/constants.dart`
- Added `intl` package import for number formatting
- Created `formatPrice()` static method that formats prices with thousand separators and "Ks" suffix
- Format example: `180000.00` → `180,000 Ks`

### 2. Updated Course Card Widget
**File**: `lib/widgets/course_card.dart`
- Replaced `$${course.currentPrice.toStringAsFixed(2)}` with `AppConstants.formatPrice(course.currentPrice)`
- Replaced `$${course.price.toStringAsFixed(2)}` with `AppConstants.formatPrice(course.price)` (for discount original price)
- FREE courses still display "FREE" text

### 3. Updated Course Detail Screen
**File**: `lib/screens/course_detail_screen.dart`
- Replaced `$${_course!.currentPrice.toStringAsFixed(2)}` with `AppConstants.formatPrice(_course!.currentPrice)`
- Replaced `$${_course!.price.toStringAsFixed(2)}` with `AppConstants.formatPrice(_course!.price)` (for discount original price)
- FREE courses still display "FREE" text

### 4. Added Package Dependency
**File**: `pubspec.yaml`
- Added `intl: ^0.19.0` package for number formatting with thousand separators

## Examples

### Before:
- `$180000.00`
- `$50000.00`
- `$25.99`

### After:
- `180,000 Ks`
- `50,000 Ks`
- `26 Ks`

## Notes
- "Ks" is the common shorthand for Myanmar Kyat (similar to $ for USD)
- Thousand separators are added for better readability
- Decimal places are automatically handled (whole numbers show no decimals)
- FREE courses continue to display "FREE" instead of "0 Ks"

## Installation
Run `flutter pub get` to install the new `intl` dependency (already completed).
