import 'package:flutter/material.dart';
import 'package:quiz_master/core/ui/widgets/app_empty_view.dart';

@Deprecated('Use AppEmptyView for new code.')
class EmptyListWidget extends StatelessWidget {
  final IconData iconData;
  final String title;
  final String description;
  final String buttonText;
  final IconData buttonIcon;
  final VoidCallback buttonTap;

  const EmptyListWidget({
    super.key,
    required this.iconData,
    required this.title,
    required this.description,
    required this.buttonText,
    required this.buttonIcon,
    required this.buttonTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppEmptyView(
      icon: iconData,
      title: title,
      description: description,
      actionLabel: buttonText,
      onAction: buttonTap,
    );
  }
}
