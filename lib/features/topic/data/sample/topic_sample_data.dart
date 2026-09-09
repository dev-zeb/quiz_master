import 'package:quiz_master/features/topic/data/models/topic_model.dart';

class TopicSampleData {
  static final sampleTopics = topicDefinitions
      .map((topic) => TopicModel.fromMap(topic).toEntity())
      .toList(growable: false);

  static const List<Map<String, dynamic>> topicDefinitions = [
    {
      'id': 'flutter-basics',
      'title': 'Flutter Basics',
      'description':
          'Build a practical foundation in Flutter UI, navigation, state, and networking.',
      'category': 'Mobile',
      'icon': 'device',
      'estimatedHours': 12,
      'difficulty': 'Beginner',
      'chapters': [
        {
          'id': 'intro',
          'title': 'Introduction',
          'subtitle': 'What is Flutter?',
          'description':
              'Understand Flutter, Dart, widgets, and how the framework renders UI.',
          'markdownContent':
              '# Introduction\n\nFlutter lets you build native-feeling apps from a single Dart codebase.',
          'estimatedMinutes': 35,
          'status': 'completed',
          'quizIds': <String>[],
          'tags': ['flutter', 'basics'],
        },
        {
          'id': 'widgets',
          'title': 'Widgets',
          'subtitle': 'Stateless & Stateful',
          'description':
              'Learn how widgets compose interfaces and when local widget state is useful.',
          'markdownContent':
              '# Widgets\n\nEverything visible in Flutter is represented by widgets.',
          'estimatedMinutes': 60,
          'status': 'completed',
          'quizIds': <String>[],
          'tags': ['widgets', 'ui'],
        },
        {
          'id': 'layouts',
          'title': 'Layouts',
          'subtitle': 'Row, Column & Stack',
          'description':
              'Arrange widgets with Flutter layout primitives and constraints.',
          'markdownContent':
              '# Layouts\n\nRows, columns, stacks, and flex widgets are the building blocks of responsive UI.',
          'estimatedMinutes': 75,
          'status': 'inProgress',
          'quizIds': <String>[],
          'tags': ['layout', 'constraints'],
        },
        {
          'id': 'navigation',
          'title': 'Navigation',
          'subtitle': 'Routes & screens',
          'description':
              'Move between screens and pass data through route arguments.',
          'markdownContent':
              '# Navigation\n\nUse routing to model major screens and user flows.',
          'estimatedMinutes': 55,
          'status': 'notStarted',
          'quizIds': <String>[],
          'tags': ['routing'],
        },
        {
          'id': 'state',
          'title': 'State Management',
          'subtitle': 'Bloc & providers',
          'description':
              'Separate UI from behavior with predictable state management.',
          'markdownContent':
              '# State Management\n\nBLoC helps make asynchronous UI workflows explicit and testable.',
          'estimatedMinutes': 90,
          'status': 'locked',
          'quizIds': <String>[],
          'tags': ['bloc', 'state'],
        },
        {
          'id': 'networking',
          'title': 'Networking',
          'subtitle': 'HTTP & APIs',
          'description':
              'Fetch remote data, decode responses, and handle loading and error states.',
          'markdownContent':
              '# Networking\n\nMost real apps load, cache, and submit data over HTTP APIs.',
          'estimatedMinutes': 80,
          'status': 'locked',
          'quizIds': <String>[],
          'tags': ['http', 'api'],
        },
      ],
    },
    {
      'id': 'dart-fundamentals',
      'title': 'Dart Fundamentals',
      'description':
          'Learn the Dart language features needed to write clear Flutter applications.',
      'category': 'Frontend',
      'icon': 'code',
      'estimatedHours': 8,
      'difficulty': 'Beginner',
      'chapters': [
        {
          'id': 'syntax',
          'title': 'Syntax',
          'subtitle': 'Types, functions, classes',
          'description':
              'Get comfortable with Dart syntax, static typing, and object-oriented basics.',
          'markdownContent':
              '# Syntax\n\nDart combines a familiar C-style syntax with sound null safety.',
          'estimatedMinutes': 50,
          'status': 'notStarted',
          'quizIds': <String>[],
          'tags': ['dart'],
        },
        {
          'id': 'collections',
          'title': 'Collections',
          'subtitle': 'List, Map & Set',
          'description':
              'Model groups of values with Dart collection literals and helpers.',
          'markdownContent':
              '# Collections\n\nLists, maps, and sets cover most in-memory data structures in app code.',
          'estimatedMinutes': 45,
          'status': 'locked',
          'quizIds': <String>[],
          'tags': ['collections'],
        },
        {
          'id': 'async',
          'title': 'Async & Futures',
          'subtitle': 'Future and async/await',
          'description':
              'Write asynchronous code for IO, timers, and UI workflows.',
          'markdownContent':
              '# Async & Futures\n\nUse async and await to express asynchronous work without nested callbacks.',
          'estimatedMinutes': 70,
          'status': 'locked',
          'quizIds': <String>[],
          'tags': ['async'],
        },
      ],
    },
  ];

  static TopicModel? findById(String id) {
    for (final topic in topicDefinitions.map(TopicModel.fromMap)) {
      if (topic.id == id) return topic;
    }
    return null;
  }
}
