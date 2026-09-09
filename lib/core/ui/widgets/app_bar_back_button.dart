import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppBarBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String tooltip;

  const AppBarBackButton({super.key, this.onPressed, this.tooltip = 'Back'});

  @override
  Widget build(BuildContext context) {
    final canPop = context.canPop();

    if (!canPop && onPressed == null) {
      return const SizedBox.shrink();
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
      child: Material(
        color: colorScheme.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed ?? context.pop,
          child: Semantics(
            button: true,
            label: tooltip,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Icon(
                Icons.arrow_back_rounded,
                color: colorScheme.primary,
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
