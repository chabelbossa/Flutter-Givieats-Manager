import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../config/theme.dart';
import '../../../config/translations.dart';
import '../../../services/api_client.dart';
import '../../../widgets/auth_layout.dart';
import '../../../widgets/language_switcher.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  String _view = 'email';
  final _emailCtrl = TextEditingController();
  final List<TextEditingController> _otpControllers = List.generate(6, (_) => TextEditingController());
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    for (var ctrl in _otpControllers) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _submitEmail() async {
    if (_emailCtrl.text.isEmpty) {
      setState(() => _errorMessage = AppTranslations.get('please_enter_email'));
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await ApiClient().post('/forgot-password', data: {'email': _emailCtrl.text});
      setState(() => _view = 'success');
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _submitOtp() {
    final otp = _otpControllers.map((ctrl) => ctrl.text).join();
    if (otp.length == 6) {
      setState(() => _view = 'success');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(languageProvider);

    return AuthLayout(
      backgroundImage: 'assets/images/auth_bg_login.jpg',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: _buildView(),
      ),
    );
  }

  Widget _buildView() {
    if (_view == 'email') {
      return _buildEmailView();
    } else if (_view == 'otp') {
      return _buildOtpView();
    } else {
      return _buildSuccessView();
    }
  }

  Widget _buildEmailView() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: const LanguageSwitcherWidget(),
          ),
          const SizedBox(height: 16),
          Text(
            AppTranslations.get('forgot_password_title'),
            style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            AppTranslations.get('no_problem'),
            style: AppTextStyles.h3,
          ),
          const SizedBox(height: 16),
          Text(
            AppTranslations.get('forgot_password_desc'),
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 32),
          Text(
            AppTranslations.get('your_email'),
            style: AppTextStyles.label,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _emailCtrl,
            enabled: !_isLoading,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
            keyboardType: TextInputType.emailAddress,
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              _errorMessage!,
              style: AppTextStyles.body.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF9800),
                disabledBackgroundColor: const Color(0xFFE0E0E0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(90),
                ),
              ),
              onPressed: _isLoading ? null : _submitEmail,
              child: Text(
                AppTranslations.get('reset_password'),
                style: AppTextStyles.button.copyWith(
                  color: _isLoading ? AppColors.textSecondary : Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: GestureDetector(
              onTap: () => context.go('/login'),
              child: Text(
                AppTranslations.get('back_to_login'),
                style: AppTextStyles.body.copyWith(
                  decoration: TextDecoration.underline,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpView() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: const LanguageSwitcherWidget(),
          ),
          const SizedBox(height: 16),
          Text(
            AppTranslations.get('forgot_password_title'),
            style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            AppTranslations.get('no_problem'),
            style: AppTextStyles.h3,
          ),
          const SizedBox(height: 16),
          Text(
            AppTranslations.get('enter_otp'),
            style: AppTextStyles.body,
          ),
          const SizedBox(height: 32),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(6, (index) {
                return Container(
                  width: 48,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: TextField(
                    controller: _otpControllers[index],
                    maxLength: 1,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onChanged: (value) {
                      if (value.isNotEmpty && index < 5) {
                        FocusScope.of(context).nextFocus();
                      }
                    },
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF9800),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(90),
                ),
              ),
              onPressed: _submitOtp,
              child: Text(
                AppTranslations.get('validate'),
                style: AppTextStyles.button.copyWith(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () {},
                child: Text(
                  AppTranslations.get('resend_code'),
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () => context.go('/login'),
                child: Text(
                  AppTranslations.get('back_to_login'),
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 16),
          const Icon(
            Icons.check_circle,
            color: AppColors.success,
            size: 64,
          ),
          const SizedBox(height: 24),
          Text(
            AppTranslations.get('email_sent'),
            style: AppTextStyles.h2,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            AppTranslations.get('reset_email_sent_desc'),
            style: AppTextStyles.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(90),
                ),
              ),
              onPressed: () => context.go('/login'),
              child: Text(
                AppTranslations.get('back_to_login'),
                style: AppTextStyles.button.copyWith(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
