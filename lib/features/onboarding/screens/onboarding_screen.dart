import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../config/translations.dart';
import '../../../services/auth_provider.dart';
import '../../../services/restaurant_service.dart';
import '../../../services/api_client.dart';
import '../../../widgets/app_feedback.dart';
import '../../../shared/widgets/giveats_logo.dart';
import '../../../widgets/auth_layout.dart';
import '../../../widgets/language_switcher.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentSlide = 0;
  int _currentStep = -1;

  final TextEditingController _restaurantNameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _postalCodeController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _siretController = TextEditingController();
  final TextEditingController _tvaController = TextEditingController();

  String? _selectedRestaurantType;

  final Map<String, bool> _cuisineTypes = {
    'cuisine_french': false,
    'cuisine_italian': false,
    'cuisine_japanese': false,
    'cuisine_chinese': false,
    'cuisine_indian': false,
    'cuisine_mexican': false,
    'cuisine_lebanese': false,
    'cuisine_thai': false,
    'cuisine_american': false,
    'cuisine_african': false,
    'cuisine_vegetarian': false,
    'rest_type_other': false,
  };

  bool _deliveryEnabled = true;
  bool _takeawayEnabled = true;
  bool _reservationEnabled = false;
  // ignore: unused_field
  bool _prefilling = true;

  @override
  void initState() {
    super.initState();
    _prefillFromExistingData();
  }

  Future<void> _prefillFromExistingData() async {
    try {
      final api = ApiClient();
      final restId = api.restaurantId;
      if (restId == null) {
        if (mounted) setState(() => _prefilling = false);
        return;
      }
      final service = RestaurantService();
      final restaurant = await service.fetchRestaurantDetails(restId);
      if (restaurant != null && restaurant.nom.isNotEmpty && restaurant.siret != null && restaurant.siret!.isNotEmpty) {
        ref.read(authProvider.notifier).completeOnboarding();
        if (mounted) context.go('/dashboard');
        return;
      }
      if (restaurant != null && mounted) {
        setState(() {
          if (restaurant.nom.isNotEmpty) _restaurantNameController.text = restaurant.nom;
          if (restaurant.adresse != null && restaurant.adresse!.isNotEmpty) _addressController.text = restaurant.adresse!;
          if (restaurant.codePostal != null && restaurant.codePostal!.isNotEmpty) _postalCodeController.text = restaurant.codePostal!;
          if (restaurant.ville != null && restaurant.ville!.isNotEmpty) _cityController.text = restaurant.ville!;
          if (restaurant.telephone != null && restaurant.telephone!.isNotEmpty) _phoneController.text = restaurant.telephone!;
          if (restaurant.email != null && restaurant.email!.isNotEmpty) _emailController.text = restaurant.email!;
          if (restaurant.siret != null && restaurant.siret!.isNotEmpty) _siretController.text = restaurant.siret!;
          if (restaurant.typeCuisine != null && restaurant.typeCuisine!.isNotEmpty) {
            final typeLower = restaurant.typeCuisine!.toLowerCase();
            for (final key in _restaurantTypeKeys) {
              final allLangs = ['fr', 'en', 'es', 'zh', 'ar', 'pt', 'de', 'it'];
              for (final lang in allLangs) {
                if (AppTranslations.getForLang(key, lang).toLowerCase() == typeLower) {
                  _selectedRestaurantType = key;
                  break;
                }
              }
              if (_selectedRestaurantType != null) break;
            }
          }
          if (restaurant.tags.isNotEmpty) {
            for (final tag in restaurant.tags) {
              final tagLower = tag.toLowerCase();
              for (final cuisineKey in _cuisineTypes.keys) {
                final allLangs = ['fr', 'en', 'es', 'zh', 'ar', 'pt', 'de', 'it'];
                for (final lang in allLangs) {
                  if (AppTranslations.getForLang(cuisineKey, lang).toLowerCase() == tagLower) {
                    _cuisineTypes[cuisineKey] = true;
                    break;
                  }
                }
              }
            }
          }
          _deliveryEnabled = restaurant.livraisonActive;
          _takeawayEnabled = restaurant.aEmporterActive;
          _reservationEnabled = restaurant.surPlaceActive;
          _prefilling = false;
        });
      } else {
        if (mounted) setState(() => _prefilling = false);
      }
    } catch (_) {
      if (mounted) setState(() => _prefilling = false);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _restaurantNameController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _siretController.dispose();
    _tvaController.dispose();
    super.dispose();
  }

  void _complete() {
    ref.read(authProvider.notifier).completeOnboarding();
    context.go('/dashboard');
  }

  void _nextSlide() {
    if (_currentSlide < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      setState(() => _currentStep = 0);
    }
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        if (_restaurantNameController.text.trim().isEmpty) {
          AppFeedback.warning(context, AppTranslations.get('field_required_restaurant_name'));
          return false;
        }
        if (_selectedRestaurantType == null) {
          AppFeedback.warning(context, AppTranslations.get('field_required_restaurant_type'));
          return false;
        }
        return true;
      case 1:
        if (_addressController.text.trim().isEmpty) {
          AppFeedback.warning(context, AppTranslations.get('field_required_address'));
          return false;
        }
        if (_postalCodeController.text.trim().isEmpty) {
          AppFeedback.warning(context, AppTranslations.get('field_required_postal_code'));
          return false;
        }
        if (_cityController.text.trim().isEmpty) {
          AppFeedback.warning(context, AppTranslations.get('field_required_city'));
          return false;
        }
        return true;
      case 2:
        if (_phoneController.text.trim().isEmpty) {
          AppFeedback.warning(context, AppTranslations.get('field_required_phone'));
          return false;
        }
        if (_emailController.text.trim().isEmpty) {
          AppFeedback.warning(context, AppTranslations.get('field_required_email'));
          return false;
        }
        return true;
      case 3:
        if (_siretController.text.trim().isEmpty) {
          AppFeedback.warning(context, AppTranslations.get('field_required_siret'));
          return false;
        }
        return true;
      case 4:
        final anySelected = _cuisineTypes.values.any((v) => v);
        if (!anySelected) {
          AppFeedback.warning(context, AppTranslations.get('field_required_cuisine'));
          return false;
        }
        return true;
      case 5:
        return true;
      case 6:
        return true;
      default:
        return true;
    }
  }

  void _nextStep() {
    if (!_validateCurrentStep()) return;
    if (_currentStep < 6) {
      setState(() => _currentStep++);
    } else {
      _complete();
    }
  }

  List<String> get _restaurantTypeKeys => [
    'rest_type_traditional',
    'rest_type_fastfood',
    'rest_type_pizzeria',
    'rest_type_brasserie',
    'rest_type_cafe',
    'rest_type_bakery',
    'rest_type_caterer',
    'rest_type_other',
  ];

  Widget _buildLogo() {
    return const GiveatsLogo(
      variant: GiveatsLogoVariant.light,
      iconSize: 40,
      showText: true,
      textSize: 18,
    );
  }

  Widget _buildPageDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (i) {
        final isActive = i == _currentSlide;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? AppColors.accent : AppColors.textTertiary,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }

  Widget _buildOrangeButton(String text, VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(90),
          ),
          textStyle: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: Text(text),
      ),
    );
  }

  Widget _buildSlideContent(String title, String description, String buttonText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildLogo(),
            const LanguageSwitcherWidget(),
          ],
        ),
        const Spacer(),
        Text(
          title,
          style: GoogleFonts.nunito(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          description,
          style: GoogleFonts.nunito(
            fontSize: 14,
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 32),
        _buildOrangeButton(buttonText, _nextSlide),
        const SizedBox(height: 32),
        _buildPageDots(),
        const Spacer(flex: 1),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(languageProvider);

    if (_currentStep >= 0) {
      return _buildInfoPhase();
    }
    return _buildSlidesPhase();
  }

  Widget _buildSlidesPhase() {
    final backgrounds = [
      'assets/images/onboarding_bg_1.jpg',
      'assets/images/onboarding_bg_2.jpg',
      'assets/images/onboarding_bg_3.jpg',
      'assets/images/onboarding_bg_4.jpg',
    ];

    final titles = [
      AppTranslations.get('onboarding_welcome'),
      AppTranslations.get('onboarding_serve'),
      AppTranslations.get('onboarding_all_in_one'),
      AppTranslations.get('onboarding_loyalty'),
    ];

    final descriptions = [
      AppTranslations.get('onboarding_desc_1'),
      AppTranslations.get('onboarding_desc_2'),
      AppTranslations.get('onboarding_desc_3'),
      AppTranslations.get('onboarding_desc_4'),
    ];

    final buttonTexts = [
      AppTranslations.get('how_it_works'),
      AppTranslations.get('next'),
      AppTranslations.get('next'),
      AppTranslations.get('start'),
    ];

    return Stack(
      children: [
        PageView.builder(
          controller: _pageController,
          onPageChanged: (i) => setState(() => _currentSlide = i),
          itemCount: 4,
          itemBuilder: (context, i) {
            return AuthLayout(
              backgroundImage: backgrounds[i],
              child: _buildSlideContent(titles[i], descriptions[i], buttonTexts[i]),
            );
          },
        ),
      ],
    );
  }

  Widget _buildInfoPhase() {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF700CBF),
              Color(0xFFFF9800),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  children: [
                    Expanded(child: _buildProgressBar()),
                    const SizedBox(width: 16),
                    const LanguageSwitcherWidget(),
                    const SizedBox(width: 12),
                    Text(
                      '${AppTranslations.get('step')} ${_currentStep + 1}/7',
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 500),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.all(32),
                      child: _buildStepContent(),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Row(
      children: List.generate(7, (i) {
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i < 6 ? 4 : 0),
            height: 4,
            decoration: BoxDecoration(
              color: i <= _currentStep
                  ? AppColors.accent
                  : Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildStep1();
      case 1:
        return _buildStep2();
      case 2:
        return _buildStep3();
      case 3:
        return _buildStep4();
      case 4:
        return _buildStep5();
      case 5:
        return _buildStep6();
      case 6:
        return _buildStep7();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStepTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.nunito(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildStepSubtitle(String subtitle) {
    return Text(
      subtitle,
      style: GoogleFonts.nunito(
        fontSize: 14,
        color: AppColors.textSecondary,
        height: 1.5,
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.nunito(
        fontSize: 14,
        color: AppColors.textSecondary,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepTitle(AppTranslations.get('onboarding_step1_title')),
        const SizedBox(height: 8),
        _buildStepSubtitle(AppTranslations.get('onboarding_step1_desc')),
        const SizedBox(height: 24),
        TextFormField(
          controller: _restaurantNameController,
          decoration: _inputDecoration(AppTranslations.get('restaurant_name')),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _selectedRestaurantType,
          decoration: _inputDecoration(AppTranslations.get('restaurant_type')),
          items: _restaurantTypeKeys.map((typeKey) {
            return DropdownMenuItem(value: typeKey, child: Text(AppTranslations.get(typeKey)));
          }).toList(),
          onChanged: (value) {
            setState(() => _selectedRestaurantType = value);
          },
        ),
        const SizedBox(height: 24),
        _buildOrangeButton(AppTranslations.get('next'), _nextStep),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepTitle(AppTranslations.get('onboarding_step2_title')),
        const SizedBox(height: 8),
        _buildStepSubtitle(AppTranslations.get('onboarding_step2_desc')),
        const SizedBox(height: 24),
        TextFormField(
          controller: _addressController,
          decoration: _inputDecoration(AppTranslations.get('address')),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _postalCodeController,
                decoration: _inputDecoration(AppTranslations.get('postal_code')),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _cityController,
                decoration: _inputDecoration(AppTranslations.get('city')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildOrangeButton(AppTranslations.get('next'), _nextStep),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepTitle(AppTranslations.get('onboarding_step3_title')),
        const SizedBox(height: 8),
        _buildStepSubtitle(AppTranslations.get('onboarding_step3_desc')),
        const SizedBox(height: 24),
        TextFormField(
          controller: _phoneController,
          decoration: _inputDecoration(AppTranslations.get('phone')),
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _emailController,
          decoration: _inputDecoration('Email'),
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 24),
        _buildOrangeButton(AppTranslations.get('next'), _nextStep),
      ],
    );
  }

  Widget _buildStep4() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepTitle(AppTranslations.get('onboarding_step4_title')),
        const SizedBox(height: 8),
        _buildStepSubtitle(AppTranslations.get('onboarding_step4_desc')),
        const SizedBox(height: 24),
        TextFormField(
          controller: _siretController,
          decoration: _inputDecoration(AppTranslations.get('siret_number')),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _tvaController,
          decoration: _inputDecoration(AppTranslations.get('vat_number')),
        ),
        const SizedBox(height: 24),
        _buildOrangeButton(AppTranslations.get('next'), _nextStep),
      ],
    );
  }

  Widget _buildStep5() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepTitle(AppTranslations.get('onboarding_step5_title')),
        const SizedBox(height: 8),
        _buildStepSubtitle(AppTranslations.get('onboarding_step5_desc')),
        const SizedBox(height: 24),
        ..._cuisineTypes.keys.map((cuisineKey) {
          return CheckboxListTile(
            title: Text(
              AppTranslations.get(cuisineKey),
              style: GoogleFonts.nunito(fontSize: 14),
            ),
            value: _cuisineTypes[cuisineKey],
            activeColor: AppColors.accent,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            onChanged: (value) {
              setState(() => _cuisineTypes[cuisineKey] = value ?? false);
            },
          );
        }),
        const SizedBox(height: 24),
        _buildOrangeButton(AppTranslations.get('next'), _nextStep),
      ],
    );
  }

  Widget _buildStep6() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepTitle(AppTranslations.get('onboarding_step6_title')),
        const SizedBox(height: 8),
        _buildStepSubtitle(AppTranslations.get('onboarding_step6_desc')),
        const SizedBox(height: 24),
        _buildOrderToggleWithBadge(
          AppTranslations.get('delivery'),
          Icons.delivery_dining,
          _deliveryEnabled,
          (val) => setState(() => _deliveryEnabled = val),
          badgeText: AppTranslations.get('available_soon'),
        ),
        const SizedBox(height: 12),
        _buildOrderToggle(
          AppTranslations.get('takeaway'),
          Icons.takeout_dining,
          _takeawayEnabled,
          (val) => setState(() => _takeawayEnabled = val),
        ),
        const SizedBox(height: 12),
        _buildOrderToggle(
          AppTranslations.get('reservation'),
          Icons.event_seat,
          _reservationEnabled,
          (val) => setState(() => _reservationEnabled = val),
        ),
        const SizedBox(height: 24),
        _buildOrangeButton(AppTranslations.get('next'), _nextStep),
      ],
    );
  }

  Widget _buildOrderToggle(
    String label,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textPrimary),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.accent,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderToggleWithBadge(
    String label,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged, {
    String? badgeText,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textPrimary),
                ),
                if (badgeText != null)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badgeText,
                      style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.accent),
                    ),
                  ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.accent,
          ),
        ],
      ),
    );
  }

  Widget _buildStep7() {
    return Column(
      children: [
        const SizedBox(height: 24),
        Container(
          width: 80,
          height: 80,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.successLight,
          ),
          child: const Icon(
            Icons.check_circle,
            color: AppColors.success,
            size: 48,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          AppTranslations.get('onboarding_complete'),
          style: GoogleFonts.nunito(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: _complete,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(90),
              ),
              textStyle: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(AppTranslations.get('access_space')),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
