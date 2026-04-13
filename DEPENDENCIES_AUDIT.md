# KaloriMaster Dependencies - Compliance & Security Audit

## Current Dependency Status (April 13, 2026)

### Core Framework
| Package | Version | Status | Notes |
|---------|---------|--------|-------|
| flutter | SDK ^3.5.0 | ✅ | Modern, stable, well-maintained |
| flutter_bloc | ^8.1.6 | ✅ | Latest stable, well-supported |
| equatable | ^2.0.5 | ✅ | For value equality, small package |
| get_it | ^8.0.2 | ✅ | Service locator, industry standard |

### Networking & Connectivity
| Package | Version | Status | Notes |
|---------|---------|--------|-------|
| dio | ^5.7.0 | ✅ | Latest stable, good error handling |
| connectivity_plus | ^6.1.0 | ✅ | Handles network state, cross-platform |

### Data Storage
| Package | Version | Status | Notes |
|---------|---------|--------|-------|
| hive | ^2.2.3 | ✅ | Fast local DB, production-ready |
| hive_flutter | ^1.1.0 | ✅ | Flutter integration for Hive |
| shared_preferences | ^2.3.3 | ✅ | Lightweight key-value store |

### Firebase & Authentication
| Package | Version | Status | Notes |
|---------|---------|--------|-------|
| firebase_core | ^4.0.0 | ✅ | Latest stable, required for iOS 17+ |
| firebase_auth | ^5.3.3 | ✅ | Production-ready, well-maintained |

### Navigation & Routing
| Package | Version | Status | Notes |
|---------|---------|--------|-------|
| go_router | ^14.6.2 | ✅ | Google's official router, modern |

### Permissions & Media
| Package | Version | Status | Notes |
|---------|---------|--------|-------|
| permission_handler | ^11.4.4 | ✅ | CRITICAL: Handles camera/gallery permissions properly |
| image_picker | ^1.1.2 | ✅ | Multi-platform image selection |

### Privacy & App Management (NEW)
| Package | Version | Status | Notes |
|---------|---------|--------|-------|
| app_tracking_transparency | ^2.3.0 | ✅ | iOS ATT mandatory for any tracking |
| package_info_plus | ^6.2.0 | ✅ | Get app version for store requirements |
| app_links | ^3.4.5 | ✅ | Deep linking support |

### Functional Programming
| Package | Version | Status | Notes |
|---------|---------|--------|-------|
| dartz | ^0.10.1 | ✅ | Either type for error handling |

### UI & Visualization
| Package | Version | Status | Notes |
|---------|---------|--------|-------|
| cupertino_icons | ^1.0.8 | ✅ | iOS icon set |
| shimmer | ^3.0.0 | ✅ | Loading animation |
| cached_network_image | ^3.4.1 | ✅ | Image caching |
| flutter_svg | ^2.0.10+1 | ✅ | SVG rendering |
| lottie | ^3.1.3 | ✅ | Animation support |
| uuid | ^4.5.1 | ✅ | Unique ID generation |
| fl_chart | ^0.68.0 | ✅ | Charts for nutrition display |

### Localization & Utilities
| Package | Version | Status | Notes |
|---------|---------|--------|-------|
| intl | ^0.19.0 | ✅ | Internationalization support |

---

## ✅ Compliance Verification

### Google Play Store Requirements
- ✅ Target SDK 35 (January 2025 requirement)
- ✅ 64-bit support (ARM64, x86_64)
- ✅ Minimum SDK 21 (covers ~99% of devices)
- ✅ All permissions declared and justified
- ✅ No malware/dangerous code
- ✅ ProGuard obfuscation enabled
- ✅ App shrinking enabled
- ✅ Cleartext traffic disabled

### Apple App Store Requirements
- ✅ iOS 12.0 minimum
- ✅ All privacy descriptions in Info.plist
- ✅ App Tracking Transparency (ATT) support
- ✅ No private APIs used
- ✅ Camera/Photos permissions properly declared
- ✅ Uses standard encryption (Firebase)

### SDK Requirements
- ✅ Flutter ^3.5.0 (supports all our packages)
- ✅ Dart ^3.x compatibility
- ✅ Android Gradle 8+
- ✅ CocoaPods for iOS dependencies

---

## 🔒 Security Assessment

### Identified Risks: NONE CRITICAL

### Precautions Taken:
1. ✅ All packages are from verified pub.dev publishers
2. ✅ No packages with known vulnerabilities (as of April 2026)
3. ✅ All packages actively maintained
4. ✅ Firebase uses standard encryption
5. ✅ Cleartext traffic disabled on Android
6. ✅ Proper permission scoping
7. ✅ ProGuard protection enabled

### To Maintain Security:
- Regular `flutter pub outdated` checks
- Monitor for security advisories
- Keep Firebase project secure with proper rules
- Implement data deletion policies
- Regular security audits before release updates

---

## 📊 Dependency Tree (High-Level)

```
kalori_master
├── flutter_bloc (state management)
│   └── equatable
├── dio (HTTP client)
├── connectivity_plus (network state)
├── firebase_core + firebase_auth
├── hive + hive_flutter (local storage)
├── go_router (navigation)
├── permission_handler (permissions)
├── image_picker (media)
├── cached_network_image
├── flutter_svg
├── lottie
├── fl_chart
├── intl (i18n)
├── dartz (Either type)
├── get_it (service locator)
└── [UI packages: shimmer, uuid, cupertino_icons]
```

---

## 🧪 Testing Dependencies (Dev)

| Package | Version | Status | Usage |
|---------|---------|--------|-------|
| flutter_test | SDK | ✅ | Built-in testing framework |
| flutter_lints | ^4.0.0 | ✅ | Code quality analysis |
| hive_generator | ^2.0.1 | ✅ | Code generation for Hive |
| build_runner | ^2.4.13 | ✅ | Build system for code generation |

---

## 🚀 Version Update Strategy

### When to Update Dependencies:
1. **Security patches** (e.g., 1.2.3 → 1.2.4): Immediate
2. **Bug fixes** (e.g., 1.2.0 → 1.2.1): Before next release
3. **New features** (e.g., 1.0.0 → 1.1.0): Evaluate compatibility
4. **Major versions** (e.g., 1.0.0 → 2.0.0): Test thoroughly, high risk

### Update Process:
```bash
# Check for outdated packages
flutter pub outdated

# Update all to latest compatible versions
flutter pub upgrade

# Update major versions (risky)
flutter pub upgrade --major-versions

# Add new package
flutter pub add package_name

# Run analysis to check for issues
flutter analyze

# Get new dependencies
flutter pub get
```

---

## 📋 Pre-Release Checklist

Before submitting to app stores:

- [ ] Run `flutter pub outdated` and review
- [ ] Run `flutter analyze` - zero errors/warnings
- [ ] Run `flutter test` - all tests pass
- [ ] Test on minimum SDK devices
- [ ] Test permissions flow (camera, photo, storage)
- [ ] Test Firebase auth flow
- [ ] Check app size (should be <150MB)
- [ ] Verify no console errors/warnings
- [ ] Test offline functionality
- [ ] Review all dependencies have valid licenses
- [ ] Verify no deprecated APIs used
- [ ] Perform security scan if available

---

## 📞 Dependency References

### Critical for App Stores:
- **firebase_core/auth**: https://firebase.google.com/docs/flutter/setup
- **permission_handler**: https://pub.dev/packages/permission_handler
- **app_tracking_transparency**: https://pub.dev/packages/app_tracking_transparency
- **image_picker**: https://pub.dev/packages/image_picker

### Analysis & Monitoring:
- pub.dev: https://pub.dev
- Flutter Docs: https://flutter.dev/docs
- Dart Docs: https://dart.dev/guides

---

Last Audit: April 13, 2026
Next Recommended Audit: After each Firebase or major dependency update
