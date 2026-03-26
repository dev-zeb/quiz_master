import 'package:flutter/material.dart';
import 'package:quiz_master/features/auth/domain/entities/app_user.dart';

class UserProfileChip extends StatelessWidget {
  const UserProfileChip({super.key, required this.user, required this.onTap});

  final AppUser user;
  final VoidCallback onTap;

  bool get _isGuest {
    final name = user.displayName?.toLowerCase().trim() ?? '';
    return (user.email.isEmpty && name.contains('guest')) ||
        (user.id == 'guest-local');
  }

  String get _initials {
    final displayName = user.displayName?.trim() ?? '';
    final fallback = user.email.trim();
    final source = displayName.isNotEmpty ? displayName : fallback;

    if (source.isEmpty) return '?';

    final parts = source
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList(growable: false);

    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();

    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: CircleAvatar(
          radius: 20,
          backgroundColor: colorScheme.primary,
          backgroundImage: !_isGuest && user.photoUrl != null
              ? NetworkImage(user.photoUrl!)
              : null,
          child: _isGuest
              ? Icon(Icons.person, size: 28, color: colorScheme.onPrimary)
              : Text(
                  _initials,
                  style: TextStyle(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }
}
