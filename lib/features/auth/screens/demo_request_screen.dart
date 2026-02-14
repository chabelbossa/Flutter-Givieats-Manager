import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../config/theme.dart';
import '../../../config/translations.dart';
import '../../../services/api_client.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/auth_layout.dart';
import '../../../widgets/language_switcher.dart';

const List<Map<String, String>> _kCountryCodes = [
  {'code': '+33', 'flag': '🇫🇷', 'name': 'France'},
  {'code': '+32', 'flag': '🇧🇪', 'name': 'Belgique'},
  {'code': '+41', 'flag': '🇨🇭', 'name': 'Suisse'},
  {'code': '+44', 'flag': '🇬🇧', 'name': 'Royaume-Uni'},
  {'code': '+49', 'flag': '🇩🇪', 'name': 'Allemagne'},
  {'code': '+34', 'flag': '🇪🇸', 'name': 'Espagne'},
  {'code': '+39', 'flag': '🇮🇹', 'name': 'Italie'},
  {'code': '+351', 'flag': '🇵🇹', 'name': 'Portugal'},
  {'code': '+352', 'flag': '🇱🇺', 'name': 'Luxembourg'},
  {'code': '+377', 'flag': '🇲🇨', 'name': 'Monaco'},
  {'code': '+1', 'flag': '🇺🇸', 'name': 'États-Unis'},
  {'code': '+212', 'flag': '🇲🇦', 'name': 'Maroc'},
  {'code': '+216', 'flag': '🇹🇳', 'name': 'Tunisie'},
  {'code': '+213', 'flag': '🇩🇿', 'name': 'Algérie'},
];

class DemoRequestScreen extends ConsumerStatefulWidget {
  const DemoRequestScreen({super.key});

  @override
  ConsumerState<DemoRequestScreen> createState() => _DemoRequestScreenState();
}

class _DemoRequestScreenState extends ConsumerState<DemoRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _prenomNomCtrl = TextEditingController();
  final _restaurantCtrl = TextEditingController();
  final _typeRestaurantCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addresseCtrl = TextEditingController();
  final _siretCtrl = TextEditingController();
  final _tvaCtrl = TextEditingController();
  
  String? _selectedType;
  String _phoneCountryCode = '+33';
  bool _submitted = false;
  bool _loading = false;

  final List<String> _restaurantTypes = [
    'Cuisine Française',
    'Cuisine Italienne',
    'Cuisine Asiatique',
    'Fast Food',
    'Gastronomique',
    'Autre',
  ];

  @override
  void dispose() {
    _prenomNomCtrl.dispose();
    _restaurantCtrl.dispose();
    _typeRestaurantCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addresseCtrl.dispose();
    _siretCtrl.dispose();
    _tvaCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _loading = true);
    
    try {
      final apiClient = ApiClient();
      await apiClient.dio.post(
        '/demo-requests',
        data: {
          'prenomNom': _prenomNomCtrl.text,
          'nomRestaurant': _restaurantCtrl.text,
          'typeRestaurant': _selectedType,
          'email': _emailCtrl.text,
          'telephone': '$_phoneCountryCode${_phoneCtrl.text}',
          'adresse': _addresseCtrl.text,
          'siret': _siretCtrl.text,
          'tva': _tvaCtrl.text,
        },
      );
      
      if (mounted) {
        setState(() => _submitted = true);
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.apiError(context, 'Erreur: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(languageProvider);

    return AuthLayout(
      backgroundImage: 'assets/images/auth_bg_demo.jpg',
      child: _submitted ? _buildSuccess() : _buildForm(),
    );
  }

  Widget _buildSuccess() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.successLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.success,
                size: 40,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Votre demande de démo a bien été envoyée !',
              style: AppTextStyles.h2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => context.go('/login'),
                child: const Text('Retour à la connexion'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: const LanguageSwitcherWidget(),
              ),
              const SizedBox(height: 16),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Demandez une démo',
                      style: GoogleFonts.nunito(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextSpan(
                      text: '\nde l\'app Giveats restaurateur',
                      style: GoogleFonts.nunito(
                        fontSize: 24,
                        fontWeight: FontWeight.normal,
                        fontStyle: FontStyle.normal,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Vous souhaitez tester l\'app Giveats restaurateur ?\nDites nous tout et nos équipes vous re-contacteront le plus tôt possible !',
                style: AppTextStyles.body,
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(TextSpan(children: [
                          TextSpan(text: 'Prénom et Nom', style: AppTextStyles.label),
                          TextSpan(text: ' *', style: const TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.w700)),
                        ])),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _prenomNomCtrl,
                          decoration: InputDecoration(
                            hintText: 'Jean Dupont',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                          validator: (v) => v?.isEmpty ?? true
                              ? 'Requis'
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(TextSpan(children: [
                          TextSpan(text: 'Nom du restaurant', style: AppTextStyles.label),
                          TextSpan(text: ' *', style: const TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.w700)),
                        ])),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _restaurantCtrl,
                          decoration: InputDecoration(
                            hintText: 'La table de Jean',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                          validator: (v) => v?.isEmpty ?? true
                              ? 'Requis'
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(TextSpan(children: [
                          TextSpan(text: 'Type de restaurant', style: AppTextStyles.label),
                          TextSpan(text: ' *', style: const TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.w700)),
                        ])),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: _selectedType,
                          items: _restaurantTypes
                              .map((type) => DropdownMenuItem(
                                value: type,
                                child: Text(type),
                              ))
                              .toList(),
                          onChanged: (value) {
                            setState(() => _selectedType = value);
                          },
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                          validator: (v) => v == null ? 'Requis' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(TextSpan(children: [
                          TextSpan(text: 'Adresse mail', style: AppTextStyles.label),
                          TextSpan(text: ' *', style: const TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.w700)),
                        ])),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hintText: 'jeandupont@gmail.com',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                          validator: (v) {
                            if (v?.isEmpty ?? true) return 'Requis';
                            if (!v!.contains('@')) return 'Email invalide';
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(TextSpan(children: [
                          TextSpan(text: 'Numéro de téléphone', style: AppTextStyles.label),
                          TextSpan(text: ' *', style: const TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.w700)),
                        ])),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 48,
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFFE0E0E0)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _phoneCountryCode,
                                  items: _kCountryCodes.map((c) => DropdownMenuItem<String>(
                                    value: c['code'],
                                    child: Text('${c['flag']} ${c['code']}', style: const TextStyle(fontSize: 14)),
                                  )).toList(),
                                  onChanged: (v) => setState(() => _phoneCountryCode = v!),
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: _phoneCtrl,
                                keyboardType: TextInputType.phone,
                                decoration: InputDecoration(
                                  hintText: '0612345678',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFE0E0E0),
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: Color(0xFFE0E0E0),
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.primary,
                                      width: 2,
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                ),
                                validator: (v) => v?.isEmpty ?? true
                                    ? 'Requis'
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Adresse postale',
                          style: AppTextStyles.label,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _addresseCtrl,
                          decoration: InputDecoration(
                            hintText: '205 boulevard vincent Auriol, 75013 Paris',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                          validator: (v) => v?.isEmpty ?? true
                              ? 'Requis'
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'N° de SIRET',
                          style: AppTextStyles.label,
                        ),
                        Text(
                          '(14 chiffres)',
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _siretCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '12345678901234',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                          validator: (v) => v?.isEmpty ?? true
                              ? 'Requis'
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'N° de TVA',
                          style: AppTextStyles.label,
                        ),
                        Text(
                          '(11 chiffres)',
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _tvaCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '12345678901',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFE0E0E0),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                          validator: (v) => v?.isEmpty ?? true
                              ? 'Requis'
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9800),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(90),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Être recontacté'),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Vous avez déjà un compte restaurateur Giveats ? ',
                    style: AppTextStyles.body,
                  ),
                  GestureDetector(
                    onTap: () => context.go('/login'),
                    child: Text(
                      'Connectez-vous',
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
