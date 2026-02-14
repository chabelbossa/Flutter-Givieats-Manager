import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/translations.dart';
import '../config/theme.dart';

class LanguageSwitcherWidget extends ConsumerStatefulWidget {
  const LanguageSwitcherWidget({super.key});

  @override
  ConsumerState<LanguageSwitcherWidget> createState() => _LanguageSwitcherWidgetState();
}

class _LanguageSwitcherWidgetState extends ConsumerState<LanguageSwitcherWidget> {
  static const languages = [
    (code: 'FR', label: 'Français', flag: '🇫🇷'),
    (code: 'EN', label: 'English', flag: '🇬🇧'),
    (code: 'ES', label: 'Español', flag: '🇪🇸'),
    (code: 'ZH', label: '中文', flag: '🇨🇳'),
    (code: 'AR', label: 'العربية', flag: '🇸🇦'),
    (code: 'PT', label: 'Português', flag: '🇧🇷'),
    (code: 'DE', label: 'Deutsch', flag: '🇩🇪'),
    (code: 'IT', label: 'Italiano', flag: '🇮🇹'),
  ];

  String _currentLang = 'FR';

  @override
  void initState() {
    super.initState();
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('selected_language');
    if (saved != null && mounted) {
      setState(() => _currentLang = saved);
      AppTranslations.setLanguage(saved);
      ref.read(languageProvider.notifier).state = saved;
    }
  }

  void _selectLanguage(String code) {
    setState(() => _currentLang = code);
    AppTranslations.setLanguage(code);
    ref.read(languageProvider.notifier).state = code;
    SharedPreferences.getInstance().then((prefs) {
      prefs.setString('selected_language', code);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(languageProvider);
    final current = languages.firstWhere((l) => l.code == _currentLang, orElse: () => languages[0]);

    return PopupMenuButton<String>(
      onSelected: _selectLanguage,
      offset: const Offset(0, 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      itemBuilder: (context) => languages.map((lang) {
        return PopupMenuItem<String>(
          value: lang.code,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(lang.flag, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                lang.label,
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: lang.code == _currentLang ? FontWeight.bold : FontWeight.normal,
                  color: lang.code == _currentLang ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
          color: Colors.white,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(current.flag, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 4),
            Text(
              current.code,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(Icons.arrow_drop_down, size: 18, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
