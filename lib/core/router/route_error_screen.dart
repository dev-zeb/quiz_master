import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';
import 'package:quiz_master/core/constants/app_ui_strings.dart';
import 'package:quiz_master/core/constants/route_paths.dart';

class RouteErrorScreen extends StatelessWidget {
  final String title;
  final String message;
  final Object? error;

  const RouteErrorScreen({
    super.key,
    this.title = AppUiStrings.pageUnavailable,
    required this.message,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: context.colors.errorContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.error_outline_rounded,
                      color: context.colors.error,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: context.colors.onSurface,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colors.onSurface.withValues(alpha: 0.72),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => context.go(AppRoutes.home),
                    icon: const Icon(Icons.home_rounded),
                    label: const Text(AppUiStrings.returnHome),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
