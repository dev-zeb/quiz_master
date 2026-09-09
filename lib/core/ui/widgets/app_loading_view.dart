import 'package:flutter/material.dart';
import 'package:quiz_master/core/theme/app_spacing.dart';
import 'package:quiz_master/core/theme/app_theme_extensions.dart';

class AppLoadingView extends StatelessWidget {
  final String? message;

  const AppLoadingView({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          CircularProgressIndicator(color: context.colors.secondary),
          if (message != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text(message!, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
