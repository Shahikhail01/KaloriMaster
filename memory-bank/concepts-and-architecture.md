# 🏗️ Architecture & Concepts - System Design

**Last Updated:** April 13, 2026  
**Architecture Pattern:** Clean Architecture + BLoC Pattern

---

## 📊 Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                        │
│  (Pages, Widgets, BLoC/Cubit, View Models)                   │
├─────────────────────────────────────────────────────────────┤
│                     DOMAIN LAYER                              │
│  (Entities, Repositories Interface, Use Cases)               │
├─────────────────────────────────────────────────────────────┤
│                     DATA LAYER                                │
│  (Repositories Implementation, Data Sources, Models)         │
├─────────────────────────────────────────────────────────────┤
│                   EXTERNAL SERVICES                           │
│  (Firebase, APIs, Database, Shared Preferences)              │
└─────────────────────────────────────────────────────────────┘
```

---

## 🎯 Layer Descriptions

### 1. PRESENTATION LAYER

**Responsibility:** Handle UI and user interaction

**Components:**
- **Pages:** Full-screen widgets (home, scanner, auth, etc.)
- **Widgets:** Reusable UI components
- **BLoC/Cubit:** State management
- **State Models:** Immutable state classes

**Example Flow:**
```
User taps button 
  → Page calls Cubit method 
  → Cubit calls Use Case 
  → State updates 
  → Widget rebuilds
```

**Key Files:**
- `lib/features/*/presentation/pages/`
- `lib/features/*/presentation/bloc/`
- `lib/features/*/presentation/widgets/`

---

### 2. DOMAIN LAYER

**Responsibility:** Business logic and data contracts

**Components:**
- **Entities:** Core business objects (immutable, independent of data source)
- **Repositories (Interface):** Contract for data access
- **Use Cases:** Single responsibility business logic
- **Failures:** Error types for error handling

**Example Entity:**
```dart
class UserProfile extends Equatable {
  final String id;
  final String name;
  final int age;
  final double weight;
  final double height;
  // ... calculations based on profile
}
```

**Key Files:**
- `lib/features/*/domain/entities/`
- `lib/features/*/domain/repositories/`
- `lib/features/*/domain/usecases/`

---

### 3. DATA LAYER

**Responsibility:** Data persistence and retrieval

**Components:**
- **Repositories (Implementation):** Actual implementation of interfaces
- **Data Sources:** Remote (API) and Local (Database) data access
- **Models:** Data transfer objects for external systems
- **Mappers:** Convert between models and entities

**Example Data Source:**
```dart
// Abstract interface
abstract class UserProfileLocalDataSource {
  Future<UserProfileHiveModel?> getUserProfile();
  Future<void> saveUserProfile(UserProfileHiveModel model);
}

// Implementation
class UserProfileLocalDataSourceImpl implements UserProfileLocalDataSource {
  // Uses Hive database
}
```

**Key Files:**
- `lib/features/*/data/repositories/`
- `lib/features/*/data/datasources/`
- `lib/features/*/data/models/`

---

### 4. EXTERNAL SERVICES

**Responsibility:** External system integration

**Services:**
- **Firebase:** Authentication, Realtime Database (future)
- **Hive:** Local database persistence
- **Shared Preferences:** Key-value storage
- **Dio:** HTTP client for API calls
- **MiniMax AI:** Nutrition data extraction

---

## 🔄 Data Flow Pattern

### Complete User Flow Example

**Scenario:** User loads their profile

```
1. PAGE LAYER
   EnhancedHomePage widget appears
   → Calls UserProfileCubit.loadProfile()

2. CUBIT LAYER
   UserProfileCubit receives call
   → Emits UserProfileLoading state
   → Calls GetUserProfileUseCase

3. USE CASE LAYER
   GetUserProfileUseCase.call(NoParams)
   → Calls repository.getUserProfile()
   → Returns Either<Failure, UserProfile>

4. REPOSITORY LAYER
   UserProfileRepositoryImpl.getUserProfile()
   → Calls localDataSource.getUserProfile()
   → Maps HiveModel → Domain Entity
   → Returns Either with UserProfile

5. DATA SOURCE LAYER
   UserProfileLocalDataSourceImpl.getUserProfile()
   → Opens Hive box
   → Gets stored profile
   → Returns UserProfileHiveModel

6. EXTERNAL LAYER (Hive)
   Hive database returns data
   → Data bubbles back up

7. RESULT HANDLING
   Cubit receives Either<Failure, UserProfile>
   → If Right (success): emit UserProfileLoaded state
   → If Left (failure): emit UserProfileError state

8. UI UPDATE
   Widget receives new state
   → Rebuilds with profile data
   → User sees profile information
```

---

## 🧩 Key Architectural Principles

### 1. Dependency Injection
- **What:** Classes receive dependencies, not creating them
- **Why:** Easy to test, swap implementations, manage lifecycle
- **How:** Using `get_it` service locator

```dart
// Registration (in injection.dart)
sl.registerLazySingleton(() => UserProfileRepository(sl()));

// Usage (in cubit)
final repo = sl<UserProfileRepository>();
```

### 2. Repository Pattern
- **What:** Abstract data access behind interface
- **Why:** Decouple business logic from data sources
- **How:** Repositories implement interfaces, have local + remote options

```dart
// Interface in Domain
abstract class UserProfileRepository {
  Future<Either<Failure, UserProfile>> getUserProfile();
}

// Implementation in Data
class UserProfileRepositoryImpl implements UserProfileRepository {
  // Uses data sources
}
```

### 3. Use Case Pattern
- **What:** Each use case handles one specific business operation
- **Why:** Single responsibility, reusability, testability
- **How:** Implements UseCase<ReturnType, Params>

```dart
class GetUserProfileUseCase extends UseCase<UserProfile?, NoParams> {
  final UserProfileRepository repository;
  
  @override
  Future<Either<Failure, UserProfile?>> call(NoParams params) {
    return repository.getUserProfile();
  }
}
```

### 4. Either Pattern (Functional Error Handling)
- **What:** `Either<Left, Right>` for success/failure
- **Why:** Type-safe error handling, prevents null safety issues
- **How:** `Right` = success, `Left` = failure

```dart
Either<ServerFailure, List<Scan>> result = await repository.getScans();

result.fold(
  (failure) => print('Error: $failure'),        // Left = failure
  (scans) => print('Got ${scans.length} scans'), // Right = success
);
```

### 5. State Management with BLoC/Cubit
- **What:** Immutable states + events/methods
- **Why:** Predictable state changes, easy debugging, testable
- **How:** Emit new states when data changes

```dart
class UserProfileState extends Equatable {
  const UserProfileState();
  
  @override
  List<Object?> get props => [];
}

class UserProfileLoaded extends UserProfileState {
  final UserProfile profile;
  const UserProfileLoaded(this.profile);
  
  @override
  List<Object?> get props => [profile];
}
```

---

## 📱 Feature Structure

Each feature follows this consistent structure:

```
feature/
├── data/
│   ├── datasources/
│   │   ├── feature_local_datasource.dart      (Hive)
│   │   └── feature_remote_datasource.dart     (API)
│   ├── models/
│   │   └── feature_model.dart                 (Hive model)
│   └── repositories/
│       └── feature_repository_impl.dart       (Uses datasources)
├── domain/
│   ├── entities/
│   │   └── feature_entity.dart                (Business object)
│   ├── repositories/
│   │   └── feature_repository.dart            (Interface)
│   └── usecases/
│       └── feature_usecases.dart              (Business logic)
└── presentation/
    ├── bloc/
    │   ├── feature_cubit.dart                 (State management)
    │   └── feature_state.dart                 (States)
    ├── pages/
    │   └── feature_page.dart                  (Full screen)
    └── widgets/
        └── feature_widget.dart                (Reusable component)
```

---

## 🔀 Current Features Architecture

### 1. Auth Feature
- **Entities:** User (ID, email)
- **Data Source:** Firebase Auth
- **Repository:** AuthRepository
- **Use Cases:** SignUp, Login, Logout, ResetPassword
- **Cubit:** AuthCubit
- **Pages:** AuthPage, LoginPage, RegisterPage

### 2. Menu Scanner Feature
- **Entities:** Menu, MenuItem
- **Data Sources:** Remote (camera/AI), Local (Hive)
- **Repository:** MenuRepository
- **Use Cases:** ScanMenuUseCase
- **Cubit:** ScannerCubit
- **Pages:** ScannerPage

### 3. Calorie Lookup Feature
- **Entities:** NutritionInfo (with sugar, sodium, fat, allergens, healthScore)
- **Data Sources:** Remote (MiniMax API), Local (Hive cache)
- **Repository:** NutritionRepository
- **Use Cases:** GetNutritionInfoUseCase, GetNutritionBatchUseCase
- **Cubit:** NutritionCubit
- **Pages:** MenuItemDetailPage

### 4. User Profile Feature ⭐ NEW
- **Entities:** UserProfile (name, age, weight, height, TDEE)
- **Data Source:** Local (Hive)
- **Repository:** UserProfileRepository
- **Use Cases:** GetUserProfile, SaveUserProfile, IsProfileComplete
- **Cubit:** UserProfileCubit
- **Pages:** UserProfileSetupPage

### 5. Scan History Feature ⭐ NEW
- **Entities:** ScanHistory (restaurant, date, items)
- **Data Source:** Local (Hive)
- **Repository:** ScanHistoryRepository
- **Use Cases:** GetAllScans, SearchScans, DeleteScan
- **Cubit:** ScanHistoryCubit
- **Pages:** ScanHistoryPage

### 6. Meal Log Feature ⭐ NEW
- **Entities:** MealLog (date, time, items, totals)
- **Data Source:** Local (Hive)
- **Repository:** MealLogRepository
- **Use Cases:** LogMeal, GetMealsByDate, GetDailyTotal
- **Cubit:** MealLogCubit
- **Pages:** (Part of enhanced home)

---

## 🔧 Dependency Injection Structure

```dart
// Service Locator (sl) registration in injection.dart

// Level 1: External (Firebase, Hive, Dio, etc.)
sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
sl.registerLazySingleton<Hive>(() => Hive);

// Level 2: Core Services
sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

// Level 3: Data Sources
sl.registerLazySingleton<UserProfileLocalDataSource>(
  () => UserProfileLocalDataSourceImpl(Hive),
);

// Level 4: Repositories
sl.registerLazySingleton<UserProfileRepository>(
  () => UserProfileRepositoryImpl(sl()), // Injects datasource
);

// Level 5: Use Cases
sl.registerLazySingleton(() => GetUserProfileUseCase(sl())); // Injects repo

// Level 6: Cubits
sl.registerFactory(() => UserProfileCubit(
  getUserProfile: sl(),      // Injects use case
  saveUserProfile: sl(),     // Injects use case
  isProfileComplete: sl(),   // Injects use case
));
```

---

## 🗄️ Database Schema (Hive)

### User Profile Box
```dart
{
  'current_profile': UserProfileHiveModel(
    id: 'user123',
    name: 'John Doe',
    age: 30,
    gender: 'M',
    weight: 80.5, // kg
    height: 180,  // cm
    activityLevel: 1.5,
    goal: 'maintain',
    tdee: 2500,
  )
}
```

### Scan History Box
```dart
{
  'scan_id_1': ScanHistoryHiveModel(
    id: 'scan_id_1',
    restaurantName: 'McDonald\'s',
    scannedAt: DateTime(2026, 4, 13, 12, 30),
    items: [MenuItemModel(...), MenuItemModel(...)],
    totalCalories: 850,
  ),
  'scan_id_2': ScanHistoryHiveModel(...),
  ...
}
```

### Meal Log Box
```dart
{
  'meal_id_1': MealLogHiveModel(
    id: 'meal_id_1',
    date: DateTime(2026, 4, 13),
    time: TimeOfDay(12, 30),
    items: [...],
    calories: 650,
    protein: 25,
    carbs: 80,
    fat: 20,
  ),
  ...
}
```

---

## 🔄 Routing Flow

```
App Start
  ↓
SplashPage (splash route)
  ↓
[Check Auth]
  ├─ Not Authenticated → AuthPage
  │   ├─ Create Account → RegisterPage
  │   └─ Sign In → LoginPage
  │       ↓
  │   [Check Profile]
  │   ├─ No Profile → ProfileSetupPage
  │   └─ Has Profile ↓
  │
  └─ Authenticated + Profile Complete → HomePage
      ├─ Enhanced Home (enhanced_home route)
      ├─ Camera Scan (scanner route)
      ├─ Menu Results (menu_results route)
      ├─ Item Detail (menu_item_detail route)
      └─ Scan History (scan_history route)
```

---

## 💾 Data Persistence Strategy

### Priority Order
1. **Hive (Primary)** - Fast, encrypted local database
   - User profiles
   - Scan history
   - Meal logs
   - Cached nutrition data

2. **Shared Preferences** - Simple key-value
   - User preferences
   - Settings
   - App metadata

3. **Firebase (Future)** - Cloud sync
   - Sync across devices
   - Backup
   - Analytics

---

## 🔐 Security Model

### Authentication
- Firebase Auth (email/password)
- Secure token storage
- Automatic session refresh

### Data Encryption
- Hive supports encryption (configured)
- HTTPS/TLS for all API calls
- No sensitive data in SharedPref

### Authorization
- Auth-required routes guarded
- Profile required for main features
- Permissions checked before access

---

## 🎯 Design Decisions & Rationale

| Decision | Rationale | Trade-offs |
|----------|-----------|-----------|
| Clean Architecture | Testability, scalability, maintenance | More files, initial complexity |
| BLoC Pattern | Predictable state, easy debugging | Learning curve |
| Repository Pattern | Decoupling, flexibility | Extra abstraction layer |
| Either Pattern | Type-safe error handling | Different from traditional try-catch |
| Hive DB | Speed, encryption, local support | Not cloud-native by default |
| Firebase Auth | Secure, managed service | Vendor lock-in |
| GoRouter | Modern, official solution | Different from traditional navigation |

---

## 📈 Scaling Considerations

### Adding New Features
1. Create new feature folder
2. Add entities → domain layer
3. Add models → data layer
4. Add data sources → data layer
5. Add repository implementation → data layer
6. Add use cases → domain layer
7. Add cubit → presentation layer
8. Add pages/widgets → presentation layer
9. Register in dependency injection
10. Add routes to router

### Adding Authentication
- Already ready! Just enable different auth methods in Firebase

### Adding Backend Sync
- Replace Hive datasource with API calls
- Keep same repository interface
- No changes needed to domain or presentation layers

### Adding Analytics
- Firebase Analytics ready
- Just configure events
- No architecture changes needed

---

## 🧪 Testing Strategy

### Unit Tests (Use Cases, Repositories)
- Mock datasources
- Test business logic
- Verify error handling

### Widget Tests (Pages, Widgets)
- Mock cubits
- Test UI rendering
- Verify user interactions

### Integration Tests (Complete Flows)
- Real data sources
- Test complete workflows
- Verify end-to-end behavior

---

## 📚 Key Design Patterns Used

1. **Repository Pattern** - Data access abstraction
2. **Dependency Injection** - Loose coupling
3. **Singleton Pattern** - Single instance per app (repositories, services)
4. **Factory Pattern** - New instances (cubits/BLoCs)
5. **Adapter Pattern** - Convert models to entities
6. **Observer Pattern** - State management (Cubit)
7. **Either/Result Pattern** - Functional error handling
8. **Immutable Pattern** - State safety

---

## 🔗 Cross-Feature Communication

Example: User logs in → Should trigger profile check

```dart
// In AuthCubit
Future<void> login(String email, String password) async {
  // ... authentication logic ...
  // After successful login:
  emit(AuthSuccess()); // Page navigates to profile check
  
  // In ProfileSetupPage, listen to UserProfileCubit
  context.read<UserProfileCubit>().loadProfile();
}
```

---

## 📝 Notes

- **Golden Rule:** Domain layer never depends on Data layer or external packages
- **Domain→ Clean:** Only Dart, no Flutter, no external dependencies
- **Data→ Implementation:** All external integrations
- **Presentation→ UI:** No business logic, just display
- **Testing→ Easy:** Mock layers below presentation

---

**For detailed implementation examples, see:**
- [implementations.md](./implementations.md) - What's been built
- [STORE_SUBMISSION_GUIDE.md](../STORE_SUBMISSION_GUIDE.md) - Store requirements
- [plans/kalori_master_implementation_plan.md](../plans/kalori_master_implementation_plan.md) - Original design
