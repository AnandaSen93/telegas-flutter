import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../onboarding/onboarding_provider.dart';
import 'choose_app_provider.dart';

class ChooseAppView extends StatelessWidget {
  const ChooseAppView({super.key});

  static const _options = [
    _WorkspaceOption(
      name: ChooseAppProvider.customerApp,
      description: 'Utilities, packages and refills',
      iconAsset: 'assets/images/customer_profile.png',
      iconHeight: 20,
      iconBackground: Color(0xFF9AD9FF),
    ),
    _WorkspaceOption(
      name: ChooseAppProvider.partnerApp,
      description: 'Referrals, earnings and estates',
      iconAsset: 'assets/images/partner_affilliate.png',
      iconHeight: 21,
      iconBackground: Color(0xFFF1F6FC),
    ),
    _WorkspaceOption(
      name: ChooseAppProvider.estateManagerApp,
      description: 'Referrals, earnings and estates',
      icon: Icons.apartment_outlined,
      iconColor: Color(0xFFE8894D),
      iconBackground: Color(0xFFFFF1E8),
    ),
    _WorkspaceOption(
      name: ChooseAppProvider.distributorApp,
      description: 'Orders, dispatch and your team',
      iconAsset: 'assets/images/distributor.png',
      iconHeight: 18,
      iconBackground: Color(0xFFFFE9DF),
    ),
    _WorkspaceOption(
      name: ChooseAppProvider.technicianApp,
      description: 'Assigned jobs and field service',
      iconAsset: 'assets/images/technician.png',
      iconHeight: 28,
      iconBackground: Color(0xFFC9F7EE),
    ),
  ];

  void _viewIntroductionAgain(BuildContext context) {
    context.read<OnboardingProvider>().setCurrentPage(0);
    Navigator.of(context).pushReplacementNamed('/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    final selectedApp = context.watch<ChooseAppProvider>().selectedApp;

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
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppLayout.pageInset,
                      12,
                      AppLayout.pageInset,
                      18,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppLayout.maxContentWidth,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Image.asset(
                                'assets/images/horizontal_logo.png',
                                width: 300,
                                height: 104,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'Choose Your App',
                              style: AppTypography.pageTitle,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'How would you like to use TeleGas? Choose your workspace to sign in.',
                              style: AppTypography.description,
                            ),
                            const SizedBox(height: 24),
                            for (
                              var index = 0;
                              index < _options.length;
                              index++
                            ) ...[
                              _WorkspaceCard(
                                option: _options[index],
                                isSelected: selectedApp == _options[index].name,
                                onTap: () {
                                  context.read<ChooseAppProvider>().selectApp(
                                    _options[index].name,
                                  );
                                  Navigator.of(context).pushNamed('/login');
                                },
                              ),
                              if (index != _options.length - 1)
                                const SizedBox(height: 14),
                            ],
                            const SizedBox(height: 22),
                            const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.shield_outlined,
                                    size: 19,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'One secure platform. Your account determines which features you can access.',
                                    style: AppTypography.footer,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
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
                        10,
                      ),
                      child: Column(
                        children: [
                          const Divider(
                            color: AppColors.borderMuted,
                            height: 1,
                          ),
                          const SizedBox(height: 16),
                          TextButton(
                            onPressed: () => _viewIntroductionAgain(context),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.textMuted,
                            ),
                            child: const Text(
                              'View Introduction Again',
                              style: AppTypography.footerLink,
                            ),
                          ),
                        ],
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

class _WorkspaceCard extends StatelessWidget {
  const _WorkspaceCard({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final _WorkspaceOption option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(AppLayout.cardRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppLayout.cardRadius),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: AppLayout.cardHeight,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppLayout.cardRadius),
            border: Border.all(
              color: isSelected
                  ? AppColors.accent
                  : AppColors.borderMuted.withValues(alpha: 0.35),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: AppLayout.iconBoxSize,
                height: AppLayout.iconBoxSize,
                decoration: BoxDecoration(
                  color: option.iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Image.asset(
                    option.iconAsset,
                    height: option.iconHeight,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      option.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardDescription,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                size: 23,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkspaceOption {
  const _WorkspaceOption({
    required this.name,
    required this.description,
    required this.iconAsset,
    required this.iconHeight,
    required this.iconBackground,
  });

  final String name;
  final String description;
  final String iconAsset;
  final double iconHeight;
  final Color iconBackground;
}
