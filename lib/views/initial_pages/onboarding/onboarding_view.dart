import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/theme/app_design.dart';
import '../choose_app/choose_app_view.dart';
import 'onboarding_provider.dart';

import '../../../shared/theme/app_design.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  static const _slides = [
    _OnboardingSlide(
      image: 'assets/images/water_supply.png',
      title: 'Smart Water Supply',
      description:
          'Keep track of water consumption and manage your supply with ease.',
      colors: [Color(0xFFB7E4FA), Color(0xFFFFFFFF)],
    ),
    _OnboardingSlide(
      image: 'assets/images/gas_supply.png',
      title: 'Smart Gas Management',
      description:
          "Stay informed about your gas levels and receive alerts when it's time to refill.",
      colors: [Color(0xFFFFD894), Color(0xFFFFFFFF)],
    ),
    _OnboardingSlide(
      image: 'assets/images/water_gas_supply.png',
      title: 'All Your Utilities, One App',
      description:
          'Stay connected to your gas and water services with real-time insights and alerts.',
      colors: [Color(0xFFFFFFFF), Color(0xFFFFE6BB)],
    ),
  ];

  final _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _skip() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const ChooseAppView()),
    );
  }

  void _next(OnboardingProvider provider) {
    if (provider.isLastPage) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const ChooseAppView()),
      );
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OnboardingProvider>();
    final slide = _slides[provider.currentPage];
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: slide.colors,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: provider.setCurrentPage,
                  itemBuilder: (context, index) {
                    final page = _slides[index];
                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: Image.asset(
                        page.image,
                        width: double.infinity,
                        height: screenHeight * 0.53,
                        fit: BoxFit.contain,
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
                child: Column(
                  children: [
                    Text(
                      slide.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: AppTypography.headingFontFamily,
                        color: Color(0xFF1D2D40),
                        fontFamily: AppTypography.headingFontFamily,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      slide.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF51565D),
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: _skip,
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF929292),
                            padding: EdgeInsets.zero,
                          ),
                          child: const Text('Skip'),
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(
                        _slides.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: index == provider.currentPage
                                ? const Color(0xFF55595D)
                                : const Color(0xFFBDBDBD),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => _next(provider),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF333333),
                            padding: EdgeInsets.zero,
                          ),
                          child: Text(
                            provider.isLastPage ? 'Get Started' : 'Next',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.image,
    required this.title,
    required this.description,
    required this.colors,
  });

  final String image;
  final String title;
  final String description;
  final List<Color> colors;
}
