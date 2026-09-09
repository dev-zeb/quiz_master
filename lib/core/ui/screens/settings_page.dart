import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_master/core/theme/app_spacing.dart';
import 'package:quiz_master/core/theme/app_radius.dart';
import 'package:quiz_master/core/constants/app_ui_strings.dart';
import 'package:quiz_master/core/theme/mode/theme_bloc.dart';
import 'package:quiz_master/core/theme/mode/theme_state.dart';
import 'package:quiz_master/core/ui/widgets/app_backgrounds.dart';
import 'package:quiz_master/core/ui/widgets/app_surface.dart';
import 'package:quiz_master/core/ui/widgets/custom_app_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: customAppBar(
        context: context,
        title: AppUiStrings.settings,
        hasBackButton: false,
      ),
      body: AppHubBackground(
        child: BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, themeState) {
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: <Widget>[
                AppSurface(
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Icon(
                          themeState.isDark
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'Dark mode',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              themeState.isDark
                                  ? 'Using the dark Quiz Master palette.'
                                  : 'Using the light Quiz Master palette.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: themeState.isDark,
                        onChanged: (value) {
                          context.read<ThemeBloc>().add(ThemeToggled(value));
                        },
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
