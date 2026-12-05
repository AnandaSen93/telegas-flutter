import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../shared/theme/app_design.dart';

class RoleHomePlaceholderView extends StatelessWidget {
  const RoleHomePlaceholderView({required this.role, super.key});

  final String role;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.mediumBlue, AppColors.blue],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    tooltip: 'Back',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: AppColors.white,
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        role,
                        textAlign: TextAlign.center,
                        style: AppTypography.pageTitle,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'The home page for this app type will be added here.',
                        textAlign: TextAlign.center,
                        style: AppTypography.description,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
