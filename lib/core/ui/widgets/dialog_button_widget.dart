import 'package:flutter/material.dart';

class DialogButtonWidget extends StatelessWidget {
  final String buttonText;
  final IconData buttonIcon;
  final VoidCallback onPressed;
  final Color? buttonColor;

  const DialogButtonWidget({
    super.key,
    required this.buttonText,
    required this.buttonIcon,
    required this.onPressed,
    this.buttonColor,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(buttonIcon, color: buttonColor),
      label: Text(buttonText, style: TextStyle(color: buttonColor)),
    );
  }
}
