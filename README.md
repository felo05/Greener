<p align="center">
  <img src="assets/images/Green logo.png" alt="Greener logo" width="120" />
</p>

<h1 align="center">Greener</h1>

<p align="center">
  A Flutter app to discover plants, identify a plant or diagnose its diseases from a photo, and get daily care reminders for your own garden.
</p>

<p align="center">
  <a href="https://github.com/felo05/Greener/actions/workflows/ci.yml"><img src="https://github.com/felo05/Greener/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
  <img src="https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-3-0175C2?logo=dart" alt="Dart" />
  <img src="https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20AI%20Logic-FFCA28?logo=firebase" alt="Firebase" />
  <img src="https://img.shields.io/badge/state-Cubit%20(flutter__bloc)-13B9FD" alt="Cubit" />
  <img src="https://img.shields.io/badge/tests-200%2B-success" alt="Tests" />
</p>

---

<!--
## Screenshots

Add images to docs/screenshots/ and uncomment this section.

| Home | Plant details | Disease diagnosis | My garden |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="200" /> | <img src="docs/screenshots/details.png" width="200" /> | <img src="docs/screenshots/diagnosis.png" width="200" /> | <img src="docs/screenshots/garden.png" width="200" /> |
-->

## Features

- **Browse plants.** Categories (indoor, outdoor, edible, poisonous, flowers…) and infinite-scroll lists backed by the [Perenual](https://perenual.com/docs/api) plant API.
- **Plant details.** Watering, sunlight, cycle and care guides, plus a "similar plants" carousel.
- **Greener AI chat.** A chat tab with Gemini that only talks about plants. A system instruction keeps it on topic: any other subject gets a fixed `OFF_TOPIC` marker, which the app turns into a friendly "I can only help with plants" message in the app language. Suggested prompts sit above the input as chips:
  - **Diagnose a plant** and **Identify a plant** ask for a camera or gallery photo and send it with a ready-made prompt (disease, cause, prevention and treatment; or name, description, care guide and pet safety).
  - Text chips such as *How often should I water my plants?* or *Which plants are safe for cats and dogs?* send the question right away.
  - You can also type a question, or attach a photo to it. Follow-ups keep the conversation's context, replies are rendered as Markdown, a failed message can be retried, and *New chat* starts over.
- **Search.** Look up plants, diseases and pests, or care FAQs from one screen. Recent searches are kept on the device and shown as chips you can tap or remove.
- **My Garden & Favorites.** Save plants to your account, synced with Cloud Firestore.
- **Care reminders.** Adding a plant to your garden asks Gemini for its watering and sunlight schedule (as structured JSON) and reminds you on that plant's watering days: a plant watered three times a week is due Monday, Wednesday and Saturday. Each watering day gets one notification listing the plants due, repeating every week at 8 AM (or the morning time you pick in Settings). Plants watered twice a day also get an evening reminder at 8 PM (or your evening time). Plants watered less than once a week are still reminded weekly.
- **Accounts.** Email/password and Google Sign-In, password reset, and an editable profile with a photo stored in Firebase Storage.
- **Settings.** Switch between English and Arabic, choose the morning and evening reminder times, or delete your account. Deleting asks you to confirm who you are (your password, or a new Google sign-in), then removes your favorites, garden, profile, profile photo and login, and clears the data on the device.
- **App shortcuts.** Long-press the app icon for *Diagnose a plant* (opens the AI chat's photo picker), *Search plants*, *My Garden* and *Favorites*. They work from a cold start too: if nobody is signed in yet, the shortcut opens right after login. Labels follow the app language.
- **English and Arabic.** Every screen is translated, and Arabic switches the layout to right-to-left. The app starts in the device language when it's one of these two. Changing language updates open screens without losing your place, and the reminders and AI answers come in the chosen language too.
- **Responsive and adaptive.** Bottom navigation on phones, a navigation rail on tablets and wide screens.
- **Offline aware.** A strip at the bottom of every screen says when the device is offline and when it is back online. Error screens say you're offline instead of showing a raw error, and retry on their own once the connection returns.
- **Pull to refresh** on every list, the plant details and the search results. A failed refresh keeps what's already on screen.
- **Smooth transitions.** A plant's photo flies from its card into the details screen (Hero animation).
- **Accessible.** Icon-only buttons (favorite, garden, back, clear, show password…) have screen-reader labels and tooltips, and plant cards read as one button with the plant's name.
- **Force update.** Remote Config can set a minimum version per platform and block outdated builds.

## Tech stack

| Area | Tools |
|---|---|
| UI | Flutter, Material, `flutter_screenutil`, `flutter_animate`, `shimmer`, custom design-system widgets (`P*` widgets) |
| State management | `flutter_bloc` (Cubit) |
| Dependency injection | `get_it` |
| Networking | `dio`, with cancelable requests and pagination helpers |
| Error handling | `dartz` `Either<Failure, T>` across repositories |
| Models | `json_serializable` with lenient JSON converters |
| Backend | Firebase Auth, Cloud Firestore, Storage, Remote Config, App Check, Crashlytics |
| AI | Gemini through **Firebase AI Logic** (`firebase_ai`) |
| App shortcuts | `quick_actions`, with vector icons in `android/app/src/main/res/drawable` |
| Localization | `easy_localization` with JSON files in [assets/translations](assets/translations) |
| Local storage | `hive_ce` |
| Connectivity | `connectivity_plus`, behind `IConnectivityService` |
| Notifications | `flutter_local_notifications` with time-zone aware scheduling |
| Testing | `flutter_test`, `mocktail` |
| CI | GitHub Actions, Codemagic |

## Architecture

The app is organised **feature-first** with an **MVVM** layering in each feature:

```
lib/
├── core/
│   ├── di/              # GetIt service locator
│   ├── services/        # API, AI, notifications, storage, connectivity, Crashlytics, force update
│   ├── cache/           # In-memory cache
│   ├── pagination/      # Scroll pagination helpers
│   ├── localization/    # Supported languages, translated error messages
│   ├── utils/           # Failure types, JSON helpers, converters
│   └── widgets/         # Shared design-system widgets (PButton, PText, PTextField…)
└── feature/
    ├── authentication/  # login, signup, reset password, session
    ├── home/
    ├── plant_details/
    ├── plant_collection/  # shared logic behind Favorites and My Garden
    ├── search/
    ├── profile/
    ├── settings/        # language, reminder times, delete account
    └── splash/
```

Each feature follows the same flow:

```
View (screen) ──► Cubit (viewmodel) ──► Repository interface ──► Service / Firebase / API
                       ▲                         │
                       └──── Either<Failure, T> ◄┘
```

- **Screens** only render state and forward user actions.
- **Cubits** hold the UI state and talk to repositories through interfaces, so they can be tested with mocks.
- **Repositories** return `Either<Failure, T>` instead of throwing, so every error is handled explicitly.
- **Services** wrap third-party SDKs behind interfaces (`IApiService`, `IAiService`, `INotificationService`…).

## Engineering highlights

- **No secrets in the app.** Gemini is called through Firebase AI Logic, so no AI API key ships in the APK. The Perenual key is read at runtime from Firestore, where only signed-in users can read it.
- **App Check** (Play Integrity / App Attest) makes sure only the genuine app can use Firebase and the Gemini quota.
- **Security rules** for [Firestore](firestore.rules) and [Storage](storage.rules) validate ownership, document shape and field names, and limit uploads to images under 5 MB.
- **Shared AI cache.** A plant's care schedule is generated once and stored in a shared Firestore document. The rules allow creating it but never changing it, so one user cannot overwrite what others get.
- **Optimistic updates.** Favorites and garden changes show immediately and roll back if the write fails.
- **Data migration.** Users on the old data layout (arrays of plant ids) are moved to one document per plant in a single batch write, so a list loads with one query.
- **Observability.** Crashlytics records fatal and non-fatal errors, and app-wide `BlocObserver` and `NavigatorObserver` add breadcrumbs for every cubit state change and route.
- **Caching.** Plant details and similar plants are kept in memory to avoid repeat API calls.

## Testing and CI

The project has **200+ unit and widget tests** covering cubits, repositories, services, models, JSON parsing, pagination, search history, connectivity handling, account deletion, reminder times, watering-day scheduling, app shortcuts, the AI chat and its off-topic handling, translations (Arabic and English must have the same keys) and responsive layouts. An integration test, `test/watering_reminders_integration_test.dart`, runs the real garden repository, care-schedule cache and notification service together, with only Firebase, Gemini and the notification plugin faked. It checks that adding, removing and reloading garden plants schedules each plant on its own watering days.

```bash
flutter test
```

All pipelines are manual only: nothing runs on push, pull request or tag. Start the [CI workflow](.github/workflows/ci.yml) from the Actions tab (*Run workflow*). It:

1. Checks that generated code (`*.g.dart`) is up to date
2. Runs `flutter analyze` with strict lints
3. Runs the test suite
4. Builds a debug Android APK

The [release workflow](.github/workflows/release.yml) builds an obfuscated release AAB and APK and uploads them as run artifacts. Run it on a tag such as `v1.0.0` to also attach them to a GitHub release. To sign them with your own key, add the `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD` secrets. The workflow writes them to `android/key.properties`, which `android/app/build.gradle` reads. If they are missing, it signs with the debug key.

[`codemagic.yaml`](codemagic.yaml) defines the same pipeline for Codemagic. It has a check workflow and Android (Google Play internal track) and iOS (TestFlight) release workflows. Its bundle IDs, signing references, emails and App Store IDs are example placeholders, so replace them before use. Its workflows have no triggers, so start builds from the Codemagic UI.

## Getting started

### Prerequisites

- Flutter 3.50 (stable)
- A Firebase project
- A free [Perenual](https://perenual.com/docs/api) API key

### Setup

1. **Clone and install dependencies**

   ```bash
   git clone https://github.com/felo05/Greener.git
   cd Greener
   flutter pub get
   ```

2. **Connect your Firebase project**

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   Then, in the Firebase console, enable:
   - Authentication (Email/Password and Google)
   - Cloud Firestore and Storage
   - Firebase AI Logic (Gemini Developer API)
   - Remote Config, Crashlytics and App Check

   For Google Sign-In, set `googleServerClientId` in [lib/core/constants/kapi.dart](lib/core/constants/kapi.dart) to your project's Web OAuth client ID.

3. **Deploy the security rules**

   ```bash
   firebase deploy --only firestore:rules,storage
   ```

4. **Add the Perenual API key** to the Firestore document `config/perenual` as a string field named `apiKey`.

5. **Register the App Check debug token.** On the first debug run the app logs a token (logcat: `DebugAppCheckProvider`). Add it under *Firebase console → App Check → Apps → Manage debug tokens*.

6. **Run the app**

   ```bash
   flutter run
   ```

### Code generation

Models and Hive adapters are generated. After changing a model, run:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Author

**Felopatear Alaa** · [GitHub](https://github.com/felo05)
