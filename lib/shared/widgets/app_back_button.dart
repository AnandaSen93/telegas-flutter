import 'package:flutter/material.dart';

import '../theme/app_design.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({
    super.key,
    required this.onPressed,
    this.tooltip = 'Back',
  });

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 38,
      child: Material(
        color: AppColors.navy.withValues(alpha: 0.5),
        child: IconButton(
          padding: EdgeInsets.zero,
          tooltip: tooltip,
          onPressed: onPressed,
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.white,
            size: 18,
          ),
        ),
      ),
    );
  }
}
