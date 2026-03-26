import 'package:package_info_plus/package_info_plus.dart';

class AppMetadata {
  static const appName = 'Quiz Master';
  static const tagline =
      'Create, generate, sync, and play quizzes with a local-first Flutter app.';

  static const overview = [
    'Quiz Master is a feature-first Flutter application built to demonstrate practical mobile engineering patterns in a real product-style workflow.',
    'Users can create quizzes manually, generate them from text or files with an AI backend, play timed quiz sessions, review answers, and track grouped history over time.',
    'The app is local-first with Hive for fast offline access, while authenticated users can optionally sync quizzes to Firestore without blocking guest mode.',
  ];

  static const featureHighlights = [
    'Manual quiz authoring with dynamic questions and answer validation',
    'AI-assisted quiz generation from text or uploaded documents',
    'Timed quiz play flow with scoring, result review, and retry practice',
    'Grouped quiz history with per-quiz attempt summaries and drill-down details',
    'Email/password and Google authentication with user-scoped sync behavior',
    'Centralized error mapping and user-friendly feedback for backend failures',
  ];

  static const engineeringHighlights = [
    'Feature-first project structure with presentation, domain, and data layers',
    'Event-driven state handling with flutter_bloc for auth, theme, quizzes, and AI',
    'Hive-backed offline persistence with Firestore sync for signed-in users',
    'Account-scoped local quiz visibility to prevent multi-user data bleed',
    'Reusable UI components for history, auth, and shared app feedback patterns',
  ];

  static final Future<PackageInfo> packageInfo = PackageInfo.fromPlatform();

  static Future<String> versionLabel() async {
    final info = await packageInfo;
    if (info.buildNumber.isEmpty) {
      return 'Version ${info.version}';
    }
    return 'Version ${info.version}+${info.buildNumber}';
  }
}
