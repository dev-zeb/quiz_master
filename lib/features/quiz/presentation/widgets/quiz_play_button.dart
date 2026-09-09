import 'package:flutter/material.dart';

class QuizPlayButton extends StatelessWidget {
  final String text;
  final Widget iconWidget;
  final bool isIconFirst;
  final VoidCallback? onTap;

  const QuizPlayButton({
    super.key,
    required this.isIconFirst,
    required this.text,
    required this.iconWidget,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      borderRadius: BorderRadius.circular(6),
      color: colorScheme.primary,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 120,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              isIconFirst
                  ? iconWidget
                  : Text(text, style: TextStyle(color: colorScheme.onPrimary)),
              SizedBox(width: 8),
              isIconFirst
                  ? Text(text, style: TextStyle(color: colorScheme.onPrimary))
                  : iconWidget,
            ],
          ),
        ),
      ),
    );
  }
}
