# Quiz Master

Quiz Master is a Flutter app for creating, generating, syncing, and playing quizzes.
It combines local-first storage, Firebase auth, Firestore sync, and an optional AI
backend for quiz generation.

For the full architecture and implementation guide, see
[docs/project_guide.md](docs/project_guide.md).

## Features

- Manual quiz creation and editing
- AI quiz generation from text or files
- Timed quiz play flow with results and history
- Email/password and Google authentication
- Local persistence with Hive
- Firestore quiz sync for signed-in users
- Light and dark theme support

## Architecture

The codebase is feature-first and split into `presentation`, `domain`, and `data`
layers under each feature.

- `lib/core`: shared configuration, DI, router, Firebase setup, shared UI, and utilities
- `lib/features/auth`: authentication data sources, repository, bloc, screens, and widgets
- `lib/features/quiz`: quiz entities, models, repositories, blocs, screens, and widgets
- `test/`: focused widget/model tests

## Requirements

- Flutter with Dart `3.10.1` or newer
- Firebase project configuration for auth and sync
- Optional local AI backend for quiz generation

The source of truth for SDK compatibility is [pubspec.yaml](pubspec.yaml).

## Getting Started

1. Clone the repository.

```bash
git clone https://github.com/dev-zeb/quiz_master
cd quiz_master
```

2. Create a `.env` file in the project root.

```bash
BASE_URL=http://localhost:8000
```

3. Install dependencies.

```bash
flutter pub get
```

4. Run the app.

```bash
flutter run
```

## Backend Notes

- Firebase is required for authentication and quiz sync.
- The Python AI backend is only required for the AI generation feature.
- If the AI backend is down, the rest of the app still works; AI generation will
  surface a friendly error.

## Quality Checks

Recommended local checks:

```bash
dart format .
flutter analyze
flutter test
```

## License

This project is licensed under a custom restrictive license. See `LICENSE` for
details.
