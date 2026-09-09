import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_master/core/constants/route_paths.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';
import 'package:quiz_master/features/auth/presentation/widgets/user_profile_chip.dart';

import 'app_bar_back_button.dart';

AppBar customAppBar({
  required BuildContext context,
  required String title,
  bool hasBackButton = false,
  bool hasSettingsButton = false,
  bool automaticallyImplyLeading = false,
  AppUser? user,
  List<Widget> actionButtons = const <Widget>[],
  VoidCallback? onBackPressed,
}) {
  final colorScheme = Theme.of(context).colorScheme;

  final shouldShowBackButton =
      hasBackButton && (context.canPop() || onBackPressed != null);

  return AppBar(
    automaticallyImplyLeading: automaticallyImplyLeading,
    backgroundColor: Colors.transparent,
    foregroundColor: colorScheme.onSurface,
    elevation: 0,
    scrolledUnderElevation: 0,
    surfaceTintColor: Colors.transparent,
    centerTitle: false,
    titleSpacing: shouldShowBackButton ? 0 : 16,
    leading: shouldShowBackButton
        ? AppBarBackButton(onPressed: onBackPressed)
        : null,
    title: Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: colorScheme.onSurface,
        fontWeight: FontWeight.w800,
        letterSpacing: 0,
      ),
    ),
    actions: <Widget>[
      ...actionButtons,
      if (hasSettingsButton)
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.go(AppRoutes.settings),
          icon: const Icon(Icons.settings_outlined),
        ),
      if (user != null)
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 12),
          child: UserProfileChip(
            user: user,
            onTap: () => context.go(AppRoutes.profile),
          ),
        )
      else if (actionButtons.isNotEmpty || hasSettingsButton)
        const SizedBox(width: 4),
    ],
  );
}
