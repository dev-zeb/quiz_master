import 'package:flutter/material.dart';
import 'package:quiz_master/core/ui/widgets/app_primary_button.dart';

@Deprecated('Use AppPrimaryButton or AppSecondaryButton for new code.')
class CircularBorderedButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool isRightAligned;
  final double buttonWidthRatio;
  final VoidCallback onTap;

  const CircularBorderedButton({
    super.key,
    required this.text,
    required this.icon,
    required this.isRightAligned,
    this.buttonWidthRatio = 0.32,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width * buttonWidthRatio;
    return SizedBox(
      width: width,
      child: AppPrimaryButton(
        label: text,
        icon: icon,
        onPressed: onTap,
        expand: true,
      ),
    );
  }
}
