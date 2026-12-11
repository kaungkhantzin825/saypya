# Android Build & Icon Fix

## Issues Fixed

### 1. Network Connection Error
**Problem**: App couldn't connect to `sanpyalearning.com` - "Failed host lookup" error

**Solutions Applied**:
- ✅ Added `INTERNET` permission to AndroidManifest.xml
- ✅ Added `ACCESS_NETWORK_STATE` permission
- ✅ Set `usesCleartextTraffic="true"` for HTTPS/HTTP support
- ✅ Created `network_security_config.xml` for domain-specific settings
- ✅ Set `minSdk = 21` for modern network support

### 2. App Icon Change
**Problem**: App was showing default Flutter icon instead of Sanpya Learning logo

**Solution Applied**:
- ✅ Added `flutter_launcher_icons` package
- ✅ Generated all icon sizes automatically from `assets/images/sanpya_logo.png`
- ✅ Created adaptive icons with teal background color (#0D9488)
- ✅ Updated app name to "Sanpya Learning" in AndroidManifest.xml

## Files Modified

### 1. `android/app/src/main/AndroidManifest.xml`
```xml
<!-- Added permissions -->
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />

<!-- Updated application tag -->
<application
    android:label="Sanpya Learning"
    android:usesCleartextTraffic="true"
    android:networkSecurityConfig="@xml/network_security_config">
```

### 2. `android/app/src/main/res/xml/network_security_config.xml` (NEW)
- Allows cleartext traffic for sanpyalearning.com
- Trusts system and user certificates

### 3. `android/app/build.gradle.kts`
```kotlin
minSdk = 21  // Changed from flutter.minSdkVersion
```

### 4. `pubspec.yaml`
- Added `flutter_launcher_icons: ^0.13.1` to dev_dependencies
- Configured icon generation with Sanpya logo

## Generated Icon Files

The following icon files were automatically generated in all required sizes:
- `mipmap-mdpi/ic_launcher.png` (48x48)
- `mipmap-hdpi/ic_launcher.png` (72x72)
- `mipmap-xhdpi/ic_launcher.png` (96x96)
- `mipmap-xxhdpi/ic_launcher.png` (144x144)
- `mipmap-xxxhdpi/ic_launcher.png` (192x192)
- Adaptive icons for Android 8.0+ (API 26+)

## How to Build APK

```bash
# Clean previous builds
flutter clean

# Get dependencies
flutter pub get

# Build release APK
flutter build apk --release

# Or build app bundle (recommended for Play Store)
flutter build appbundle --release
```

## What to Test After Installation

1. ✅ App icon shows Sanpya Learning logo (not Flutter icon)
2. ✅ App name shows "Sanpya Learning" 
3. ✅ App can connect to sanpyalearning.com API
4. ✅ Courses load successfully
5. ✅ Images load from CDN
6. ✅ Login/registration works
7. ✅ Prices show in MMK format (e.g., "180,000 Ks")

## Troubleshooting

If you still see connection errors:
1. Check your internet connection
2. Verify the domain `sanpyalearning.com` is accessible
3. Check if your backend server is running
4. Try pinging the domain from the device

If icon doesn't update:
1. Uninstall the old app completely
2. Rebuild: `flutter clean && flutter build apk --release`
3. Install the new APK
