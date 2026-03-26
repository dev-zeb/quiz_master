import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_metadata.dart';
import '../../config/theme/bloc/theme_bloc.dart';
import '../../config/theme/bloc/theme_event.dart';
import '../../config/theme/bloc/theme_state.dart';
import '../widgets/custom_app_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: customAppBar(
        context: context,
        title: 'Settings',
        hasBackButton: true,
      ),
      body: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    _SettingsOptionTile(
                      icon: Icons.dark_mode_rounded,
                      title: 'Dark Mode',
                      trailing: Switch(
                        value: themeState.isDark,
                        onChanged: (value) {
                          context.read<ThemeBloc>().add(ThemeToggled(value));
                        },
                        activeThumbColor: colorScheme.primary,
                        activeTrackColor: colorScheme.primary.withValues(
                          alpha: 0.5,
                        ),
                        inactiveThumbColor: colorScheme.primary,
                        inactiveTrackColor: colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SettingsOptionTile(
                      icon: Icons.info_outline_rounded,
                      title: 'About Quiz Master',
                      onTap: () => context.push('/settings/about'),
                      trailing: Icon(
                        Icons.chevron_right_rounded,
                        color: colorScheme.primary.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                child: FutureBuilder<String>(
                  future: AppMetadata.versionLabel(),
                  builder: (context, snapshot) {
                    return Text(
                      snapshot.data ?? 'Version 1.0.0',
                      style: TextStyle(
                        color: colorScheme.primary.withValues(alpha: 0.65),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SettingsOptionTile extends StatelessWidget {
  const _SettingsOptionTile({
    required this.icon,
    required this.title,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: colorScheme.primary,
                fontSize: 20,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: colorScheme.surfaceContainer,
      ),
      child: onTap == null
          ? content
          : Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(12),
                child: content,
              ),
            ),
    );
  }
}
