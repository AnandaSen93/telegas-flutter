import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../shared/theme/app_design.dart';

class EmailVerifiedView extends StatelessWidget {
  const EmailVerifiedView({super.key});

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
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppLayout.pageInset,
                    16,
                    AppLayout.pageInset,
                    0,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 38,
                      height: 38,
                      child: Material(
                        color: AppColors.navy.withValues(alpha: 0.5),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: AppColors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 35,
                        backgroundColor: Color(0xFFD5F0E9),
                        child: Icon(
                          Icons.check,
                          color: Color(0xFF00A88F),
                          size: 35,
                        ),
                      ),
                      SizedBox(height: 18),
                      Text(
                        'Email verified',
                        textAlign: TextAlign.center,
                        style: AppTypography.pageTitle,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Your email is verified and your account has been created.',
                        textAlign: TextAlign.center,
                        style: AppTypography.description,
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppLayout.maxContentWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppLayout.pageInset,
                        0,
                        AppLayout.pageInset,
                        24,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(
                              context,
                            ).popUntil(ModalRoute.withName('/login'));
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent,
                            foregroundColor: AppColors.white,
                            shape: const RoundedRectangleBorder(),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Continue to login'),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward, size: 19),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
