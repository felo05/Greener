# Greener – Session Notes (2026-11-28)

## 1. What was done

### Commit
- `41eda36` – "Refactor to MVVM structure with DI and repository interfaces" (your pending work).
- Left **uncommitted on purpose**: `android/app/.cxx/**` (generated build cache that is tracked in git – see §4).

### Dependency upgrade (`flutter pub upgrade --major-versions`)
| Package | From | To |
|---|---|---|
| flutter_bloc | ^8.1.6 | ^9.1.2 |
| intl | ^0.19.0 | ^0.20.3 |
| cupertino_icons | ^1.0.8 | ^2.0.0 |
| flutter_lints | ^4.0.0 | ^6.0.0 |
| flutter_launcher_icons | ^0.13.1 | ^0.14.4 |
| Unpinned packages (supabase_flutter, google_sign_in, flutter_local_notifications, smooth_page_indicator, …) | – | latest (e.g. supabase_flutter 2.18, google_sign_in 7.2, flutter_local_notifications 23.0.4) |

Flutter SDK on this machine is 3.50.0.

### Breaking-change fixes
- **flutter_local_notifications 23**: `initialize`, `cancel`, `zonedSchedule` now use named params; `uiLocalNotificationDateInterpretation` removed
  → [notification_helper.dart](lib/core/services/notification_helper.dart).
- **google_sign_in 7**: new singleton API (`GoogleSignIn.instance`, one-time `initialize`, `authenticate()`, `GoogleSignInException`, no `accessToken`)
  → [authentication_repository_implementation.dart](lib/feature/authentication/repository/authentication_repository_implementation.dart).
  `initialize` is guarded so it runs only once.
- `dart fix --apply`: 56 fixes in 46 files (`withOpacity` → `withValues`, `flutter/material.dart` → `material_ui`, `flutter/cupertino.dart` → `cupertino_ui`).

### Startup bugs found and fixed
1. `setupServiceLocator()` was **never called** → `sl<IStorageService>()` would throw on launch. Now called in `main()`.
2. `main.dart` had been moved to `lib/core/`, breaking default `flutter run` / `flutter build`. Moved back to [lib/main.dart](lib/main.dart).
3. `ApiService.initialize()` and `Gemini.init()` ran inside `MainScreen`, so `HomeScreen` could call the API while `_dio` was still `null`. Both now run in `main()`.
4. `test/widget_test.dart` was the stale counter template (imported the old path, would fail). Replaced with a placeholder test.

### Verification status
- `flutter analyze`: 56 issues → **2 infos** (one `use_build_context_synchronously`, one `strict_top_level_inference`).
- `flutter test`: placeholder passes.
- **Not verified**: `flutter build apk --debug` was interrupted before it finished, so Gradle/native compatibility with the new plugin versions is **untested**. The app has not been run on a device.

## 2. Remaining analyzer infos
- [authentication_repository_implementation.dart:127](lib/feature/authentication/repository/authentication_repository_implementation.dart#L127) – `Navigator` used after `await` with a `BuildContext`.
- [login_cubit.dart:11](lib/feature/authentication/login/cubit/login_cubit.dart#L11) – missing type annotation.

## 3. Issues, bugs and enhancements found (from reading main, DI, services, auth, garden, favorite, search)

### Likely bugs
- **Notification body mismatch**: `StorageService.getNotificationData()` returns `{'id', 'data': {...}}` entries, but `NotificationHelper._getNotificationBody()` reads `data['common_name']` directly (should be `data['data'][...]`).
- `AuthenticationRepository._getNotificationData` calls `addNotificationData(response)` where `response` can be `null` (plant doc missing/no `notification`) → crash. It is also `async void`, so errors are unhandled.
- `NotificationHelper.notificationData` is `static late`; `MyGardenRepository` touches it before `initialize()` can have run if called early.
- Notifications are scheduled for a fixed 30 days; nothing reschedules after day 30 unless the user adds/removes a plant.
- `FavoriteRepository`: stray `_fireStore.batch();` does nothing (comment claims batch read).
- `StorageService`: many `void ... async` methods that are never awaited (writes may not finish before reads); `isLoggedIn()` uses `.length` on a `dynamic`.
- `ApiService` sends the API key both as query param **and** header; 120 s timeouts are very long for a mobile UI.

### Architecture / quality
- Repository layer takes a `BuildContext` and calls `Navigator` (`authenticateWithGoogle`) – navigation belongs in the UI/cubit.
- Auth repository does Firebase, Firestore, Supabase upload and local storage in one class; no use of `ApiService`/DI for Firebase instances → hard to test.
- Static singletons (`NotificationHelper`) bypass the new DI setup; make it an injected `INotificationService`.
- Mixed `Either<String, …>` and `String?`-as-error return styles across repositories; unify (e.g. `Either<Failure, T>`).
- Hardcoded Google `serverClientId` and a placeholder iOS client id (`YOUR_IOS_CLIENT_ID…`) in source → move to `.env`; iOS Google sign-in will not work as is.
- Typos in file names: `search_redio_buttons.dart` (radio), earlier `…implemintation`.
- Only a placeholder test exists. Good first targets: cubits (`SearchCubit`, `FavoriteCubit`, `MyGardenCubit`) with mocked repositories, and `NotificationHelper` body formatting.
- `material_ui: any` and `cupertino_ui: any` were added by `dart fix`; many other dependencies are also unpinned (`dartz`, `get_it`, `equatable`, …). Pin with caret constraints.
- `analysis_options.yaml` only includes flutter_lints; consider enabling `strict-casts`, `strict-inference`, `prefer_final_locals`, `unawaited_futures`, `avoid_print`.
- `.cxx` build cache is tracked in git (125 files) while only `hash_key.txt` is ignored → add `android/app/.cxx/` to `.gitignore` and `git rm -r --cached` it.

### Dependencies to watch
- `flutter_markdown` is **discontinued** → migrate to `flutter_markdown_plus`.
- `build_resolvers`, `build_runner_core`, `js` are discontinued transitive deps (come from `build_runner`/`hive_generator`); `hive_generator` pins old `source_gen`. Consider migrating Hive → `hive_ce` or Isar/Drift if you want fully current tooling.
- 18 packages still have newer versions blocked by constraints (`flutter pub outdated`).

## 4. Suggested next steps
1. Run `flutter build apk --debug` (or run on a device) and fix any Gradle/AGP/minSdk fallout from the new plugins; test Google sign-in and scheduled notifications on a real device (both APIs changed).
2. Commit the upgrade + fixes (not yet committed).
3. Fix the notification data shape bug and null-handling in auth repository.
4. Move navigation out of the repository; inject `NotificationService`.
5. Add `.cxx` to `.gitignore`, pin `any` dependencies, migrate `flutter_markdown`.
6. Add cubit unit tests.
