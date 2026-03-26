# Quiz Master Project Guide

## 1. Overview

Quiz Master is a feature-first Flutter application built around four core user
flows:

1. Create quizzes manually.
2. Generate quizzes with an AI backend.
3. Play quizzes with a timer and review results.
4. Sign in to sync quizzes across devices.

The app is local-first. Hive is the primary on-device store, and Firestore is
used to sync quizzes for authenticated users.

## 2. Goals

- Keep the app useful offline.
- Keep auth, quiz data, and AI generation concerns separated.
- Reuse the same quiz editor and play flow for both manual and AI-generated quizzes.
- Prefer predictable event-driven state with `flutter_bloc`.

## 3. Tech Stack And Why

### Flutter

The app is a single Flutter codebase with Material 3 and a custom theme layer.

### flutter_bloc

Blocs are used for app-wide state transitions where predictability matters:

- `AuthBloc` for auth lifecycle
- `ThemeBloc` for persisted theme mode
- `QuizBloc` for local quiz state, history, and sync
- `AiQuizBloc` for one-shot AI generation flows

### Hive

Hive is used for fast local persistence:

- quizzes
- quiz history
- theme selection

This enables offline usage and quick startup.

### Firebase Auth + Firestore

Firebase handles:

- email/password sign-in
- Google sign-in
- quiz sync by user id

Only quizzes are synced. History currently remains device-local.

### HTTP AI Backend

AI quiz generation is intentionally separate from Firebase. A dedicated backend
accepts text or file uploads and returns structured quiz JSON.

## 4. High-Level Structure

```text
lib/
├── core/
│   ├── config/
│   ├── di/
│   ├── error/
│   ├── firebase/
│   ├── network/
│   ├── router/
│   ├── ui/
│   └── utils/
├── features/
│   ├── auth/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   └── quiz/
│       ├── data/
│       ├── domain/
│       └── presentation/
└── main.dart
```

## 5. Bootstrap Flow

App startup happens in `lib/main.dart`.

Order of operations:

1. Flutter bindings initialize.
2. Hive boxes and adapters are opened.
3. Firebase initializes.
4. Environment variables are loaded.
5. GetIt registers dependencies.
6. Long-lived blocs are created.
7. Auth bootstrapping starts immediately.
8. Quiz bootstrapping loads local data and syncs if a user is already signed in.

There is also an auth-to-quiz bridge at app level: when auth state changes to
authenticated, quiz sync is triggered automatically.

## 6. Routing

Routing is managed with `go_router`.

Important routes:

- `/`: start screen
- `/settings`
- `/profile`
- `/sign-in`
- `/sign-up`
- `/quizzes`
- `/history`
- `/generate`
- `/editor`
- `/play`
- `/result`

Only `/profile` is protected. Other quiz features are intentionally available in
guest mode.

Route data is now validated before use. If a route that expects `state.extra`
does not receive it, the app shows a friendly fallback screen instead of
crashing.

## 7. Auth Feature

### Data Layer

- `FirebaseAuthDataSource` talks directly to Firebase Auth and Google Sign-In.
- `AuthRepositoryImpl` maps Firebase users into the app's `AppUser` entity.

### Presentation Layer

- `AuthBloc` handles auth events and exposes auth state.
- Sign-in and sign-up screens listen to the bloc instead of optimistically
  popping immediately after dispatch.
- Profile screen reacts to sign-out success and failure through bloc state.

### UX Decisions

- Auth screens use a shared form-card layout for visual consistency.
- Auth errors are shown both inline and via a centralized snackbar utility.
- User avatars now derive safe initials from display name or email.

## 8. Quiz Feature

### Domain Model

Main domain objects:

- `Quiz`
- `Question`
- `QuizHistory`
- `QuizPlayRecord` (reserved for future use)

`Question.answers[0]` is treated as the correct answer. The manual editor
enforces that by moving the selected answer to index `0`.

### Local Data

`HiveLocalDataSource` stores:

- quizzes
- quiz history

### Remote Data

`FirestoreQuizRemoteDataSource` stores quizzes under:

`users/{userId}/quizzes/{quizId}`

### Repository Responsibilities

`QuizRepositoryImpl` is the main coordination point. It handles:

- add/update/delete
- local reads
- history persistence
- per-quiz aggregate stat updates
- sync conflict resolution between local and remote quiz copies

### Sync Rules

The sync model is intentionally simple:

- local quizzes are loaded first
- if a user is signed in, remote quizzes are fetched
- the newest version wins by `lastSyncedAt`
- local quizzes can be rebound to the currently signed-in user during sync

This keeps the app practical without introducing a heavy multi-account local
storage model.

## 9. Manual Quiz Authoring

The quiz editor supports:

- title input
- time limit input
- dynamic question list
- dynamic answer options
- correct-answer selection

Implementation details:

- each question widget owns its own controllers
- question ids are now stable across edits
- validation prevents empty questions, too few options, and duplicate options

## 10. AI Quiz Generation

The AI flow lives in `QuizGenerateScreen` and `AiQuizBloc`.

Supported inputs:

- raw text
- uploaded files

Flow:

1. User enters text or picks a file.
2. `AiQuizBloc` validates the request.
3. The backend is called through a shared `AppHttpClient`.
4. JSON is mapped into the app's `Quiz` entity.
5. The generated quiz opens in the normal editor for review before saving.

This design is deliberate: AI generation is treated as a draft-creation tool,
not a direct save-to-storage shortcut.

## 11. Playing, Results, And History

### Play

`QuizPlayScreen`:

- shuffles answers per question
- tracks the current question index
- records selected answers
- runs a countdown timer
- protects against accidental back navigation

### Results

`QuizResultScreen` derives:

- correct vs wrong answers
- elapsed vs remaining time
- per-question review

### History

Every finished session produces a `QuizHistory` record which is stored in Hive.
Those records drive:

- history list
- detailed answer review
- average score calculations on the profile screen

## 12. Error Handling Strategy

The project now uses a centralized approach:

### Network Calling

`core/network/app_http_client.dart` wraps raw HTTP usage and standardizes:

- JSON POST requests
- multipart uploads
- timeout handling
- client/network exceptions
- backend status-code handling

### Error Mapping

`core/error/error_message_mapper.dart` converts:

- Firebase auth errors
- network exceptions
- backend exceptions
- wrapped generic exceptions

into user-friendly messages.

### Toasts / Snackbars

`core/utils/dialog_utils.dart` now exposes:

- `showInfoSnackBar`
- `showSuccessSnackBar`
- `showErrorMessageSnackBar`
- `showErrorSnackBar`

This reduces repeated color/message logic throughout the UI.

## 13. Testing

Current automated coverage is intentionally small and focused:

- router smoke test
- quiz model serialization/deserialization test
- question form widget behavior test

Gaps that would add the most value next:

- `AuthBloc` tests
- `QuizRepositoryImpl` sync tests
- AI bloc tests
- widget tests for sign-in, sign-up, and profile flows

## 14. Design Decisions And Tradeoffs

### Why not sync history yet?

Quiz history is device-local today. That keeps the sync model simpler and avoids
cross-device merge complexity for play sessions.

### Why keep AI generation separate from save?

Generated content can be low quality or need edits. Opening it in the editor
before persistence gives the user control.

### Why use GetIt and bloc together?

GetIt keeps dependency construction centralized. Blocs keep UI state explicit and
testable.

### Why rebind local quizzes during sync?

This avoids stale ownership writing data to the wrong cloud path after account
changes on the same device.

## 15. Known Limitations

- Quiz history is local-only.
- Sync logic is intentionally simple and not a full conflict-resolution engine.
- The AI backend is an external dependency and may be unavailable in local setup.
- Test coverage is still narrower than production apps usually require.

## 16. Suggested Next Improvements

- Add repository/bloc tests around sync and auth
- Add account-scoped local storage if multi-user devices become a priority
- Sync quiz history and aggregate analytics
- Introduce use cases if the domain layer grows more complex
