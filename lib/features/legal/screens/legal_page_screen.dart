import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../config/translations.dart';
import '../../../providers/legal_provider.dart';

enum LegalPageType { cgv, mentionsLegales, politiqueConfidentialite }

class LegalPageScreen extends ConsumerStatefulWidget {
  final LegalPageType type;

  const LegalPageScreen({super.key, required this.type});

  @override
  ConsumerState<LegalPageScreen> createState() => _LegalPageScreenState();
}

class _LegalPageScreenState extends ConsumerState<LegalPageScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final notifier = ref.read(legalProvider.notifier);
      switch (widget.type) {
        case LegalPageType.cgv:
          notifier.loadCgv();
          break;
        case LegalPageType.mentionsLegales:
          notifier.loadMentionsLegales();
          break;
        case LegalPageType.politiqueConfidentialite:
          notifier.loadPolitiqueConfidentialite();
          break;
      }
    });
  }

  String _getTitle() {
    switch (widget.type) {
      case LegalPageType.cgv:
        return AppTranslations.get('cgv_title');
      case LegalPageType.mentionsLegales:
        return AppTranslations.get('mentions_legales_title');
      case LegalPageType.politiqueConfidentialite:
        return AppTranslations.get('privacy_title');
    }
  }

  String? _getContent(LegalState state) {
    switch (widget.type) {
      case LegalPageType.cgv:
        return state.cgv;
      case LegalPageType.mentionsLegales:
        return state.mentionsLegales;
      case LegalPageType.politiqueConfidentialite:
        return state.politiqueConfidentialite;
    }
  }

  String _getFallbackContent() {
    switch (widget.type) {
      case LegalPageType.cgv:
        return AppTranslations.get('cgv_content');
      case LegalPageType.mentionsLegales:
        return AppTranslations.get('mentions_legales_content');
      case LegalPageType.politiqueConfidentialite:
        return AppTranslations.get('privacy_content');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(languageProvider);
    final state = ref.watch(legalProvider);
    final content = _getContent(state);
    final fallback = _getFallbackContent();
    final displayContent = (content != null && content.isNotEmpty) ? content : fallback;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go('/login');
            }
          },
        ),
        title: Text(
          _getTitle(),
          style: GoogleFonts.nunito(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: state.isLoading && content == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 800),
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: SelectableText(
                      displayContent,
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        height: 1.8,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
