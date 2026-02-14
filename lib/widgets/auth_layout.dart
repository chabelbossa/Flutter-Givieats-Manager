import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';
import '../config/translations.dart';
import '../shared/widgets/giveats_logo.dart';

const List<String> _slideImages = [
  'assets/images/auth_slide_1.jpg',
  'assets/images/auth_slide_2.jpg',
  'assets/images/auth_slide_3.jpg',
  'assets/images/auth_slide_4.jpg',
  'assets/images/auth_slide_5.jpg',
  'assets/images/auth_slide_6.jpg',
  'assets/images/auth_slide_7.jpg',
  'assets/images/auth_slide_8.jpg',
  'assets/images/auth_slide_9.jpg',
  'assets/images/auth_slide_10.jpg',
];

class AuthLayout extends StatefulWidget {
  final Widget child;

  const AuthLayout({
    super.key,
    required this.child,
    String? backgroundImage,
    String? headline,
    String? description,
  });

  @override
  State<AuthLayout> createState() => _AuthLayoutState();
}

class _AuthLayoutState extends State<AuthLayout> {
  late final PageController _pageController;
  int _currentPage = 0;
  Timer? _autoScrollTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      final next = (_currentPage + 1) % _slideImages.length;
      _pageController.animateToPage(
        next,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    debugPrint('📐 [AUTH_LAYOUT] build() - screenWidth: $screenWidth, screenHeight: $screenHeight');

    if (screenWidth >= 900) {
      debugPrint('📐 [AUTH_LAYOUT] Using DESKTOP layout (side-by-side)');
      return Scaffold(
        body: Row(
          children: [
            Expanded(child: _buildCarouselPanel()),
            Expanded(child: _buildRightPanel(context, widget.child)),
          ],
        ),
      );
    } else {
      debugPrint('📐 [AUTH_LAYOUT] Using MOBILE layout (stacked)');
      return Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: screenHeight * 0.35,
                child: _buildCarouselPanel(),
              ),
              _buildRightPanel(context, widget.child),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildCarouselPanel() {
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: _slideImages.length,
          onPageChanged: (index) {
            setState(() => _currentPage = index);
          },
          itemBuilder: (context, index) {
            return Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  _slideImages[index],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.primaryDark,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.75),
                        Colors.black.withValues(alpha: 0.3),
                        AppColors.primary.withValues(alpha: 0.15),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const Positioned(
          top: 24,
          left: 24,
          child: GiveatsLogo.auth(variant: GiveatsLogoVariant.dark),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.0, 0.15),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: Column(
                    key: ValueKey<int>(_currentPage),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppTranslations.get('slide_${_currentPage + 1}_headline'),
                        style: GoogleFonts.nunito(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        AppTranslations.get('slide_${_currentPage + 1}_subtitle'),
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: List.generate(_slideImages.length, (index) {
                    final isActive = index == _currentPage;
                    return GestureDetector(
                      onTap: () {
                        _pageController.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 6),
                        width: isActive ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: isActive
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.4),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRightPanel(BuildContext context, Widget child) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth >= 900) {
      return Container(
        color: Colors.white,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: SingleChildScrollView(
              child: child,
            ),
          ),
        ),
      );
    } else {
      return Container(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: child,
        ),
      );
    }
  }
}
