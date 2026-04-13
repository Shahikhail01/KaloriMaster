# 📝 TODO Checklist - Things To Do

**Last Updated:** April 13, 2026  
**Status:** Validation sweep completed; release blockers narrowed

---

## 🎯 Tier 1: CRITICAL (Must Complete Before Submission)

### Security & Signing (Week 1)
- [ ] **Fix Local Flutter SDK Path for Test Execution**
  - Status: ⚠️ BLOCKED
  - Priority: 🔴 CRITICAL
  - Time: ~20 minutes
  - Steps:
    1. Verify Flutter SDK path in environment variables
    2. Ensure path with spaces is quoted/escaped correctly for native asset hooks
    3. Run `flutter doctor -v`
    4. Re-run `flutter test` and confirm success
  - File: Environment/toolchain config (machine-level)
  - Reference: Recent validation log in memory-bank

- [ ] **Generate Android Keystore**
  - Status: ⚠️ BLOCKED
  - Priority: 🔴 CRITICAL
  - Time: ~30 minutes
  - Steps:
    1. Run `keytool` command to generate keystore
    2. Store securely (NEVER commit to git)
    3. Create `android/key.properties` with credentials
    4. Update `build.gradle` with signing config
    5. Verify signing works locally
  - File: `android/key.properties` (new)
  - Reference: [STORE_SUBMISSION_GUIDE.md](../STORE_SUBMISSION_GUIDE.md#2-android-signing-critical)

- [ ] **Setup iOS Signing Certificates**
  - Status: ⚠️ BLOCKED
  - Priority: 🔴 CRITICAL
  - Time: ~1 hour
  - Steps:
    1. Register in Apple Developer program ($99/year)
    2. Create App ID (Bundle ID: com.kalorimaster.kalori_master)
    3. Generate signing certificate
    4. Create provisioning profiles (development + distribution)
    5. Configure in Xcode
  - Files: Certificate + Provisioning profiles (manual)
  - Reference: Apple Developer Portal

- [ ] **Firebase Project Setup (Both Platforms)**
  - Status: ⚠️ BLOCKED
  - Priority: 🔴 CRITICAL
  - Time: ~45 minutes
  - Steps:
    1. Go to Firebase Console
    2. Create project "kalori-master"
    3. Add iOS app (Bundle ID: com.kalorimaster.kalori_master)
    4. Download `GoogleService-Info.plist`
    5. Add Android app (Package: com.kalorimaster.kalori_master)
    6. Download `google-services.json`
    7. Place in correct project directories
    8. Enable Auth methods (Email/Password)
    9. Configure Firestore Rules
  - Files: 
    - `ios/Runner/GoogleService-Info.plist`
    - `android/app/google-services.json`
  - Reference: [Firebase Docs](https://firebase.google.com/docs/flutter/setup)

---

### UI Implementation (Week 1-2)

- [ ] **Create User Profile Setup Page**
  - Status: 15% - Form design ready
  - Priority: 🔴 CRITICAL
  - Time: ~3 hours
  - File: `lib/features/user_profile/presentation/pages/user_profile_setup_page.dart`
  - Components Needed:
    - [ ] Form with name, age, gender fields
    - [ ] Weight/height input
    - [ ] Activity level selector
    - [ ] Goal selector (lose/maintain/gain)
    - [ ] TDEE display calculation
    - [ ] Save profile button
    - [ ] Form validation
  - Uses: `UserProfileCubit` (ready), `UserProfile` entity (ready)
  - Testing: Should emit ProfileSaved state when complete

- [ ] **Create Enhanced Home Page**
  - Status: 20% - UI structure ready
  - Priority: 🔴 CRITICAL
  - Time: ~4 hours
  - File: `lib/features/home/presentation/pages/enhanced_home_page.dart`
  - Components Needed:
    - [ ] Daily progress ring (calories consumed vs goal)
    - [ ] Macro breakdown chart (protein, carbs, fat)
    - [ ] Meal log list
    - [ ] Add meal button/FAB
    - [ ] Navigation to scanner
    - [ ] Nutrition summary cards
    - [ ] Quick stats display
  - Uses: `MenuDisplayCubit` (ready), `MealLogCubit` (ready)
  - Widgets: fl_chart ring, ListView for meals, Cards for stats
  - Testing: Should display meal log data correctly

- [ ] **Create Scan History Page**
  - Status: 10% - List design ready
  - Priority: 🔴 CRITICAL
  - Time: ~2.5 hours
  - File: `lib/features/scan_history/presentation/pages/scan_history_page.dart`
  - Components Needed:
    - [ ] Scan list with date headers
    - [ ] Restaurant name display
    - [ ] Date/time of scan
    - [ ] Item thumbnail
    - [ ] Tap to view detail
    - [ ] Filter options (date range, restaurant)
    - [ ] Search functionality
    - [ ] Empty state
  - Uses: `ScanHistoryCubit` (ready)
  - Widgets: ListView, ListTile, DatePicker for filtering
  - Testing: Should load and display scan history correctly

- [ ] **Enhance Menu Item Detail Card**
  - Status: 5% - Designed
  - Priority: 🔴 CRITICAL
  - Time: ~2 hours
  - File: `lib/features/menu_display/presentation/pages/menu_item_detail_page.dart`
  - Changes Needed:
    - [ ] Add sugar display
    - [ ] Add sodium display
    - [ ] Add saturated fat display
    - [ ] Add allergen flags
    - [ ] Add health score indicator
    - [ ] Add nutrition breakdown chart
    - [ ] Add ingredient list
    - [ ] Improve visual layout
  - Uses: Enhanced `NutritionInfo` model (ready)
  - Testing: Should display all new fields correctly

---

### Privacy & Compliance (Week 2)

- [ ] **Create & Host Privacy Policy**
  - Status: ⚠️ NOT STARTED
  - Priority: 🔴 CRITICAL
  - Time: ~1 hour
  - Steps:
    1. Write privacy policy (use template)
    2. Host on domain (e.g., app.kalorimaster.com/privacy)
    3. Include all required sections:
       - What data collected (Firebase auth, scans, profiles)
       - How data used (nutrition tracking, personalization)
       - Data storage (Hive local, Firebase)
       - Data deletion policy
       - User rights
       - Contact email
    4. Get legal review (optional but recommended)
    5. Save URL for store listings
  - File: Privacy policy document (external)
  - Reference: GDPR, CCPA compliance guidelines

- [ ] **Create Terms of Service**
  - Status: ⚠️  NOT STARTED
  - Priority: 🟡 HIGH
  - Time: ~45 minutes
  - Sections Needed:
    - User responsibilities
    - Limitation of liability
    - Dispute resolution
    - Changes to terms
  - File: Terms of Service document (external)

---

## 🎯 Tier 2: HIGH PRIORITY (Before Store Launch)

### Store Metadata (Week 2-3)

- [ ] **Google Play Store Listing**
  - Status: ⚠️ NOT STARTED
  - Priority: 🟡 HIGH
  - Time: ~2 hours
  - Required Info:
    - [ ] App Title: "Kalori Master" (max 50 chars)
    - [ ] Short Description (max 80 chars)
    - [ ] Full Description (max 4000 chars)
    - [ ] Privacy Policy Link
    - [ ] Support Email
    - [ ] Category: Health & Fitness
    - [ ] Content Rating Questionnaire
    - [ ] Target Audience (Teens, Adults)
  - Reference: [Google Play Policies](https://play.google.com/about/developer-content-policy/)

- [ ] **App Store (iOS) Listing**
  - Status: ⚠️ NOT STARTED
  - Priority: 🟡 HIGH
  - Time: ~2 hours
  - Required Info:
    - [ ] App Name: "Kalori Master" (max 30 chars)
    - [ ] Subtitle: "Track Your Calories" (max 30 chars)
    - [ ] Description (max 4000 chars)
    - [ ] Keywords (100 chars)
    - [ ] Privacy Policy Link
    - [ ] Support URL
    - [ ] Category: Health & Fitness
    - [ ] Content Rating

- [ ] **App Icons & Graphics (All Sizes)**
  - Status: ⚠️ NOT STARTED
  - Priority: 🟡 HIGH
  - Time: ~2-3 hours
  - Required:
    - [ ] Primary Icon (512x512 base)
    - [ ] Google Play Icon variations:
      - [ ] 192x192 (mdpi)
      - [ ] 288x288 (hdpi)
      - [ ] 432x432 (xhdpi)
      - [ ] 576x576 (xxhdpi)
      - [ ] 864x864 (xxxhdpi)
    - [ ] iOS Icon (1024x1024)
    - [ ] Feature Image (Google Play: 1024x500)
    - [ ] Splash Screen (1080x1920)
  - Design Tips:
    - Simple, recognizable design
    - Works at small sizes
    - Shows app purpose
    - Consistent branding
  - Tools: Figma, Adobe XD, or online tools

- [ ] **Screenshots (Platform-Specific)**
  - Status: ⚠️ NOT STARTED
  - Priority: 🟡 HIGH
  - Time: ~1-2 hours per platform
  - Google Play (min 2, max 8):
    - [ ] Scan functionality
    - [ ] Results display
    - [ ] Profile setup
    - [ ] History view
    - [ ] Detail view
    - All: 1080x1920 (portrait) or 1920x1080 (landscape)
  - App Store (min 2-5 per device):
    - [ ] Same content
    - Need for different devices (iPhone 6.7", 5.5", 5.8")
    - All: Device-specific resolution

---

### Testing & QA (Week 3-4)

- [ ] **Unit Tests for Cubits**
  - Status: ⚠️ NOT STARTED
  - Priority: 🟡 HIGH
  - Time: ~3 hours
  - Tests Needed:
    - [ ] UserProfileCubit tests
    - [ ] ScanHistoryCubit tests
    - [ ] AuthCubit tests
    - [ ] NutritionCubit tests
  - File: `test/features/*/presentation/bloc/*_test.dart`

- [ ] **Widget Tests for UI Pages**
  - Status: ⚠️ NOT STARTED
  - Priority: 🟡 HIGH
  - Time: ~4 hours
  - Tests Needed:
    - [ ] Enhanced home page
    - [ ] Profile setup page
    - [ ] Scan history page
    - [ ] Detail page
  - File: `test/features/*/presentation/pages/*_test.dart`

- [ ] **Integration Tests**
  - Status: ⚠️ NOT STARTED
  - Priority: 🟡 HIGH
  - Time: ~5 hours
  - Tests Needed:
    - [ ] Complete auth flow
    - [ ] Scan workflow
    - [ ] History retrieval
    - [ ] Profile management
  - File: `test/integration/*_test.dart`

- [ ] **Device Testing (Real Hardware)**
  - Status: ⚠️ NOT STARTED
  - Priority: 🟡 HIGH
  - Time: ~2 hours per platform
  - Test on:
    - [ ] Android 21 (min SDK) - physical device recommended
    - [ ] Android 35 (current) - emulator OK
    - [ ] iOS 12.0 (min) - if possible
    - [ ] iOS 17+ (current) - required
  - Test scenarios:
    - [ ] Permission flows
    - [ ] Camera access
    - [ ] Photo picker
    - [ ] Firebase auth
    - [ ] Offline functionality
    - [ ] Crash scenarios

---

## 🎯 Tier 3: MEDIUM PRIORITY (After Launch)

### Performance Optimization

- [ ] **App Size Optimization**
  - Target: < 150MB
  - Current estimate: ~80-100MB
  - Options:
    - [ ] App bundle vs APK analysis
    - [ ] Asset optimization
    - [ ] Code splitting
    - [ ] Lazy loading

- [ ] **Performance Profiling**
  - [ ] Frame rate monitoring
  - [ ] Memory usage analysis
  - [ ] Battery usage profiling
  - [ ] Network optimization

---

### Analytics & Monitoring

- [ ] **Analytics Setup**
  - [ ] Firebase Analytics configuration
  - [ ] Event tracking setup
  - [ ] User property tracking
  - [ ] Crash reporting

- [ ] **Error Reporting**
  - [ ] Firebase Crashlytics setup
  - [ ] Exception tracking
  - [ ] Crash notification

---

### Additional Features

- [ ] **Barcode Scanning**
  - Estimated time: 2-3 hours
  - Uses existing image_picker
  - Adds barcode recognition

- [ ] **Meal Planning**
  - Estimated time: 5-8 hours
  - New BLoC/Cubit needed
  - New pages needed

- [ ] **Social Sharing**
  - Estimated time: 2-3 hours
  - Share achievements
  - Share meal logs

---

## 📅 Release Timeline

### Week 1 (Apr 14-20)
- [ ] Generate signing certificates (Android & iOS)
- [ ] Setup Firebase projects
- [ ] Complete UI implementations (3 pages)
- [ ] Create/host privacy policy

### Week 2 (Apr 21-27)
- [ ] Complete remaining UI enhancements
- [ ] Unit testing (50%)
- [ ] Widget testing (50%)
- [ ] Prepare store metadata

### Week 3 (Apr 28-May 4)
- [ ] Complete testing (100%)
- [ ] Device testing
- [ ] Create icons & screenshots
- [ ] Final tweaks

### Week 4 (May 5-11)
- [ ] Beta test (internal/friends)
- [ ] Fix beta feedback
- [ ] Final security audit
- [ ] Ready for submission

### Week 5 (May 12+)
- [ ] Submit to Google Play
- [ ] Submit to App Store
- [ ] Monitor for rejections
- [ ] Address feedback

---

## 🔍 Pre-Release Verification Checklist

### Code Quality
- [ ] `flutter analyze` passes (0 errors)
- [ ] `flutter format` applied
- [ ] No console warnings in release build
- [ ] No deprecated APIs used

### Performance
- [ ] App size < 150MB  
- [ ] Startup time < 2 seconds
- [ ] No jank in scrolling
- [ ] Battery usage normal

### Security
- [ ] No hardcoded secrets
- [ ] Firebase rules configured
- [ ] Permissions properly scoped
- [ ] Data properly encrypted

### Functionality
- [ ] All routes work
- [ ] All forms validate
- [ ] Error handling works
- [ ] Offline mode works

### Platform-Specific
- **Android:**
  - [ ] Runs on API 21+
  - [ ] All permissions working
  - [ ] Camera works
  - [ ] Gallery works
  
- **iOS:**
  - [ ] Runs on iOS 12+
  - [ ] Privacy descriptions shown
  - [ ] Camera works
  - [ ] Photos work

---

## 📊 Task Statistics

| Category | Count | Est. Time | Status |
|----------|-------|-----------|--------|
| Critical (Tier 1) | 12 | 30-35 hrs | 🔴 Blocked |
| High Priority (Tier 2) | 8 | 25-30 hrs | ⚠️ Pending |
| Medium Priority (Tier 3) | 5 | 15-25 hrs | 🟡 Later |
| **TOTAL** | **25** | **70-90 hrs** | **50%** |

---

## 🎯 Immediate Next Actions (Do Today)

1. **Start:** [Generate Android Keystore](../STORE_SUBMISSION_GUIDE.md#2-android-signing-critical)
2. **Prepare:** Apple Developer Account setup
3. **Create:** Firebase projects
4. **Write:** Privacy policy
5. **Design:** App icon (512x512)

---

## 📝 Notes

- Use this checklist as your daily reference
- Check off items as they complete
- Update estimated times as you work
- Track blockers and dependencies
- Review weekly for progress

---

**Next Step:** Start with Week 1 critical tasks!  
**Questions?** See [CONCEPTS & ARCHITECTURE](./concepts-and-architecture.md)
